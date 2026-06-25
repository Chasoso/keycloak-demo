resource "keycloak_openid_client" "sample_app" {
  # 既存の検証用 OIDC Client
  realm_id  = keycloak_realm.demo.id
  client_id = var.sample_app_client_id
  name      = var.sample_app_client_name
  enabled   = true

  access_type                  = "PUBLIC"
  standard_flow_enabled        = true
  implicit_flow_enabled        = false
  direct_access_grants_enabled = false
  service_accounts_enabled     = false
  pkce_code_challenge_method   = "S256"

  valid_redirect_uris = [
    var.sample_app_redirect_uri,
  ]

  web_origins = [
    var.sample_app_web_origin,
  ]
}

resource "keycloak_openid_client" "demo_app" {
  # PKCE 対応の検証用 SPA
  realm_id  = keycloak_realm.demo.id
  client_id = var.demo_app_client_id
  name      = var.demo_app_client_name
  enabled   = true

  access_type                  = "PUBLIC"
  standard_flow_enabled        = true
  implicit_flow_enabled        = false
  direct_access_grants_enabled = false
  service_accounts_enabled     = false
  pkce_code_challenge_method   = "S256"
  root_url                     = var.demo_app_root_url
  base_url                     = var.demo_app_base_url
  extra_config = {
    app_return_url = var.demo_app_return_url
  }

  valid_redirect_uris = [
    var.demo_app_redirect_uri,
  ]

  valid_post_logout_redirect_uris = [
    var.demo_app_post_logout_redirect_uri,
  ]

  web_origins = [
    var.demo_app_web_origin,
  ]
}
