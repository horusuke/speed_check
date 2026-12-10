# 利用規約ページ（素早さチェック）

「素早さチェック」アプリ向けの利用規約 Web ページです。

公開 URL: `https://speedcheck-5275a.web.app/`

app-ads.txt: `https://speedcheck-5275a.web.app/app-ads.txt`

## 開発

```bash
npm install
npm run dev
```

## ビルド

```bash
npm run build
```

生成物は `dist/` に出力されます。

## GitHub Pages へのデプロイ

`web` または `master` へ `docs/` を push すると、GitHub Actions が自動でビルド・公開します。

初回のみ GitHub 上で次を設定してください。

1. リポジトリ → **Settings** → **Pages**
2. **Source** を **GitHub Actions** にする
3. Actions の `Deploy GitHub Pages` ワークフローが成功すると公開されます
