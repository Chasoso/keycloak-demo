provider "keycloak" {
  # master Realm に接続して初期設定を作成する
  url           = var.keycloak_url
  realm         = var.bootstrap_realm
  client_id     = "admin-cli"
  username      = var.bootstrap_username
  password      = var.bootstrap_password
  initial_login = false
}
