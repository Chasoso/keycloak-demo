resource "keycloak_realm_events" "demo" {
  # 検証用 Realm のイベント設定
  realm_id                     = keycloak_realm.demo.id
  events_enabled               = true
  admin_events_enabled         = true
  admin_events_details_enabled = true
  events_listeners             = ["jboss-logging"]
  enabled_event_types = [
    "LOGIN",
    "LOGIN_ERROR",
    "REGISTER",
    "REGISTER_ERROR",
    "VERIFY_EMAIL",
    "VERIFY_EMAIL_ERROR",
    "RESET_PASSWORD",
    "RESET_PASSWORD_ERROR",
    "UPDATE_PASSWORD",
    "UPDATE_PASSWORD_ERROR",
    "USER_DISABLED_BY_TEMPORARY_LOCKOUT",
    "USER_DISABLED_BY_TEMPORARY_LOCKOUT_ERROR",
    "UPDATE_PROFILE",
    "UPDATE_PROFILE_ERROR",
    "UPDATE_EMAIL",
    "UPDATE_EMAIL_ERROR",
  ]
}
