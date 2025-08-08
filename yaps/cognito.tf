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
    require_lowercase = false
    require_numbers   = false
    require_symbols   = false
    require_uppercase = false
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

output "login_url" {
  value = "https://${aws_cognito_user_pool_domain.pets-admins.domain}.auth.us-east-1.amazoncognito.com/login?client_id=${aws_cognito_user_pool_client.pets-admins-client.id}&response_type=code&redirect_uri=https://www.google.com"
}


# # IAM role for Cognito to send SNS messages
# resource "aws_iam_role" "cognito_sns_role" {
#   name = "cognito_sns_role"
#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Action = "sts:AssumeRole"
#         Effect = "Allow"
#         Principal = {
#           Service = "cognito-idp.amazonaws.com"
#         }
#       }
#     ]
#   })
# }

# # SNS topic for user pool
# resource "aws_sns_topic" "pets-admins-topic" {
#   name = "pets-admins-topic"
# }

# # SNS configuration for user pool
# resource "aws_cognito_user_pool_sns_configuration" "pets-admins-sns" {
#   user_pool_id   = aws_cognito_user_pool.pets-admins.id
#   external_id    = "pets-admins-sns"
#   sns_caller_arn = aws_iam_role.cognito_sns_role.arn
#   sns_topic_arn  = aws_sns_topic.pets-admins-topic.arn
#   sns_region     = "us-east-1"
# }

resource "aws_cognito_user_pool_client" "pets-admins-client" {
  name            = "pets-admins-client"
  user_pool_id    = aws_cognito_user_pool.pets-admins.id
  generate_secret = false
  
    # Required for hosted UI
  allowed_oauth_flows                 = ["code"]
  allowed_oauth_scopes                = ["openid"]
  allowed_oauth_flows_user_pool_client = true
  callback_urls                       = ["https://www.google.com"]
  supported_identity_providers        = ["COGNITO"]

  explicit_auth_flows = [
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH"
  ]

  # Token validity settings
  access_token_validity  = 60    # minutes
  id_token_validity     = 60    # minutes
  refresh_token_validity = 30   # days

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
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

resource "aws_cognito_user" "pets-admins-user" {
  user_pool_id = aws_cognito_user_pool.pets-admins.id
  username     = "artupior@gmail.com"
  attributes = {
    email        = "artupior@gmail.com"
  }
  password             = "DupaJas123!"
  force_alias_creation = false
  validation_data = {
    "email"        = "artupior@gmail.com"
  }
  # Do not require password change on first login
  lifecycle {
    ignore_changes = [password]
  }
}
