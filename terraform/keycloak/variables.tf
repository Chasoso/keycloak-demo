variable "keycloak_url" {
  description = "Terraform Provider が接続する Keycloak のベース URL"
  type        = string
  default     = "http://localhost:8080"
}

variable "bootstrap_realm" {
  description = "Terraform が最初に接続する Realm 名"
  type        = string
  default     = "master"
}

variable "bootstrap_client_id" {
  description = "Terraform 用ブートストラップ Client の Client ID"
  type        = string
  default     = "terraform"
}

variable "bootstrap_client_secret" {
  description = "Terraform 用ブートストラップ Client の Secret"
  type        = string
  sensitive   = true
}

variable "bootstrap_username" {
  description = "Terraform Provider が初回接続に使う管理ユーザー名"
  type        = string
  default     = "admin"
}

variable "bootstrap_password" {
  description = "Terraform Provider が初回接続に使う管理ユーザーのパスワード"
  type        = string
  sensitive   = true
}

variable "demo_realm_name" {
  description = "作成する検証用 Realm の名前"
  type        = string
  default     = "demo"
}

variable "demo_realm_display_name" {
  description = "検証用 Realm の表示名"
  type        = string
  default     = "Demo Realm"
}

variable "demo_login_theme" {
  description = "検証用 Realm に設定するログインテーマ名"
  type        = string
  default     = "tableau-assistant"
}

variable "demo_password_policy" {
  description = "検証用 Realm に適用するパスワードポリシー"
  type        = string
  default     = "length(12) and digits(1) and lowerCase(1) and upperCase(1) and specialChars(1) and notUsername and notEmail and passwordHistory(5)"
}

variable "smtp_host" {
  description = "検証用 Realm が利用する SMTP ホスト名"
  type        = string
  default     = "mailpit"
}

variable "smtp_port" {
  description = "検証用 Realm が利用する SMTP ポート"
  type        = number
  default     = 1025
}

variable "smtp_from" {
  description = "検証用 Realm から送信する From アドレス"
  type        = string
  default     = "noreply@example.local"
}

variable "smtp_ssl" {
  description = "SMTP で SSL を使うかどうか"
  type        = bool
  default     = false
}

variable "smtp_starttls" {
  description = "SMTP で StartTLS を使うかどうか"
  type        = bool
  default     = false
}

variable "smtp_auth_enabled" {
  description = "SMTP 認証を使うかどうか"
  type        = bool
  default     = false
}

variable "smtp_username" {
  description = "SMTP 認証を使う場合のユーザー名"
  type        = string
  default     = null
}

variable "smtp_password" {
  description = "SMTP 認証を使う場合のパスワード"
  type        = string
  sensitive   = true
  default     = null
}

variable "sample_app_client_id" {
  description = "既存の検証用 OIDC Client の Client ID"
  type        = string
  default     = "sample-app"
}

variable "sample_app_client_name" {
  description = "既存の検証用 OIDC Client の表示名"
  type        = string
  default     = "Sample App"
}

variable "sample_app_redirect_uri" {
  description = "既存の検証用 OIDC Client の Redirect URI"
  type        = string
  default     = "http://localhost:3000/callback"
}

variable "sample_app_web_origin" {
  description = "既存の検証用 OIDC Client の Web Origin"
  type        = string
  default     = "http://localhost:3000"
}

variable "demo_app_client_id" {
  description = "demo-app 用の OIDC Client ID"
  type        = string
  default     = "demo-app"
}

variable "demo_app_client_name" {
  description = "demo-app 用の OIDC Client 表示名"
  type        = string
  default     = "Demo App"
}

variable "demo_app_redirect_uri" {
  description = "demo-app 用の Valid Redirect URI"
  type        = string
  default     = "http://localhost:3000/"
}

variable "demo_app_web_origin" {
  description = "demo-app 用の Web Origin"
  type        = string
  default     = "http://localhost:3000"
}

variable "demo_app_post_logout_redirect_uri" {
  description = "demo-app 用の Valid Post Logout Redirect URI"
  type        = string
  default     = "http://localhost:3000/"
}

variable "demo_app_root_url" {
  description = "demo-app 逕ｨ縺ｮ Root URL"
  type        = string
  default     = "http://localhost:3000"
}

variable "demo_app_base_url" {
  description = "info 逕ｻ髱｢縺ｧ蠕・ｱ玖ｻ雁屓縺励※謌ｻ繧九し繝悶Λ繝・ヨ"
  type        = string
  default     = "http://localhost:3000/account-action-complete"
}

variable "demo_app_return_url" {
  description = "Client attribute app_return_url 縺ｮ蠕上＆繝ｫ値"
  type        = string
  default     = "http://localhost:3000/account-action-complete"
}

variable "update_profile_required_action_max_auth_age" {
  description = "UPDATE_PROFILE の AIA 再認証までの最大経過時間（秒）"
  type        = number
  default     = 3600
}

variable "update_email_required_action_max_auth_age" {
  description = "UPDATE_EMAIL の AIA 再認証までの最大経過時間（秒）"
  type        = number
  default     = 300
}

variable "update_password_required_action_max_auth_age" {
  description = "UPDATE_PASSWORD の AIA 再認証までの最大経過時間（秒）"
  type        = number
  default     = 300
}

variable "configure_totp_required_action_max_auth_age" {
  description = "CONFIGURE_TOTP の AIA 再認証までの最大経過時間（秒）"
  type        = number
  default     = 300
}

variable "demo_access_token_lifespan" {
  description = "demo Realm の Access Token 有効期限"
  type        = string
  default     = "10m0s"
}

variable "demo_sso_session_idle_timeout" {
  description = "demo Realm の SSO Session Idle"
  type        = string
  default     = "1h0m0s"
}

variable "demo_sso_session_max_lifespan" {
  description = "demo Realm の SSO Session Max"
  type        = string
  default     = "8h0m0s"
}

variable "demo_user_action_token_lifespan" {
  description = "ユーザー起点のメールリンクや AIA 用アクション・トークン有効期限"
  type        = string
  default     = "15m0s"
}

variable "demo_admin_action_token_lifespan" {
  description = "管理者起点のアクション・トークン有効期限"
  type        = string
  default     = "12h0m0s"
}
