# petgw/main.tf
# Simple API Gateway setup for a pets API

#apigw role
resource "aws_api_gateway_account" "apigw_account" {
  depends_on          = [aws_iam_role_policy.cloudwatch]
  cloudwatch_role_arn = aws_iam_role.cloudwatch.arn
}

# IAM role for CloudWatch logging
resource "aws_iam_role" "cloudwatch" {
  name = "api_gateway_cloudwatch_global-${var.namespace}"
  assume_role_policy = file("${path.module}/assume_role_policy.json")
}

# IAM policy for CloudWatch logging
resource "aws_iam_role_policy" "cloudwatch" {
  name = "default"
  role = aws_iam_role.cloudwatch.id
  policy = file("${path.module}/cloudwatch_policy.json")
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "pets_api" {
  name        = "${var.namespace}-pets-api"
  description = "Pets rest API"
  body       = file("${path.module}/api.json")
}

# API Gateway deployment and stage
resource "aws_api_gateway_deployment" "example" {
    depends_on = [aws_api_gateway_rest_api.pets_api]
    rest_api_id = aws_api_gateway_rest_api.pets_api.id
 }

# API Gateway stage
resource "aws_api_gateway_stage" "example" {
  stage_name    = "test"
  rest_api_id   = aws_api_gateway_rest_api.pets_api.id
  deployment_id = aws_api_gateway_deployment.example.id

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gw_logs.arn
    format          = jsonencode({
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

resource "aws_cloudwatch_log_group" "api_gw_logs" {
  name = "/aws/apigateway/${var.namespace}-pets-api"
  retention_in_days = 14
}


