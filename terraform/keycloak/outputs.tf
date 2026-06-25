output "demo_realm_name" {
  value       = keycloak_realm.demo.realm
  description = "作成された demo Realm 名"
}

output "sample_app_client_id" {
  value       = keycloak_openid_client.sample_app.client_id
  description = "作成された OIDC Client ID"
}

output "sample_app_client_internal_id" {
  value       = keycloak_openid_client.sample_app.id
  description = "Keycloak 内部での Client ID"
}

output "app_roles" {
  value = [
    keycloak_role.app_user.name,
    keycloak_role.app_admin.name,
  ]
  description = "作成された Realm Role 一覧"
}
