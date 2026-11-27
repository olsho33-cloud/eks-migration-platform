resource "aws_ecr_lifecycle_policy" "main" {
  # [리소스 참조] aws_ecr_repository.main.name ← main.tf의 resource "aws_ecr_repository" "main"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  repository = aws_ecr_repository.main.name # [연결] main.tf ECR Repository name
  policy = jsonencode({
    rules = [
      {
        rulePriority = 1, description = "Untagged images expire in 7 days",
        # [환경별 수정] ECR 이미지 보존 수/기간. 롤백 대상 SHA 태그가 만료되지 않도록 확인.
        selection = { tagStatus = "untagged", countType = "sinceImagePushed", countUnit = "days", countNumber = 7 },
        action    = { type = "expire" }
      },
      {
        rulePriority = 2, description = "Keep last 30 tagged images",
        # [환경별 수정] ECR 이미지 보존 수/기간. 롤백 대상 SHA 태그가 만료되지 않도록 확인.
        selection = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 30 },
        action    = { type = "expire" }
      }
    ]
  })
}
