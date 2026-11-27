provider "aws" {
  # [연결] variables.tf의 aws_region, aws_profile; 기본은 서울/project.
  # [리소스 참조] var.aws_region: 같은 디렉터리 variables.tf의 variable "aws_region". [환경별 수정] AWS 리전. AZ, AWS CLI AWS_REGION, GitHub AWS_REGION도 같은 리전으로 맞춘다.
  region = var.aws_region
  # [리소스 참조] var.aws_profile: 같은 디렉터리 variables.tf의 variable "aws_profile". [환경별 수정] 로컬 AWS CLI 인증 프로파일. scripts의 AWS_PROFILE과 일치. CI는 OIDC 사용.
  profile = var.aws_profile
  default_tags {
    tags = {
      # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
      Project = var.project_name
      # [환경별 수정] 환경 태그. prod 분리 시 state/변수/리소스 이름도 분리.
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}

provider "tls" {}
