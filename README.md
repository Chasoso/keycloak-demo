# keycloak-local

ローカル Docker で Keycloak + PostgreSQL + Mailpit + demo-app を動かし、
Terraform Provider for Keycloak で Realm / Client / Role / User Profile / Password Policy / Brute Force Detection / Events を検証するための環境です。

このリポジトリでは、Keycloak のログイン画面を `tableau-assistant` テーマでモックアップ寄りに整えています。
CSS だけでは Keycloak 標準の DOM 構造や PatternFly 感が残りやすかったため、`template.ftl` と `login.ftl` も最小限で上書きしています。

## 前提条件

- Docker Desktop
- Docker Compose
- Terraform CLI

Terraform はあらかじめインストールし、`PATH` を通してください。

## ディレクトリ構成

```text
keycloak-local/
├─ docker-compose.yml
├─ .env.example
├─ .gitignore
├─ README.md
├─ demo-app/
├─ keycloak/
│  ├─ providers/
│  ├─ themes/
│  │  └─ tableau-assistant/
│  │     └─ login/
│  │        ├─ theme.properties
│  │        ├─ template.ftl
│  │        ├─ login.ftl
│  │        └─ resources/
│  │           └─ css/
│  │              └─ styles.css
│  └─ import/
│     └─ master-bootstrap-realm.json
└─ terraform/
   └─ keycloak/
      ├─ provider.tf
      ├─ variables.tf
      ├─ versions.tf
      ├─ realm.tf
      ├─ clients.tf
      ├─ roles.tf
      ├─ outputs.tf
      └─ terraform.tfvars.example
```

## 起動方法

1. `.env.example` をコピーして `.env` を作成します。

   ```powershell
   copy .env.example .env
   ```

2. Docker Compose を起動します。

   ```powershell
   docker compose up -d
   ```

3. 起動状態を確認します。

   ```powershell
   docker compose ps
   ```

## 停止方法

```powershell
docker compose down
```

## DB を含めた初期化方法

PostgreSQL のデータも含めて消して初期化します。

```powershell
docker compose down -v
```

## 利用 URL

- Keycloak 管理画面: `http://localhost:8080`
- Mailpit Web UI: `http://localhost:8025`
- demo-app: `http://localhost:3000`
- PostgreSQL: `localhost:5432`

## Keycloak 管理者

- ユーザー名: `admin`
- パスワード: `admin`

ローカル検証用のため `admin / admin` を使っています。本番では絶対に使わないでください。

## Mailpit

Mailpit はローカル検証用 SMTP テストサーバです。外部 SMTP には送信しません。

- SMTP: `mailpit:1025`
- Web UI: `http://localhost:8025`

### Keycloak の SMTP 設定

Realm settings > Email で以下を設定します。

- Host: `mailpit`
- Port: `1025`
- From: `noreply@example.local`
- SSL: `OFF`
- StartTLS: `OFF`
- Authentication: `OFF`

### Test connection の確認

1. `http://localhost:8080` にアクセスして管理画面に入ります。
2. `Realm settings > Email` を開きます。
3. SMTP 設定を入力します。
4. `Test connection` を押します。
5. `http://localhost:8025` を開き、Mailpit にメールが届いていることを確認します。

### 確認できるメール

- Verify Email
- Forgot Password
- Required Action で送られる確認メール

## Terraform

`terraform/keycloak` 配下で Keycloak Provider を使って初期設定を投入します。

