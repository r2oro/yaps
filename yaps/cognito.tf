# Define coognito user pool and identity pool provider Amazon login
resource "aws_cognito_user_pool" "pets-admins" {
  name                       = "pets-admins"

  # Enable email verification only
  auto_verified_attributes = ["email"]
  
  # Allow users to sign in with email
  username_attributes = ["email"]
  
  # Email verification configuration
  verification_message_template {
    default_email_option  = "CONFIRM_WITH_CODE"
    email_message         = "Your verification code is {####}"
    email_subject         = "Your verification code"
  }

  # Email configuration using Cognito default
  email_configuration {
    email_sending_account = "COGNITO_DEFAULT"
  }

  # Password policy
  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_numbers   = true
    require_symbols   = true
    require_uppercase = true
  }

  # Account recovery using email only
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  # User attributes schema
  schema {
    attribute_data_type = "String"
    name               = "email"
    required           = true
    mutable            = true
  }
}



resource "aws_cognito_user_pool_domain" "pets-admins" {
  domain       = "pets-admins-domain"
  user_pool_id = aws_cognito_user_pool.pets-admins.id

}
resource "aws_cognito_user_pool_client" "pets-admins-client" {
  name            = "pets-admins-client"
  user_pool_id    = aws_cognito_user_pool.pets-admins.id
  generate_secret = false
  
    # Required for hosted UI
  allowed_oauth_flows                   = ["code"]
  allowed_oauth_scopes                  = ["openid",]
  allowed_oauth_flows_user_pool_client  = true
  callback_urls                         = ["https://www.google.com"]
  supported_identity_providers          = ["COGNITO"]

  explicit_auth_flows = [
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH"
  ]

  # Token validity settings
  access_token_validity   = 1
  id_token_validity       = 1
  refresh_token_validity  = 30
  token_validity_units {
    access_token  = "days"
    id_token      = "days"
    refresh_token = "days"
  }

  # Prevent user existence errors
  prevent_user_existence_errors = "ENABLED"

  # Read and write attributes
  read_attributes = [
    "email",
    "email_verified"
  ]

  write_attributes = [
    "email"
  ]
}

resource "aws_cognito_identity_pool" "pets-admins-identity-pool" {
  identity_pool_name               = "pets-admins-identity-pool"
  allow_unauthenticated_identities = false

  cognito_identity_providers {
    client_id     = aws_cognito_user_pool_client.pets-admins-client.id
    provider_name = aws_cognito_user_pool.pets-admins.endpoint
  }
}

data "env_variable" "admin_user_email" {
  name = "PETS_ADMIN_USER_EMAIL"
}

data "env_variable" "admin_user_password" {
  name = "PETS_ADMIN_USER_PASSWORD"
}

resource "aws_cognito_user" "pets-admins-user" {
  user_pool_id = aws_cognito_user_pool.pets-admins.id
  username     = data.env_variable.admin_user_email.value
  attributes = {
    email        = data.env_variable.admin_user_email.value
  }
  password             = data.env_variable.admin_user_password.value
  force_alias_creation = false
  validation_data = {
    "email"        = data.env_variable.admin_user_email.value
  }
  # Do not require password change on first login
  lifecycle {
    ignore_changes = [password]
  }
}
