resource "keycloak_role" "app_user" {
  # 一般利用者向けの Realm Role
  realm_id    = keycloak_realm.demo.id
  name        = "app-user"
  description = "標準的なアプリ利用者ロール"
}

resource "keycloak_role" "app_admin" {
  # 管理者向けの Realm Role
  realm_id    = keycloak_realm.demo.id
  name        = "app-admin"
  description = "管理者向けアプリロール"
}