```powershell
cd terraform/keycloak
copy terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

`terraform.tfvars` は Git 管理しません。

### Terraform 用 Client

Terraform Provider for Keycloak は、まず `master` Realm に接続してから別 Realm を作成します。
そのため、`keycloak/import/master-bootstrap-realm.json` で Terraform 用 Client を初回だけ作成します。

- Client ID: `terraform`
- Client authentication: `ON`
- Service accounts: `ON`

Client Secret はローカル検証用の固定値を使っています。本番では Git 管理せず、Secrets Manager や SSM Parameter Store などで管理してください。

### Terraform で作成する主な設定

- Realm: `demo`
- OIDC Client: `sample-app`
- OIDC Client: `demo-app`
- Realm Role: `app-user`
- Realm Role: `app-admin`
- User Profile
- Password Policy
- Brute Force Detection
- Events
- SMTP 設定

## demo-app

`demo-app` は React + Vite + TypeScript + keycloak-js のサンプル SPA です。
Authorization Code Flow + PKCE で Keycloak にログインし、Token claims と UserInfo を確認できます。

- URL: `http://localhost:3000`
- 環境変数:
  - `VITE_KEYCLOAK_URL=http://localhost:8080`
  - `VITE_KEYCLOAK_REALM=demo`
  - `VITE_KEYCLOAK_CLIENT_ID=demo-app`

### 利用手順

1. `docker compose up -d` で Keycloak / PostgreSQL / Mailpit / demo-app を起動します。
2. `http://localhost:3000` にアクセスします。
3. `Login` ボタンで Keycloak のログイン画面に遷移します。
4. `Register` ボタンで新規登録画面に遷移します。
5. ログイン後は `http://localhost:3000` に戻り、claims と UserInfo を確認します。
6. `Refresh token` で `keycloak.updateToken()` を試せます。

### 表示する情報

- Subject
- Username
- Email
- Email verified
- given_name
- family_name
- preferred_username
- locale
- Realm roles
- ID Token claims
- Access Token claims
- UserInfo endpoint の結果
- Logout ボタン
- Refresh token ボタン

### 注意

- Refresh Token は画面に表示しません。
- Access Token / ID Token は検証用に必要な範囲だけ表示します。
- PKCE 検証のため、直接 Keycloak の認可 URL を手打ちせず、demo-app から遷移してください。
- ブラウザから Keycloak にアクセスする URL は `http://localhost:8080` を使います。
- Docker Compose のサービス名 `keycloak` をブラウザ向け URL としては使いません。

## カスタムテーマ

### テーマ名

- `tableau-assistant`

### 配置場所

- `keycloak/themes/tableau-assistant/login`

### 目的

Keycloak 標準テーマの骨格を残しすぎず、白とグレー基調の落ち着いたログイン体験に寄せるためのテーマです。
添付 HTML モックアップの雰囲気に合わせて、余白、角丸、色、エラー表示を調整しています。

### 使っている参照ファイル

- `keycloak-theme-mockup.html`

### CSS だけではなく FTL を上書きした理由

Keycloak 26 系では、CSS だけでは次の部分が残りやすいためです。

- 標準のラッパー構造
- PatternFly 由来のカードやフォームの骨格
- 見出しとフォームの間隔
- ボタン・リンクの配置
- 入力欄の見た目とレイアウト

そのため、`template.ftl` で外枠を `ta-page` / `ta-card` のカード型レイアウトに置き換え、
`login.ftl` でログインフォームの構造を最小限の HTML に組み直しています。
FreeMarker の変数、hidden input、form action、エラー表示、登録リンク、Forgot Password は維持しています。

### 上書きしたファイル

- `keycloak/themes/tableau-assistant/login/template.ftl`
- `keycloak/themes/tableau-assistant/login/login.ftl`

### CSS で調整した内容

- 薄いグレー背景
- 白いカード
- 中央寄せレイアウト
- 大きめの角丸
- 薄い枠線と薄い影
- ダークグレーの primary ボタン
- 角丸の入力欄
- 目立ちすぎないリンク色
- 薄い赤のエラー表示
- スマホ幅の余白調整

### 現在の達成状況

| 項目 | 状態 | 対応 |
|---|---|---|
| 背景 | 達成済み | CSS / FTL |
| カード中央配置 | 達成済み | FTL / CSS |
| カード幅 | 達成済み | CSS |
| 見出し | 達成済み | FTL / CSS |
| フォーム構造 | 達成済み | FTL |
| 入力欄 | 達成済み | CSS |
| ボタン | 達成済み | CSS |
| リンク | 達成済み | CSS |
| エラー表示 | 達成済み | CSS |
| スマホ表示 | 達成済み | CSS |
| 旧 DOM の強い残り方の抑制 | 一部達成 | FTL 追加で改善 |
| 実ブラウザ最終確認 | 未実施 | これから確認 |

