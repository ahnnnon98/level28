# LEVEL 28 — 公開手順

## 1. プレビュー
index.html と同じフォルダのファイルを保持したまま、ローカルの HTTP サーバー（例: `python -m http.server 8000`）で開く。config.js が空なら端末内保存のデモ。デモデータは本番に移行しない。公開前に実データを入力しないこと。

## 2. Supabase（夫婦間同期）
1. https://supabase.com/dashboard で新規プロジェクトを作成。
2. Authentication → Users で夫婦それぞれのメール・強い別々のパスワードを設定してユーザーを作成、メール確認済みにする。公開サインアップを無効にする。
3. setup.sql の wife@example.com / husband@example.com を実際の2つのメールに置換。SQL Editor に貼り付けて実行（新規プロジェクトで一度のみ）。SQLファイルを公開リポジトリに置かないこと。
4. Project URL と publishable key（旧 anon key でも可）を config.js に設定。secret key や service_role key は絶対に使用しない。
5. ログインした登録ユーザー2人だけが同じ履歴を閲覧・変更できる。残高上限はデータベースで制御。画面を開き直す/フォーカスする/履歴の更新を押すと同期する。リアルタイムプッシュは未実装。

## 3. GitHub Pages
1. 新しいリポジトリ `level28` を作成（既存アプリと分離）。無料の公開リポジトリを想定。
2. index.html, app.js, config.js, manifest.webmanifest, icon.svg の5ファイルをルートにアップロード。setup.sql（特にメール記入後）やパスワードはアップロードしない。
3. Settings → Pages → Deploy from a branch → main / (root) → Save。
4. Pages が表示した HTTPS URL を2台のスマホで確認。ログインして、5,000円登録→残高25,000円→別端末更新→編集・削除→残高30,000円を確認。3万円超過を拒否すること、未登録アカウントから履歴にアクセスできないことも確認する。
5. iPhone Safari の共有メニューから「ホーム画面に追加」。オフライン動作は保証しない。
6. 確認済みURLからQRコードを発行して物理カードに配置。

## 補足
ログインは初回必須。誕生日演出はブラウザごとに初回のみ。端末間の認証とDB動作は実環境で要検証。現時点では公開・Supabase接続は未実施。費用は各サービスの現行無料枠・条件を確認。
