# API Gateway and Lambda Function for Pet Management
# This Terraform configuration sets up an API Gateway and a Lambda function
# to handle POST, PUT, GET and DELETE requests for creating and updating pets in a DynamoDB database.
resource "aws_api_gateway_account" "pet_api_account" {
  depends_on = [
    aws_iam_role_policy.cloudwatch,
    aws_cloudwatch_log_group.api_gw_logs
  ]
  cloudwatch_role_arn = aws_iam_role.cloudwatch.arn
}

#
# IAM role for CloudWatch logging
#
resource "aws_iam_role" "cloudwatch" {
  name = "api_gateway_cloudwatch_global"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "apigateway.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "cloudwatch" {
  name = "api_gateway_cloudwatch_policy"
  role = aws_iam_role.cloudwatch.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:PutLogEvents",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "api_gw_logs" {
  name = "/aws/apigateway/pets-api"
}

#
# API Gateway REST API
#
resource "aws_api_gateway_rest_api" "pet_api" {
  depends_on = [
    aws_iam_role_policy.cloudwatch,
    aws_api_gateway_account.pet_api_account
  ]
  name        = "PetAPI"
  description = "API for managing pets"
}

resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.pet_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.pet_api.execution_arn}/*/*"
}

resource "aws_api_gateway_deployment" "pet_api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.pet_api.id
  depends_on  = [
    # aws_lambda_function.pet_lambda,
    # aws_api_gateway_account.pet_api_account,
    # aws_iam_role.cloudwatch,
    aws_lambda_permission.apigw,
    aws_api_gateway_integration.get_pets_integration,
    aws_api_gateway_integration.post_pets_integration,
    aws_api_gateway_integration.get_pet_integration,
    aws_api_gateway_integration.put_pet_integration,
    aws_api_gateway_integration.delete_pet_integration
  ]
}

resource "aws_api_gateway_stage" "pets_api_stage" {
  stage_name    = "test"
  rest_api_id   = aws_api_gateway_rest_api.pet_api.id
  deployment_id = aws_api_gateway_deployment.pet_api_deployment.id

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gw_logs.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      ip             = "$context.identity.sourceIp"
      caller         = "$context.identity.caller"
      user           = "$context.identity.user"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      resourcePath   = "$context.resourcePath"
      status         = "$context.status"
      protocol       = "$context.protocol"
      requestBody    = "$context.requestBody"
      responseLength = "$context.responseLength"
    })
  }
  xray_tracing_enabled = true
}

resource "aws_api_gateway_authorizer" "pets_api_authorizer" {
  name = "PetsAdminsAuthorizer"
  rest_api_id = aws_api_gateway_rest_api.pet_api.id
  type = "COGNITO_USER_POOLS"
  provider_arns = [aws_cognito_user_pool.pets-admins.arn]
  identity_source = "method.request.header.Authorization"
  authorizer_uri = "arn:aws:apigateway:${data.aws_region.current_region.region}:cognito:action/Authorize"
  authorizer_result_ttl_in_seconds = 300
  
}
#
# API Gateway resources and methods for pets
#

# API for listing all pets and creating a new pet
resource "aws_api_gateway_resource" "pets" {
  rest_api_id = aws_api_gateway_rest_api.pet_api.id
  parent_id   = aws_api_gateway_rest_api.pet_api.root_resource_id
  path_part   = "pets"
}

resource "aws_api_gateway_method" "post_pets" {
  rest_api_id   = aws_api_gateway_rest_api.pet_api.id
  resource_id   = aws_api_gateway_resource.pets.id
  http_method   = "POST"
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.pets_api_authorizer.id
}
resource "aws_api_gateway_integration" "post_pets_integration" {
  rest_api_id             = aws_api_gateway_rest_api.pet_api.id
  resource_id             = aws_api_gateway_resource.pets.id
  http_method             = aws_api_gateway_method.post_pets.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.pet_lambda.invoke_arn
}

resource "aws_api_gateway_method" "get_pets" {
  rest_api_id   = aws_api_gateway_rest_api.pet_api.id
  resource_id   = aws_api_gateway_resource.pets.id
  http_method   = "GET"
  authorization = "NONE"
}
resource "aws_api_gateway_integration" "get_pets_integration" {
  rest_api_id             = aws_api_gateway_rest_api.pet_api.id
  resource_id             = aws_api_gateway_resource.pets.id
  http_method             = aws_api_gateway_method.get_pets.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.pet_lambda.invoke_arn
}

# API for individual pet operations
resource "aws_api_gateway_resource" "pet" {
  rest_api_id = aws_api_gateway_rest_api.pet_api.id
  parent_id   = aws_api_gateway_resource.pets.id
  path_part   = "{type}"
}

resource "aws_api_gateway_method" "get_pet" {
  rest_api_id   = aws_api_gateway_rest_api.pet_api.id
  resource_id   = aws_api_gateway_resource.pet.id
  http_method   = "GET"
  authorization = "NONE"
}
resource "aws_api_gateway_integration" "get_pet_integration" {
  rest_api_id             = aws_api_gateway_rest_api.pet_api.id
  resource_id             = aws_api_gateway_resource.pet.id
  http_method             = aws_api_gateway_method.get_pet.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.pet_lambda.invoke_arn
}

resource "aws_api_gateway_method" "put_pet" {
  rest_api_id   = aws_api_gateway_rest_api.pet_api.id
  resource_id   = aws_api_gateway_resource.pet.id
  http_method   = "PUT"
  request_parameters = {
    "method.request.querystring.param" = true
  }
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.pets_api_authorizer.id
}
resource "aws_api_gateway_integration" "put_pet_integration" {
  rest_api_id             = aws_api_gateway_rest_api.pet_api.id
  resource_id             = aws_api_gateway_resource.pet.id
  http_method             = aws_api_gateway_method.put_pet.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.pet_lambda.invoke_arn
  request_parameters = {
    "integration.request.querystring.param" = "method.request.querystring.param"
  }
}

resource "aws_api_gateway_method" "delete_pet" {
  rest_api_id   = aws_api_gateway_rest_api.pet_api.id
  resource_id   = aws_api_gateway_resource.pet.id
  http_method   = "DELETE"
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.pets_api_authorizer.id
}
resource "aws_api_gateway_integration" "delete_pet_integration" {
  rest_api_id             = aws_api_gateway_rest_api.pet_api.id
  resource_id             = aws_api_gateway_resource.pet.id
  http_method             = aws_api_gateway_method.delete_pet.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.pet_lambda.invoke_arn
}