### まだ残りうる差分

- 登録画面やパスワードリセット画面は、親テンプレート由来の内部構造が一部残る可能性があります。
- ブラウザでの表示比率や行間は、実画面を見ながら微調整が必要です。
- テーマキャッシュやブラウザキャッシュの影響で、変更がすぐに見えない場合があります。

### テーマが反映されない場合

1. Keycloak コンテナを再起動します。

   ```powershell
   docker compose restart keycloak
   ```

2. ブラウザキャッシュをクリアします。
3. Realm settings > Themes で Login theme が `tableau-assistant` になっているか確認します。
4. 変更が見えない場合は、Keycloak のテーマキャッシュも疑います。

### Keycloak 管理画面での有効化

1. `http://localhost:8080` にアクセスします。
2. `Realm settings` を開きます。
3. `Themes` タブを開きます。
4. `Login theme` で `tableau-assistant` を選択します。
5. 保存します。

### demo-app からの確認

1. `http://localhost:3000` を開きます。
2. `Login` から Keycloak ログイン画面へ遷移します。
3. `Register` から新規登録画面へ遷移します。
4. `Forgot Password` からパスワードリセット画面を確認します。
5. 画面のカード形状、余白、ボタン、エラー表示を確認します。

## AWS ECS へ移行する場合の方針

- `providers` / `themes` は volume mount ではなく Dockerfile の `COPY` に切り替える
- Keycloak 設定は Terraform Provider for Keycloak で管理する
- DB は RDS PostgreSQL を使う
- Secret は Secrets Manager または SSM Parameter Store で管理する
- HTTPS / Hostname / Reverse Proxy を前提にする
- 管理画面と Admin REST API の公開範囲は Reverse Proxy / WAF 側で制御する
- 9000 番の管理ポートは外部公開しない
- DB バックアップ、Terraform state、Secret の保護方針を事前に決める

## 検証チェックリスト

| 観点 | 確認内容 | 確認先 |
|---|---|---|
| 自己登録 | Register 画面が表示される | demo-app / Keycloak |
| 不正メール | email validator で弾かれる | Register 画面 |
| 重複メール | duplicate email が拒否される | Register 画面 |
| 確認メール | 登録後に Mailpit に届く | Mailpit |
| Verify Email | リンク後に email verified が true になる | Admin Console |
| Forgot Password | リセットメールが Mailpit に届く | Mailpit |
| Password Policy | ルール違反時にエラーになる | 画面 / 更新フロー |
| Password History | 直近 5 件に戻せない | パスワード更新 |
| Brute Force | 10 回失敗で一時ロックされる | ログイン画面 / Admin Console |
| ロック解除 | 時間経過後にログインできる | ログイン画面 |
| Events | User Events / Admin Events に記録される | Admin Console |

## 変更時の確認

以下を順に確認してください。

```powershell
docker compose config
docker compose up -d
docker compose restart keycloak
```

その後、ブラウザで以下を確認します。

- `http://localhost:8080`
- `http://localhost:3000`
- `http://localhost:8025`

## 画面確認結果

| 画面 | 確認状況 | メモ |
|---|---|---|
| ログイン画面 | 確認済み | カード表示、入力欄、Forgot Password、Register を確認 |
| ログイン失敗時のエラー表示 | 要再確認 | スクリーンショットは取得済みだが、session/cookie 由来のエラー表示になっているため再検証予定 |
| 新規登録画面 | 未確認 | 導線は残っているが、実ブラウザでの到達確認は未了 |
| パスワードリセット画面 | 未確認 | 導線は残っているが、実ブラウザでの到達確認は未了 |
| メール確認案内画面 | 未確認 | 専用画面の到達確認は未了 |
| パスワード更新画面 | 未確認 | Required Action の到達確認は未了 |
| Required Action 画面 | 未確認 | 専用画面の到達確認は未了 |
| アカウントロック表示 | 未確認 | ブルートフォース検証時に確認予定 |
| スマホ幅表示 | 確認済み | 横スクロールなしを確認 |

