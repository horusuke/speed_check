import csv
import re
import time
from pathlib import Path
from urllib.parse import urljoin, urlparse

import cloudscraper
from bs4 import BeautifulSoup

BASE_URL = 'https://yakkun.com'
ACTUAL_HEADERS = ['最高', '準', '無振', '最低', '最低(不可)']


def pokemon_image_url(page_url):
    pid = urlparse(page_url).path.rstrip('/').split('/')[-1]
    return f'https://img.yakkun.com/poke/icon96/{pid}.gif'


def _first_cell_text(tr):
    tds = tr.find_all('td', recursive=False)
    return tds[0].get_text(strip=True) if tds else ''


def _extract_int(text):
    m = re.search(r'\d+', text or '')
    return int(m.group()) if m else None


def _parse_actual_cell(td):
    link = td.find('a', href=re.compile(r'speed=\d+'))
    if link:
        m = re.search(r'speed=(\d+)', link['href'])
        return int(m.group(1)) if m else None
    m = re.match(r'^(\d+)', td.get_text(strip=True) or '')
    return int(m.group(1)) if m else None


def calc_speed_actual(speed_base):
    def one(iv, ev, nature):
        inner = (2 * speed_base + iv + ev // 4) * 50 // 100 + 5
        return inner if nature == 1.0 else int(inner * nature)

    values = [
        one(31, 252, 1.1),
        one(31, 252, 1.0),
        one(31, 0, 1.0),
        one(31, 0, 0.9),
        one(0, 0, 0.9),
    ]
    return dict(zip(ACTUAL_HEADERS, values))


def parse_speed_stats(html):
    soup = BeautifulSoup(html, 'html.parser')
    result = {}

    base_table = soup.find('table', class_='base_table')
    if base_table:
        for tr in base_table.find_all('tr'):
            if _first_cell_text(tr) != '素早':
                continue
            stats_td = tr.find('td', class_='stats_value')
            if stats_td:
                result['speed_base'] = _extract_int(stats_td.get_text())
            break

    stats_table = soup.find('table', class_='stats_table')
    if stats_table:
        for tr in stats_table.find_all('tr'):
            if _first_cell_text(tr) != '素早':
                continue
            tds = tr.find_all('td', recursive=False)
            value_tds = tds[1:6]
            if len(value_tds) < 5:
                break
            values = [_parse_actual_cell(td) for td in value_tds[:5]]
            if all(v is not None for v in values):
                result['speed_actual'] = dict(zip(ACTUAL_HEADERS, values))
            break

    speed_base = result.get('speed_base')
    if speed_base is not None:
        calculated = calc_speed_actual(speed_base)
        scraped = result.get('speed_actual')
        if scraped != calculated:
            result['speed_actual'] = calculated
            result['speed_actual_source'] = 'calculated' if scraped is None else 'calculated_mismatch'
        else:
            result['speed_actual_source'] = 'scraped'

    return result


def main():
    scraper = cloudscraper.create_scraper()
    res = scraper.get(f'{BASE_URL}/ch/zukan/offer/')
    res.encoding = res.apparent_encoding
    soup = BeautifulSoup(res.text, 'html.parser')
    visible_items = soup.select('ul.pokemon_list > li:not(.nodata)')

    pokemon_list = []
    for li in visible_items:
        link = li.select_one('div.name > a')
        if not link:
            continue
        page_url = urljoin(BASE_URL, link['href'])
        pokemon_list.append({
            'name': link.get_text(strip=True),
            'url': page_url,
            'image_url': pokemon_image_url(page_url),
        })

    pokemon_speed_list = []
    for i, pokemon in enumerate(pokemon_list, start=1):
        res = scraper.get(pokemon['url'])
        res.encoding = res.apparent_encoding
        stats = parse_speed_stats(res.text)
        actual = stats.get('speed_actual', {})
        row = {
            'name': pokemon['name'],
            'url': pokemon['url'],
            'image_url': pokemon.get('image_url') or pokemon_image_url(pokemon['url']),
            'speed_base': stats.get('speed_base'),
            'speed_max': actual.get('最高'),
            'speed_semi': actual.get('準'),
            'speed_neutral': actual.get('無振'),
            'speed_min': actual.get('最低'),
            'speed_min_no_nature': actual.get('最低(不可)'),
        }
        pokemon_speed_list.append(row)
        source = stats.get('speed_actual_source', 'unknown')
        print(
            f"[{i}/{len(pokemon_list)}] {row['name']}: "
            f"種族値={row['speed_base']}, 実数値={actual} ({source})",
            flush=True,
        )
        if i < len(pokemon_list):
            time.sleep(2)

    output_path = Path('pokemon_speedパンプジンバグ.csv')
    fieldnames = [
        'name', 'url', 'image_url', 'speed_base',
        'speed_max', 'speed_semi', 'speed_neutral', 'speed_min', 'speed_min_no_nature',
    ]
    with output_path.open('w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(pokemon_speed_list)

    print(f'保存しました: {output_path.resolve()}')


if __name__ == '__main__':
    main()
