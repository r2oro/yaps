variable "pets_table_name" {
  description = "Name of the DynamoDB table for pets"
  type        = string
  default     = "pets"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "pet_lambda"
}

data "aws_region" "current_region" {
  
}