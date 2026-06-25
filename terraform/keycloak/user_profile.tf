resource "keycloak_realm_user_profile" "demo" {
  realm_id                   = keycloak_realm.demo.id
  unmanaged_attribute_policy = "ADMIN_EDIT"

  attribute {
    name         = "username"
    display_name = "Username"

    permissions {
      view = ["admin"]
      edit = ["admin"]
    }

    validator {
      name = "length"
      config = {
        min = "3"
        max = "255"
      }
    }
  }

  attribute {
    name               = "email"
    display_name       = "Email address"
    required_for_roles = ["user"]

    annotations = {
      inputType = "html5-email"
    }

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name   = "email"
      config = {}
    }

    validator {
      name = "length"
      config = {
        max = "255"
      }
    }
  }

  attribute {
    name               = "firstName"
    display_name       = "Given name"
    required_for_roles = ["user"]

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        min = "1"
        max = "64"
      }
    }
  }

  attribute {
    name               = "lastName"
    display_name       = "Family name"
    required_for_roles = ["user"]

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        min = "1"
        max = "64"
      }
    }
  }

  attribute {
    name         = "preferred_username"
    display_name = "Preferred username"

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        min = "3"
        max = "32"
      }
    }

    validator {
      name = "pattern"
      config = {
        pattern = "^[A-Za-z0-9_-]+$"
      }
    }
  }

  attribute {
    name         = "locale"
    display_name = "Locale"

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        max = "35"
      }
    }

    validator {
      name = "options"
      config = {
        options = jsonencode(["ja", "en"])
      }
    }
  }

  attribute {
    name         = "organization"
    display_name = "Organization"

    permissions {
      view = ["admin"]
      edit = ["admin"]
    }

    validator {
      name = "length"
      config = {
        min = "1"
        max = "100"
      }
    }
  }

  attribute {
    name         = "department"
    display_name = "Department"

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        min = "1"
        max = "100"
      }
    }
  }

  attribute {
    name         = "job_title"
    display_name = "Job title"

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        min = "1"
        max = "100"
      }
    }
  }

  attribute {
    name         = "birthdate"
    display_name = "Birthdate"

    annotations = {
      inputType = "html5-date"
    }

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name   = "iso-date"
      config = {}
    }
  }

  attribute {
    name         = "gender"
    display_name = "Gender"

    annotations = {
      inputType = "select"
    }

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "options"
      config = {
        options = jsonencode([
          "female",
          "male",
          "other",
          "unspecified",
        ])
      }
    }
  }

  attribute {
    name         = "address"
    display_name = "Address"

    annotations = {
      inputType = "textarea"
    }

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        max = "512"
      }
    }
  }

  attribute {
    name         = "phone_number"
    display_name = "Phone number"

    annotations = {
      inputType = "html5-tel"
    }

    permissions {
      view = ["user", "admin"]
      edit = ["user", "admin"]
    }

    validator {
      name = "length"
      config = {
        max = "32"
      }
    }

    validator {
      name = "pattern"
      config = {
        pattern = "^[0-9+(). -]{7,32}$"
      }
    }
  }

  group {
    name                = "user-metadata"
    display_header      = "User profile"
    display_description = "アカウント設定と登録画面で表示する基本属性です。"
  }
}