## スクリーンショット

以下に保存しています。

- `docs/screenshots/keycloak-login.png`
- `docs/screenshots/keycloak-login-error.png`
- `docs/screenshots/keycloak-mobile-login.png`

未確認の画面は、導線の存在は確認済みですが、セッション依存のためこのターンではスクリーンショット化していません。  
ログイン失敗時のスクリーンショットは取得済みですが、今回は credentials の失敗ではなく restart-login cookie のエラー表示でした。
## Email theme
### 追加したテーマ
- `keycloak/themes/tableau-assistant/email`

### 対応メール
- SMTP テストメール
- Verify Email
- Forgot Password
- Execute Actions Email

### テーマの有効化
1. `http://localhost:8080` で Admin Console を開きます。
2. `Realm settings` を開きます。
3. `Themes` タブを開きます。
4. `Email theme` に `tableau-assistant` を選びます。
5. 保存します。

### 日本語を使う場合
1. `Realm settings` > `Localization` を開きます。
2. `Internationalization` を有効化します。
3. 使いたい言語に `ja` を追加します。
4. 必要に応じて `Default locale` を `ja` にします。

### Mailpit での確認
1. `docker compose up -d` で Keycloak / PostgreSQL / Mailpit / demo-app を起動します。
2. `Realm settings` > `Email` で SMTP を `mailpit:1025` に向けます。
3. `Test connection` を実行します。
4. `http://localhost:8025` を開いて受信内容を確認します。
5. 自己登録、`Forgot Password`、`Execute Actions Email` でも Mailpit を確認します。

### HTML と text について
- HTML 版と text 版の両方を用意しています。
- ただし、すべての Keycloak メール種類はまだ作り込んでいません。
- 現時点で優先対応したのは、SMTP テスト / Verify Email / Forgot Password / Execute Actions Email です。

### 上書きした message key
以下の標準 key を上書きしています。
- `emailVerificationSubject`
- `emailTestSubject`
- `passwordResetSubject`
- `executeActionsSubject`
- `requiredAction.CONFIGURE_TOTP`
- `requiredAction.TERMS_AND_CONDITIONS`
- `requiredAction.UPDATE_PASSWORD`
- `requiredAction.UPDATE_PROFILE`
- `requiredAction.VERIFY_EMAIL`
- `requiredAction.CONFIGURE_RECOVERY_AUTHN_CODES`

### 今後の対応候補
- `email-update-confirmation`
- `identity-provider-link`
- `event-*.ftl`
- `org-invite`
- `workflow-notification`

### 補足
- この Email theme は、ログインテーマ `tableau-assistant` と同じ白・グレー基調で統一しています。
- 全メール種類を網羅する前提ではなく、まずは Mailpit で主要メールの見た目と日本語表示を確認するための最小構成です。

## Account Console

### URL
- `http://localhost:8080/realms/demo/account/`

### demo-app ����̑J��
1. `http://localhost:3000` ���J���܂��B
2. Keycloak �Ƀ��O�C�����܂��B
3. ��ʓ��� `�A�J�E���g�ݒ���J��` �����N���� Account Console �ɑJ�ڂ��܂��B

### ���[�U�[���g���ύX�ł�����
- Email
- Given name
- Family name
- Preferred username
- Locale
- Department
- Job title
- Password
- OTP / TOTP
- �Z�b�V�����m�F

### ���[�U�[���g���ύX�ł��Ȃ����
- Organization
- �Ǘ��҂��ی삷��V�X�e������

