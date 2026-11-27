# [리소스 참조] iam_role.tf의 aws_iam_role.main.arn
# environments/dev/outputs.tf에서
# module.alb_controller_irsa.role_arn으로 참조
output "role_arn" {
  description = "ALB Controller IAM Role ARN"
  value       = aws_iam_role.main.arn
}

# [리소스 참조] iam_role.tf의 aws_iam_role.main.name
output "role_name" {
  description = "ALB Controller IAM Role name"
  value       = aws_iam_role.main.name
}

# [리소스 참조] iam_policy.tf의 aws_iam_policy.main.arn
output "policy_arn" {
  description = "ALB Controller IAM Policy ARN"
  value       = aws_iam_policy.main.arn
}
