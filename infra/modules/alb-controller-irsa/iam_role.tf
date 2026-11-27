locals {
  # [리소스 참조] variables.tf의 oidc_issuer_url 변수
  # EKS 모듈에서 전달받은 OIDC URL에서 https:// 제거
  # IAM 신뢰 정책의 조건 키에 사용
  oidc_issuer = trimprefix(var.oidc_issuer_url, "https://")
}

# ALB Controller 전용 IAM 신뢰 정책
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"

      # [리소스 참조] variables.tf의 oidc_provider_arn
      # EKS 모듈에서 생성한 IAM OIDC Provider의 ARN
      identifiers = [var.oidc_provider_arn]
    }

    # [보안] STS를 대상으로 발급된 토큰만 허용
    condition {
      test = "StringEquals"

      # [리소스 참조] 위 locals 블록의 oidc_issuer
      variable = "${local.oidc_issuer}:aud"
      values   = ["sts.amazonaws.com"]
    }

    # [보안] 지정된 Kubernetes ServiceAccount만 허용
    condition {
      test = "StringEquals"

      # [리소스 참조] 위 locals 블록의 oidc_issuer
      variable = "${local.oidc_issuer}:sub"

      # [수정] Controller의 Namespace 또는
      # ServiceAccount 이름을 변경할 때만 수정
      values = [
        "system:serviceaccount:kube-system:aws-load-balancer-controller"
      ]
    }
  }
}

# ALB Controller 전용 IAM Role
resource "aws_iam_role" "main" {
  # [리소스 참조] variables.tf의 project_name
  name = "${var.project_name}-alb-controller-role"

  # [리소스 참조] 위 data 블록에서 생성한
  # IAM 신뢰 정책의 JSON 속성
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = {
    # [리소스 참조] variables.tf의 project_name
    Name = "${var.project_name}-alb-controller-role"

    # [리소스 참조] EKS 모듈에서 전달받은 cluster_name
    Cluster = var.cluster_name

    ManagedBy = "Terraform"
  }
}
