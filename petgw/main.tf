data "aws_region" "current" {
}

data "aws_caller_identity" "current" {
}

#apigw role
resource "aws_api_gateway_account" "apigw_account" {
  depends_on          = [aws_iam_role_policy.cloudwatch]
  cloudwatch_role_arn = aws_iam_role.cloudwatch.arn
}

resource "aws_iam_role" "cloudwatch" {
  name = "api_gateway_cloudwatch_global-${var.namespace}"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "",
      "Effect": "Allow",
      "Principal": {
        "Service": "apigateway.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "cloudwatch" {
  name = "default"
  role = aws_iam_role.cloudwatch.id

  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "logs:CreateLogGroup",
                "logs:CreateLogStream",
                "logs:DescribeLogGroups",
                "logs:DescribeLogStreams",
                "logs:PutLogEvents",
                "logs:GetLogEvents",
                "logs:FilterLogEvents"
            ],
            "Resource": "*"
        }
    ]
}
EOF
}

resource "aws_api_gateway_rest_api" "pets_api" {
  name        = "${var.namespace}-pets-api"
  description = "This api proxies all request to a lambda handler for pets"
  body       = file("${path.module}/api.json")
}

resource "aws_api_gateway_deployment" "example" {
    depends_on = [aws_api_gateway_rest_api.pets_api]
    rest_api_id = aws_api_gateway_rest_api.pets_api.id
 }

resource "aws_api_gateway_stage" "example" {
    stage_name = "test"
    rest_api_id = aws_api_gateway_rest_api.pets_api.id
    deployment_id = aws_api_gateway_deployment.example.id
}
 

