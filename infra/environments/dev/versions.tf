terraform {
  # [수정] 프로젝트 팀이 사용하는 Terraform 버전과 맞춘다.
  # [환경별 수정] Terraform/provider 버전 제약. 업그레이드 전 provider 문서 및 terraform init/validate/plan 검증.
  required_version = ">= 1.10.0"
  required_providers {
    # [환경별 수정] Terraform/provider 버전 제약. 업그레이드 전 provider 문서 및 terraform init/validate/plan 검증.
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
    # [환경별 수정] Terraform/provider 버전 제약. 업그레이드 전 provider 문서 및 terraform init/validate/plan 검증.
    tls = { source = "hashicorp/tls", version = "~> 4.0" }
  }
}
