resource "keycloak_required_action" "update_profile" {
  realm_id       = keycloak_realm.demo.id
  alias          = "UPDATE_PROFILE"
  name           = "Update Profile"
  enabled        = true
  default_action = false
  config = {
    max_auth_age = tostring(var.update_profile_required_action_max_auth_age)
  }
}

resource "keycloak_required_action" "update_email" {
  realm_id       = keycloak_realm.demo.id
  alias          = "UPDATE_EMAIL"
  name           = "Update Email"
  enabled        = true
  default_action = false
  config = {
    max_auth_age = tostring(var.update_email_required_action_max_auth_age)
  }
}

resource "keycloak_required_action" "update_password" {
  realm_id       = keycloak_realm.demo.id
  alias          = "UPDATE_PASSWORD"
  name           = "Update Password"
  enabled        = true
  default_action = false
  config = {
    max_auth_age = tostring(var.update_password_required_action_max_auth_age)
  }
}

resource "keycloak_required_action" "configure_totp" {
  realm_id       = keycloak_realm.demo.id
  alias          = "CONFIGURE_TOTP"
  name           = "Configure OTP"
  enabled        = true
  default_action = false
  config = {
    max_auth_age = tostring(var.configure_totp_required_action_max_auth_age)
  }
}
