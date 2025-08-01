output "namespace" {
  value = var.namespace
}

output "apigateway_id" {
  value = aws_api_gateway_rest_api.pets_api.id
}

output "apigateway_uri" {
  value = aws_api_gateway_stage.example.invoke_url
}
