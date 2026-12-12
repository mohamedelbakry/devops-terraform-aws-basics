output "bucket_name" {
  description = "Name of the data bucket."
  value       = aws_s3_bucket.data.bucket
}

output "bucket_arn" {
  description = "ARN of the data bucket."
  value       = aws_s3_bucket.data.arn
}

output "lambda_function_name" {
  description = "Name of the demo function."
  value       = aws_lambda_function.hello.function_name
}

output "lambda_function_arn" {
  description = "ARN of the demo function."
  value       = aws_lambda_function.hello.arn
}

output "lambda_log_group" {
  description = "CloudWatch log group the function writes to."
  value       = aws_cloudwatch_log_group.lambda.name
}
