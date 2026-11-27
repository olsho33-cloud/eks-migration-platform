# [리소스 참조] aws_iam_role.github.arn ← role.tf의 resource "aws_iam_role" "github"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "role_arn" { value = aws_iam_role.github.arn }
# [리소스 참조] local.github_oidc_provider_arn ← role.tf의 locals.github_oidc_provider_arn; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "oidc_provider_arn" { value = local.github_oidc_provider_arn }
