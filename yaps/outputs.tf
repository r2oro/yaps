output "pet_api_url" {
    value = aws_api_gateway_stage.pets_api_stage.invoke_url
    description = "Invoke URL for the Pet API"
}

output "login_url" {
  value = "https://${aws_cognito_user_pool_domain.pets-admins.domain}.auth.us-east-1.amazoncognito.com/login?client_id=${aws_cognito_user_pool_client.pets-admins-client.id}&response_type=code&redirect_uri=https://www.google.com"
}

output "cognito_app_client_id" {
  value = aws_cognito_user_pool_client.pets-admins-client.id
  description = "Cognito App Client ID for Pets Admins"
}

output "auhentication_token_url" {
  value = "https://${aws_cognito_user_pool_domain.pets-admins.domain}.auth.us-east-1.amazoncognito.com/oauth2/token"
  description = "URL to obtain authentication token from Cognito"
}