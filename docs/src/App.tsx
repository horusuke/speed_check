import './App.css'

const APP_NAME = '素早さチェック'
const CONTACT_EMAIL = 'syunsukekun1013@gmail.com'
const EFFECTIVE_DATE = '2026年7月21日'

type Section = {
  id: string
  title: string
  paragraphs?: string[]
  items?: string[]
  note?: string
}

const sections: Section[] = [
  {
    id: 'article-1',
    title: '第1条（適用）',
    paragraphs: [
      `本利用規約（以下「本規約」といいます。）は、${APP_NAME}（以下「本アプリ」といいます。）の利用条件を定めるものです。利用者は、本アプリをダウンロードし、または利用した時点で、本規約に同意したものとみなされます。`,
      '利用者が未成年である場合は、親権者その他の法定代理人の同意を得たうえで本アプリを利用してください。',
    ],
  },
  {
    id: 'article-2',
    title: '第2条（定義）',
    paragraphs: [
      '本規約において使用する用語の定義は、次のとおりとします。',
    ],
    items: [
      '「本アプリ」とは、運営者が提供するスマートフォン向けアプリケーション「素早さチェック」およびこれに付随するサービスをいいます。',
      '「利用者」とは、本アプリをダウンロードし、または利用するすべての個人をいいます。',
      '「運営者」とは、本アプリを開発・提供する個人をいいます。',
    ],
  },
  {
    id: 'article-3',
    title: '第3条（本アプリの内容）',
    paragraphs: [
      '本アプリは、自分側と相手側の素早さ実数値を計算し、比較するためのツールです。',
      '主な機能は次のとおりです。',
    ],
    items: [
      'キャラクターの検索・選択（直近の選択履歴の表示を含む）',
      '性格による素早さ補正の設定',
      '特性による素早さ倍率の設定',
      '素早さ努力値の入力',
      '素早さランク補正の入力',
      '持ち物・天候・状態異常などによる素早さ倍率のオン／オフ',
      '上記条件に基づく実数値の算出と、自分側・相手側の比較表示',
    ],
    note:
      '本アプリの計算結果および表示内容は参考情報であり、実際のゲーム内挙動や対戦結果を保証するものではありません。数値や仕様は予告なく変更される場合があります。',
  },
  {
    id: 'article-4',
    title: '第4条（利用環境）',
    paragraphs: [
      '本アプリは、対応する iOS 端末向けに提供します。OS のバージョンや端末の性能によっては、一部機能が利用できない、または正しく動作しない場合があります。',
      '本アプリの利用に必要な通信費・端末費用等は、利用者が負担するものとします。',
    ],
  },
  {
    id: 'article-5',
    title: '第5条（利用料金）',
    paragraphs: [
      '本アプリは無料で利用できます。',
    ],
  },
  {
    id: 'article-6',
    title: '第6条（禁止事項）',
    paragraphs: [
      '利用者は、本アプリの利用にあたり、次の行為をしてはなりません。',
    ],
    items: [
      '法令または公序良俗に違反する行為',
      '犯罪行為に関連する行為',
      '本アプリのサーバーまたはネットワークの機能を破壊・妨害する行為',
      '本アプリの運営を妨害するおそれのある行為',
      '他の利用者または第三者の権利・利益を侵害する行為',
      '本アプリをリバースエンジニアリング、逆コンパイル、または過度に解析する行為（法令により認められる場合を除く）',
      '本アプリの内容を、運営者の許可なく商業目的で複製・再配布する行為',
      'その他、運営者が不適切と判断する行為',
    ],
  },
  {
    id: 'article-7',
    title: '第7条（知的財産権）',
    paragraphs: [
      '本アプリのプログラム、デザイン、文言、構成その他のコンテンツに関する著作権、商標権その他の知的財産権は、運営者または正当な権利者に帰属します。',
    ],
  },
  {
    id: 'article-8',
    title: '第8条（データの取り扱い）',
    paragraphs: [
      '本アプリは、アカウント登録を必要としません。',
      '選択履歴などの一部の設定情報は、利用者の端末内にのみ保存され、運営者のサーバーへ送信しません。端末の初期化やアプリの削除により、これらのデータは消去されることがあります。',
    ],
  },
  {
    id: 'article-9',
    title: '第9条（免責事項）',
    paragraphs: [
      '運営者は、本アプリについて、以下の事項を保証しません。',
    ],
    items: [
      '計算結果・表示内容の正確性、完全性、最新性',
      '特定の目的への適合性',
      '本アプリが中断なく、またはエラーなく動作すること',
      '本アプリの利用により期待する結果が得られること',
    ],
    note:
      '運営者は、本アプリの利用または利用不能により利用者に生じた損害について、運営者に故意または重過失がある場合を除き、一切の責任を負いません。法令により免責が制限される場合でも、運営者の責任は、当該損害の直接原因となった範囲に限定されます。',
  },
  {
    id: 'article-10',
    title: '第10条（サービスの変更・中断・終了）',
    paragraphs: [
      '運営者は、利用者への事前の通知なく、本アプリの内容・機能・データ・提供方法を変更し、または提供を一時中断・終了することができます。これにより利用者に生じた損害について、運営者は故意または重過失がある場合を除き責任を負いません。',
    ],
  },
  {
    id: 'article-11',
    title: '第11条（本規約の変更）',
    paragraphs: [
      '運営者は、必要に応じて本規約を変更できます。変更後の本規約は、本ページに掲載した時点から効力を生じるものとします。変更後に利用者が本アプリを利用した場合、変更後の規約に同意したものとみなします。',
    ],
  },
  {
    id: 'article-12',
    title: '第12条（準拠法・管轄）',
    paragraphs: [
      '本規約の解釈および適用は、日本法に準拠します。本アプリまたは本規約に関して紛争が生じた場合、運営者の所在地を管轄する裁判所を第一審の専属的合意管轄裁判所とします。',
    ],
  },
  {
    id: 'article-13',
    title: '第13条（お問い合わせ）',
    paragraphs: [
      '本規約に関するお問い合わせは、次の連絡先までご連絡ください。',
    ],
  },
]

