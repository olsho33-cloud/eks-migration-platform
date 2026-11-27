# [리소스 참조] aws_ecr_repository.main.name ← main.tf의 resource "aws_ecr_repository" "main"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "repository_name" { value = aws_ecr_repository.main.name }
# [리소스 참조] aws_ecr_repository.main.repository_url ← main.tf의 resource "aws_ecr_repository" "main"; 이미지 Push/Pull URI를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "repository_url" { value = aws_ecr_repository.main.repository_url }
# [리소스 참조] aws_ecr_repository.main.arn ← main.tf의 resource "aws_ecr_repository" "main"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "repository_arn" { value = aws_ecr_repository.main.arn }
