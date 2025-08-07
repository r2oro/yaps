# Output the Lambda function ARN
output "pet_lambda_arn" {
  value       = aws_lambda_function.pet_lambda.arn
  description = "ARN of the pet Lambda function"
}
# Output the DynamoDB table name
output "pets_table_name"    {
  value       = aws_dynamodb_table.pets.name
  description = "Name of the DynamoDB table for pets"
}
# Output the IAM role ARN for Lambda execution
output "lambda_exec_role_arn" {
    value       = aws_iam_role.lambda_role.arn
    description = "ARN of the IAM role for Lambda execution"    
}

output "pet_api_url" {
    value = aws_api_gateway_stage.pets_api_stage.invoke_url
    description = "Invoke URL for the Pet API"
}