export default function App() {
  return (
    <div className="page">
      <header className="hero">
        <p className="brand">素早さチェック</p>
        <h1 className="title">利用規約</h1>
        <p className="lead">
          本アプリをご利用いただく前に、以下の内容を必ずお読みください。
        </p>
        <p className="meta">制定日 / 最終更新日：{EFFECTIVE_DATE}</p>
      </header>

      <main className="document">
        <nav className="toc" aria-label="目次">
          <p className="toc-label">目次</p>
          <ol>
            {sections.map((section) => (
              <li key={section.id}>
                <a href={`#${section.id}`}>{section.title}</a>
              </li>
            ))}
          </ol>
        </nav>

        <div className="articles">
          {sections.map((section) => (
            <section key={section.id} id={section.id} className="article">
              <h2>{section.title}</h2>
              {section.paragraphs?.map((text) => (
                <p key={text}>{text}</p>
              ))}
              {section.items !== undefined && (
                <ol className="article-list">
                  {section.items.map((item) => (
                    <li key={item}>{item}</li>
                  ))}
                </ol>
              )}
              {section.note !== undefined && <p>{section.note}</p>}
              {section.id === 'article-13' && (
                <p className="contact">
                  メール：
                  <a href={`mailto:${CONTACT_EMAIL}`}>{CONTACT_EMAIL}</a>
                </p>
              )}
            </section>
          ))}
        </div>
      </main>

      <footer className="footer">
        <p className="footer-brand">素早さチェック</p>
        <p className="footer-note">© {new Date().getFullYear()} 素早さチェック</p>
      </footer>
    </div>
  )
}
