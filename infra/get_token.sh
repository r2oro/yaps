# Get Beearer Token from Cognito User Pool
# Usage: ./get_token.sh <username> <password

curl -s --location 'https://cognito-idp.us-east-1.amazonaws.com/' \
--header 'Content-Type:  application/x-amz-json-1.1' \
--header 'X-Amz-Target:  AWSCognitoIdentityProviderService.InitiateAuth' \
--data-raw '{
    "AuthFlow": "USER_PASSWORD_AUTH",
    "ClientId": "'$(terraform output --raw cognito_app_client_id)'",
    "AuthParameters": {
        "USERNAME": "'$PETS_ADMIN_USER_EMAIL'",
        "PASSWORD": "'$PETS_ADMIN_USER_PASSWORD'"
    }
}' | jq -r .AuthenticationResult.IdToken
