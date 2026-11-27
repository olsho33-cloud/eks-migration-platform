# ALB Controller가 AWS API를 호출하기 위한 IAM Policy
resource "aws_iam_policy" "main" {
  # [리소스 참조] variables.tf의 project_name
  name = "${var.project_name}-alb-controller-policy"

  description = "IAM policy for AWS Load Balancer Controller"

  # [파일 참조] 현재 하위 모듈의 iam_policy.json
  # path.module은 현재 모듈 디렉터리의 경로
  # 공식 IAM Policy 파일을 읽어서 적용
  policy = file("${path.module}/iam_policy.json")

  tags = {
    ManagedBy = "Terraform"
  }
}

# IAM Role과 IAM Policy 연결
resource "aws_iam_role_policy_attachment" "main" {
  # [리소스 참조] iam_role.tf의 aws_iam_role.main
  # 생성된 IAM Role의 name 속성을 참조
  role = aws_iam_role.main.name

  # [리소스 참조] 위 aws_iam_policy.main
  # 생성된 IAM Policy의 ARN 속성을 참조
  policy_arn = aws_iam_policy.main.arn
}
