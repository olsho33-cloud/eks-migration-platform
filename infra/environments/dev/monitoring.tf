# ============================================================
# CloudWatch Container Insights
# ============================================================

variable "cloudwatch_addon_version" {
  description = "현재 EKS Kubernetes 버전과 호환되는 CloudWatch Add-on 버전"
  type        = string
}

locals {
  # [리소스 참조]
  # EKS 모듈의 outputs.tf에서 반환하는 OIDC Issuer URL.
  # IAM Trust Policy의 조건에 사용하기 위해 https://를 제거한다.
  cloudwatch_oidc_issuer = trimprefix(
    module.eks.oidc_issuer_url,
    "https://"
  )

  # [환경별 수정]
  # Container Insights에서 사용하는 주요 로그 그룹.
  cloudwatch_log_types = toset([
    "application",
    "dataplane",
    "host",
    "performance"
  ])
}

# ============================================================
# CloudWatch 전용 IAM Trust Policy
# ============================================================

data "aws_iam_policy_document" "cloudwatch_assume_role" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type = "Federated"

      # [리소스 참조]
      # EKS 모듈에서 생성한 IAM OIDC Provider의 ARN.
      # 해당 클러스터의 OIDC 토큰만 신뢰한다.
      identifiers = [
        module.eks.oidc_provider_arn
      ]
    }

    # [보안]
    # AWS STS를 대상으로 발급된 토큰만 허용한다.
    condition {
      test     = "StringEquals"
      variable = "${local.cloudwatch_oidc_issuer}:aud"
      values   = ["sts.amazonaws.com"]
    }

    # [보안]
    # amazon-cloudwatch 네임스페이스의 지정된
    # ServiceAccount만 이 IAM Role을 사용할 수 있다.
    condition {
      test     = "StringEquals"
      variable = "${local.cloudwatch_oidc_issuer}:sub"

      values = [
        "system:serviceaccount:amazon-cloudwatch:cloudwatch-agent"
      ]
    }
  }
}

# ============================================================
# CloudWatch 전용 IAM Role
# ============================================================

resource "aws_iam_role" "cloudwatch" {

  # [변수 참조]
  # 기존 variables.tf의 project_name 변수.
  name = "${var.project_name}-cloudwatch-role"

  # [데이터 참조]
  # 위에서 작성한 OIDC Trust Policy의 JSON 결과.
  assume_role_policy = data.aws_iam_policy_document.cloudwatch_assume_role.json

  tags = {
    Name      = "${var.project_name}-cloudwatch-role"
    ManagedBy = "Terraform"
    Purpose   = "ContainerInsights"
  }
}

# ============================================================
# CloudWatch Agent 권한 연결
# ============================================================

resource "aws_iam_role_policy_attachment" "cloudwatch" {

  # [리소스 참조]
  # 위에서 생성한 CloudWatch 전용 IAM Role의 이름.
  role = aws_iam_role.cloudwatch.name

  # AWS에서 제공하는 CloudWatch Agent 관리형 정책.
  # Worker Node IAM Role에는 연결하지 않는다.
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# ============================================================
# CloudWatch Log Groups
# ============================================================

resource "aws_cloudwatch_log_group" "container_insights" {

  # 로그 유형별로 로그 그룹을 생성한다.
  for_each = local.cloudwatch_log_types

  # [리소스 참조]
  # module.eks.cluster_name은 EKS 모듈에서 반환한
  # 실제 클러스터 이름이다.
  name = "/aws/containerinsights/${module.eks.cluster_name}/${each.key}"

  # [환경별 수정]
  # 실습 비용 및 불필요한 로그 장기 저장 방지.
  retention_in_days = 7

  tags = {
    ManagedBy = "Terraform"
    Purpose   = "ContainerInsights"
  }
}

# ============================================================
# Amazon CloudWatch Observability EKS Add-on
# ============================================================

resource "aws_eks_addon" "cloudwatch" {

  # [리소스 참조]
  # 기존 EKS 모듈의 클러스터 이름 출력값.
  cluster_name = module.eks.cluster_name

  addon_name = "amazon-cloudwatch-observability"

  # [변수 참조]
  # 현재 Kubernetes 버전에 맞춰 선택한 Add-on 버전.
  addon_version = var.cloudwatch_addon_version

  # [리소스 참조]
  # 위에서 생성한 CloudWatch 전용 IAM Role ARN.
  # Add-on의 ServiceAccount와 IRSA 방식으로 연결된다.
  service_account_role_arn = aws_iam_role.cloudwatch.arn

  # 기존 설정과 충돌할 경우 무조건 덮어쓰지 않는다.
  resolve_conflicts_on_create = "NONE"
  resolve_conflicts_on_update = "PRESERVE"

  # [리소스 참조]
  # IAM 정책 연결과 로그 그룹 생성이 끝난 뒤
  # CloudWatch Add-on을 설치하도록 순서를 지정한다.
  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch,
    aws_cloudwatch_log_group.container_insights
  ]

  tags = {
    ManagedBy = "Terraform"
  }
}

# ============================================================
# Outputs
# ============================================================

output "cloudwatch_role_arn" {
  description = "CloudWatch 전용 IAM Role ARN"
  value       = aws_iam_role.cloudwatch.arn
}

output "cloudwatch_addon_version" {
  description = "설치된 CloudWatch Add-on 버전"
  value       = aws_eks_addon.cloudwatch.addon_version
}