### ���[���A�h���X�ύX
1. Account Console �� Email ���X�V���܂��B
2. �m�F���[���� Mailpit �ɓ͂��܂��B
3. �m�F�����N�������ƕύX���������܂��B
4. Admin Console �ł͊m�F������ɍX�V��̃��[���A�h���X�����f����܂��B

### �p�X���[�h�ύX
1. Account Console �Ō��݂̃p�X���[�h����͂��܂��B
2. �V�����p�X���[�h��ݒ肵�܂��B
3. �p�X���[�h�|���V�[�Ɨ����`�F�b�N���K�p����܂��B
4. �ύX��͋��p�X���[�h�Ń��O�C���ł��܂���B

### MFA / OTP
1. Account Console �� Security / OTP ����ݒ肵�܂��B
2. QR �R�[�h�܂��̓V�[�N���b�g��F�؃A�v���ɓo�^���܂��B
3. ���񃍃O�C���ȍ~�� OTP ���v������܂��B
4. �ݒ������ Account Console ������{�ł��܂��B

### �Z�b�V�����Ǘ�
1. Account Console �� Sessions �Ō��݂̃Z�b�V�������m�F���܂��B
2. ���Z�b�V�������I���ł��܂��B
3. Account Console ���烍�O�A�E�g����ƁAKeycloak �Z�b�V�������I�����܂��B
4. demo-app ���͎��񃊃N�G�X�g�Ŗ��F�؏�ԂɂȂ�܂��B

### User Profile �̐���

| ���� | �K�{ | �ҏW���� | �o���f�[�V���� |
|---|---|---|---|
| `email` | �K�{ | ���[�U�[ / �Ǘ��� | email, length(255) |
| `firstName` | �K�{ | ���[�U�[ / �Ǘ��� | length(1-64) |
| `lastName` | �K�{ | ���[�U�[ / �Ǘ��� | length(1-64) |
| `preferred_username` | �C�� | ���[�U�[ / �Ǘ��� | length(3-32), pattern `^[A-Za-z0-9_-]+$` |
| `locale` | �C�� | ���[�U�[ / �Ǘ��� | length(35), options `ja`, `en` |
| `organization` | �C�� | �Ǘ��҂̂� | length(1-100) |
| `department` | �C�� | ���[�U�[ / �Ǘ��� | length(1-100) |
| `job_title` | �C�� | ���[�U�[ / �Ǘ��� | length(1-100) |

### Mailpit �Ŋm�F���郁�[��
- Email Update Confirmation
- Verify Email
- Forgot Password
- Execute Actions Email

### Terraform �ŊǗ��ł��Ă���ݒ�
- Realm �� login theme / email theme
- Password policy
- SMTP �ݒ�
- Events
- User Profile �̑����ƌ���

### �Ǘ���ʂŎ蓮�m�F���K�v�Ȑݒ�
- Account Console �̌�����
- OTP �ݒ��̎��ۂ̔F�؃t���[
- �Z�b�V�����I�����̃u���E�U����
- Mailpit ��̍ŏI������

## 今回のアカウント管理追加

- demo-app のログイン後画面から `アカウント設定を開く` で Account Console に遷移できます。
- Account Console では、`email` / `firstName` / `lastName` / `preferred_username` / `locale` / `department` / `job_title` / パスワード / OTP / セッションを確認できます。
- `organization` は管理者のみ編集可能です。
- メールアドレス変更時は Mailpit に確認メールが届きます。
- パスワード変更は現在のパスワードとパスワードポリシーの確認を伴います。
- demo-app 側は Keycloak セッションに従ってログアウト状態へ戻ります。

## Application Initiated Action (AIA)

### できること
- demo-app から Keycloak の Required Action を直接開始できます。
- PKCE を使う通常ログインフローと同じ client で動作します。
- Account Console へのリンクとは別の導線です。

### demo-app のボタン
- `プロフィールを更新する`  -> `UPDATE_PROFILE`
- `メールアドレスを変更する` -> `UPDATE_EMAIL`
- `パスワードを変更する` -> `UPDATE_PASSWORD`
- `OTPを設定する` -> `CONFIGURE_TOTP`
- `アカウント設定を開く` -> Account Console へのリンク

### Keycloak 側の確認ポイント
- `Realm settings` > `Required Actions` で以下が有効になっていることを確認します。
  - `UPDATE_PROFILE`
  - `UPDATE_EMAIL`
  - `UPDATE_PASSWORD`
  - `CONFIGURE_TOTP`
- `UPDATE_EMAIL` は無効だとメール変更の AIA が起動しません。
- `demo-app` の `Valid Redirect URIs` に `http://localhost:3000/*` が登録されていることを確認します。
- `pkceMethod = S256` のままでも、`keycloak.login({ action })` で AIA を開始できます。

### 検証手順
1. `http://localhost:3000` にアクセスして Keycloak にログインします。
2. ログイン後の `アカウント操作` セクションから各ボタンを押します。
3. それぞれの Required Action 画面に遷移することを確認します。
4. 完了後に demo-app に戻ることを確認します。
5. `UPDATE_EMAIL` は Mailpit に確認メールが届くことも確認します。

### 補足
- AIA は Required Action をアプリ起点で開始する仕組みです。
- Account Console は別機能なので、`アカウント設定を開く` は AIA ではありません。

## Terraform で管理する Required Actions

- `UPDATE_PROFILE`
- `UPDATE_EMAIL`
- `UPDATE_PASSWORD`
- `CONFIGURE_TOTP`

### 補足
- これらは demo-app の Application Initiated Action で使います。
- `UPDATE_EMAIL` を使う場合は、Realm の Required Actions で有効化されている必要があります。
- 既定では `enabled = true` にしていますが、`default_action = false` にしているため、ログイン時に常時強制はしません。

## info.ftl のアプリに戻るリンク

- `info.ftl` の `アプリに戻る` リンクは固定 URL ではありません。
- 優先順位は次のとおりです。
  1. Client Attribute `app_return_url`
  2. Client Base URL
  3. theme.properties の `appReturnUrl`
  4. `/`
- 複数 Client で同じテーマを使う場合は、Client ごとに `app_return_url` を設定してください。
- Action Token 完了画面では client 情報が取れないことがあるため、fallback を用意しています。
- 本番では `Valid Redirect URIs` や許可ドメインと整合する URL だけを設定してください。

### demo-app の推奨設定
- Root URL: `http://localhost:3000`
- Base URL: `http://localhost:3000/account-action-complete`
- Valid Redirect URIs: `http://localhost:3000/*`
- Web Origins: `http://localhost:3000`
- 可能であれば Client Attribute `app_return_url` に `http://localhost:3000/account-action-complete` を設定します。
- Terraform では `base_url` と `extra_config.app_return_url` を併用しています。

### Client の戻り先設定
- `demo-app` では `base_url` を `http://localhost:3000/account-action-complete` に設定しています。
- 併せて `extra_config.app_return_url` にも同じ値を入れています。
- もし現在の Keycloak 画面やバージョンで `client.attributes` として見えない場合でも、`base_url` が fallback になります。

## AIA の再認証タイミング

Keycloak の Application Initiated Action (AIA) では、Required Action ごとに「Maximum Age of Authentication」を設定できます。これは、最後の認証から何秒経っていると再認証を求めるかを表します。

- デフォルトは 300 秒です
- `0` を設定すると、常に再認証を要求します
- `prompt=login` や `max_age` を demo-app 側で明示すると、Keycloak 側の Required Action 設定よりも強く効く場合があります

### 現在の設定

| Required Action | 用途 | 最大認証経過時間 |
|---|---|---:|
| `UPDATE_PROFILE` | プロフィール更新 | `3600` 秒 |
| `UPDATE_EMAIL` | メールアドレス変更 | `300` 秒 |
| `UPDATE_PASSWORD` | パスワード変更 | `300` 秒 |
| `CONFIGURE_TOTP` | OTP 設定 | `300` 秒 |

### Terraform での管理

`terraform/keycloak/required_actions.tf` で以下を管理しています。

- `keycloak_required_action.update_profile`
- `keycloak_required_action.update_email`
- `keycloak_required_action.update_password`
- `keycloak_required_action.configure_totp`

各 Required Action の `config.max_auth_age` に数値を入れています。

### demo-app での確認手順

1. demo-app にログインします
2. 「プロフィールを更新する」を実行します
3. ログイン直後は再認証なしで進めることを確認します
4. 5 分後に再度実行し、`UPDATE_PROFILE` はまだ再認証なしで進めることを確認します
5. 1 時間超過後に再度実行し、再認証が要求されることを確認します
6. `UPDATE_EMAIL` / `UPDATE_PASSWORD` / `CONFIGURE_TOTP` は短い再認証間隔のままであることを確認します

### 本番での考え方

- `UPDATE_PROFILE` は UX を優先して長めにできます
- `UPDATE_EMAIL` / `UPDATE_PASSWORD` / `CONFIGURE_TOTP` は重要操作なので短めに保ちます
- 本番ではリスクに応じて秒数を見直してください

## Security Baseline for Production

このローカル環境は検証用ですが、実運用でデフォルトから変更したい設定をベースラインとして整理しています。Terraform で持てるものは `terraform/keycloak` に寄せ、残りは本番インフラ側で対処します。

### Realm Login Baseline

| 項目 | 既定からの方針 | 現在の実装 | 変更手段 | ローカル検証 |
|---|---|---|---|---|
| Verify Email | ON | Terraform 反映済み | Terraform | 可能 |
| Duplicate Emails | OFF | Terraform 反映済み | Terraform | 可能 |
| Forgot Password | ON | Terraform 反映済み | Terraform | 可能 |
| User Registration | 検証環境では ON、本番は要件次第で OFF も検討 | Terraform 反映済み | Terraform | 可能 |
| Remember Me | 本番では原則 OFF を推奨。必要な場合のみ ON | `false` | Terraform | 可能 |

### Password Policy Baseline

| ポリシー | 設定 | 現在の実装 | 変更手段 | ローカル検証 |
|---|---|---|---|---|
| 長さ | 12 以上 | 反映済み | Terraform | 可能 |
| 履歴 | 5 | 反映済み | Terraform | 可能 |
| ユーザー名禁止 | `notUsername` | 反映済み | Terraform | 可能 |
| メール禁止 | `notEmail` | 反映済み | Terraform | 可能 |
| 数字 | 1 文字以上 | 反映済み | Terraform | 可能 |
| 小文字 | 1 文字以上 | 反映済み | Terraform | 可能 |
| 大文字 | 1 文字以上 | 反映済み | Terraform | 可能 |
| 特殊文字 | 1 文字以上 | 反映済み | Terraform | 可能 |

### Brute Force Detection Baseline

| 項目 | 推奨値 | 現在の実装 | 変更手段 | ローカル検証 |
|---|---|---|---|---|
| 有効化 | ON | 反映済み | Terraform | 可能 |
| Temporary lockout | ON | 反映済み | Terraform | 可能 |
| Max login failures | 10 | 反映済み | Terraform | 可能 |
| Wait increment | 5 分 | 反映済み | Terraform | 可能 |
| Max wait | 30 分 | 反映済み | Terraform | 可能 |
| Failure reset time | 12 時間 | 反映済み | Terraform | 可能 |

### Client Baseline for demo-app

| 項目 | 推奨値 | 現在の実装 | 変更手段 | ローカル検証 |
|---|---|---|---|---|
| Client type | Public + PKCE S256 | 反映済み | Terraform | 可能 |
| Implicit Flow | OFF | 反映済み | Terraform | 可能 |
| Direct Access Grants | OFF | 反映済み | Terraform | 可能 |
| Service Accounts | OFF | 反映済み | Terraform | 可能 |
| Valid Redirect URIs | 必要最小限 | `http://localhost:3000/` のみ | Terraform | 可能 |
| Web Origins | `*` を使わない | `http://localhost:3000` | Terraform | 可能 |
| Valid Post Logout Redirect URIs | 必要最小限 | `http://localhost:3000/` のみ | Terraform | 可能 |

### Token / Session Baseline

| 項目 | 推奨値 | 現在の実装 | 変更手段 | ローカル検証 |
|---|---|---|---|---|
| Access Token Lifespan | 10 分 | 反映済み | Terraform | 可能 |
| SSO Session Idle | 1 時間 | 反映済み | Terraform | 可能 |
| SSO Session Max | 8 時間 | 反映済み | Terraform | 可能 |
| Offline Access | 原則使わない | client scope で付与しない | Terraform | 可能 |
| Reset Password link | 短め | `demo_user_action_token_lifespan` で管理 | Terraform | 可能 |
| Verify Email link | 要件に応じて調整 | `demo_user_action_token_lifespan` で管理 | Terraform | 可能 |

### AIA / Required Action Baseline

| Action | 方針 | 現在の実装 | 変更手段 | ローカル検証 |
|---|---|---|---|---|
| `UPDATE_PROFILE` | UX を優先して長め | `3600` 秒 | Terraform | 可能 |
| `UPDATE_EMAIL` | 重要操作なので短め | `300` 秒 | Terraform | 可能 |
| `UPDATE_PASSWORD` | 重要操作なので短め | `300` 秒 | Terraform | 可能 |
| `CONFIGURE_TOTP` | 重要操作なので短め | `300` 秒 | Terraform | 可能 |

### Events / Audit Baseline

| 項目 | 推奨値 | 現在の実装 | 変更手段 | ローカル検証 |
|---|---|---|---|---|
| User Events | ON | 反映済み | Terraform | 可能 |
| Admin Events | ON | 反映済み | Terraform | 可能 |
| Admin Events details | ON | 反映済み | Terraform | 可能 |
| 対象イベント | REGISTER / VERIFY_EMAIL / LOGIN_ERROR / UPDATE_PASSWORD / UPDATE_EMAIL / ロック系 | 反映済み | Terraform | 可能 |

### Admin Security Baseline

| 項目 | 推奨 | 変更手段 | ローカル検証 |
|---|---|---|---|
| `admin/admin` 利用 | 本番では禁止 | README / 運用 | ローカルのみ |
| 管理者 MFA | 本番必須 | 管理画面 / Flow | 本番のみ |
| Terraform 用 Client Secret | Git 管理しない | `.env` / Secrets Manager | 可能 |
| Terraform 用 Client 権限 | 最小権限 | Keycloak で付与 | 可能 |

### Production / AWS Baseline

| 項目 | 対応方針 | ローカル検証 |
|---|---|---|
| `start-dev` | 本番では使わない | ローカルのみ |
| `KC_HOSTNAME` | 固定する | 本番のみ |
| HTTPS | 必須 | 本番のみ |
| Reverse Proxy headers | 正しく設定する | 本番のみ |
| 管理ポート 9000 | 外部公開しない | 本番のみ |
| DB | RDS PostgreSQL を使う | 本番のみ |
| Secret | Secrets Manager / SSM を使う | 本番のみ |
| WAF | Rate limit を検討する | 本番のみ |
| Admin Console | IP 制限 / VPN 制限する | 本番のみ |

### 未対応・未検証

- `remember me` を本番で ON にするかは、セッション要件と端末共有リスクを見て決める必要があります
- `UPDATE_EMAIL` と `VERIFY_EMAIL` のリンク寿命は、運用要件に合わせて再調整してください
- `Action Token` の寿命は、メール運用やサポート体制に応じて見直してください
- 本番の厳密な挙動確認は、ECS / ALB / RDS / WAF を使った環境で別途検証が必要です

### ローカルでの確認ポイント

- `terraform plan` で差分が出ないこと
- `terraform apply` 後に Required Action / Realm / Client / Events が反映されること
- demo-app からログイン / 登録 / AIA / Account Console に遷移できること
- Mailpit に Verify Email / Forgot Password / Execute Actions のメールが届くこと
- 10 回ログイン失敗で一時ロックされること
- 失敗後に一定時間で解除されること
- `UPDATE_PROFILE` は長めの猶予で再認証されること
- `UPDATE_EMAIL` / `UPDATE_PASSWORD` / `CONFIGURE_TOTP` は短めの猶予で再認証されること
