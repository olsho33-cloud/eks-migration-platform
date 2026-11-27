# [리소스 참조] environments/dev/min.tf의 var.project_name에서 전달
# 프로젝트 공통 이름으로 IAM Role 등의 이름에 사용
variable "project_name" {
  description = "Project name"
  type        = string
}

# [리소스 참조] EKS 모듈 outputs.tf의 cluster_name에서 전달
# ALB Controller가 사용할 EKS 클러스터 이름
variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

# [리소스 참조] EKS 모듈 outputs.tf의 oidc_provider_arn에서 전달
# IRSA IAM Role의 신뢰 정책 구성에 사용
variable "oidc_provider_arn" {
  description = "EKS OIDC provider ARN"
  type        = string
}

# [리소스 참조] EKS 모듈 outputs.tf의 oidc_issuer_url에서 전달
# IAM 신뢰 정책의 OIDC 조건 구성에 사용
variable "oidc_issuer_url" {
  description = "EKS OIDC issuer URL"
  type        = string
}
