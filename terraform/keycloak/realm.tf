resource "keycloak_realm" "demo" {
  # Terraform で作成する検証用 Realm
  realm                                    = var.demo_realm_name
  enabled                                  = true
  display_name                             = var.demo_realm_display_name
  login_theme                              = var.demo_login_theme
  email_theme                              = "tableau-assistant"
  registration_allowed                     = true
  reset_password_allowed                   = true
  verify_email                             = true
  login_with_email_allowed                 = true
  remember_me                              = false
  duplicate_emails_allowed                 = false
  edit_username_allowed                    = false
  registration_email_as_username           = true
  password_policy                          = var.demo_password_policy
  access_token_lifespan                    = var.demo_access_token_lifespan
  sso_session_idle_timeout                 = var.demo_sso_session_idle_timeout
  sso_session_max_lifespan                 = var.demo_sso_session_max_lifespan
  action_token_generated_by_user_lifespan  = var.demo_user_action_token_lifespan
  action_token_generated_by_admin_lifespan = var.demo_admin_action_token_lifespan

  smtp_server {
    allow_utf8 = true
    host       = var.smtp_host
    port       = tostring(var.smtp_port)
    from       = var.smtp_from
    ssl        = var.smtp_ssl
    starttls   = var.smtp_starttls

    dynamic "auth" {
      for_each = var.smtp_auth_enabled ? [1] : []
      content {
        username = var.smtp_username
        password = var.smtp_password
      }
    }
  }

  security_defenses {
    brute_force_detection {
      max_login_failures               = 10
      wait_increment_seconds           = 300
      max_failure_wait_seconds         = 1800
      failure_reset_time_seconds       = 43200
      permanent_lockout                = false
      max_temporary_lockouts           = 0
      quick_login_check_milli_seconds  = 1000
      minimum_quick_login_wait_seconds = 0
    }
  }
}
