# [중요] GitHub OIDC는 AWS 계정에 URL당 하나만 존재할 수 있다.
# 기존 Provider가 있으면 create_github_oidc_provider=false, 없으면 true.
data "aws_caller_identity" "current" {}

data "aws_iam_openid_connect_provider" "existing" {
  # [리소스 참조] var.create_github_oidc_provider: 같은 디렉터리 variables.tf의 variable "create_github_oidc_provider". [환경별 수정] 계정에 기존 GitHub Provider가 있으면 false. 새로 만들면 destroy 소유권과 타 프로젝트 영향 확인.
  count = var.create_github_oidc_provider ? 0 : 1
  # [리소스 참조] data.aws_caller_identity.current.account_id ← role.tf의 data "aws_caller_identity" "current"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  # [유지 권장] GitHub OIDC issuer/condition prefix. 저장소마다 변경하지 않음; sub만 실제 값으로 변경.
  arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
}
resource "aws_iam_openid_connect_provider" "github" {
  # [리소스 참조] var.create_github_oidc_provider: 같은 디렉터리 variables.tf의 variable "create_github_oidc_provider". [환경별 수정] 계정에 기존 GitHub Provider가 있으면 false. 새로 만들면 destroy 소유권과 타 프로젝트 영향 확인.
  count = var.create_github_oidc_provider ? 1 : 0
  # [유지 권장] GitHub OIDC issuer/condition prefix. 저장소마다 변경하지 않음; sub만 실제 값으로 변경.
  url = "https://token.actions.githubusercontent.com"
  # [유지 권장] AWS STS OIDC audience. workflow와 Trust Policy에서 일치해야 함.
  client_id_list = ["sts.amazonaws.com"]
  tags           = { Name = "github-actions-oidc" }
}

locals {
  # [연결] 위에서 읽은 기존 Provider ARN 또는 새 리소스 ARN을 선택.
  # [리소스 참조] var.create_github_oidc_provider: 같은 디렉터리 variables.tf의 variable "create_github_oidc_provider". [환경별 수정] 계정에 기존 GitHub Provider가 있으면 false. 새로 만들면 destroy 소유권과 타 프로젝트 영향 확인.
  # [리소스 참조] data.aws_iam_openid_connect_provider.existing[0].arn ← role.tf의 data "aws_iam_openid_connect_provider" "existing"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  # [리소스 참조] aws_iam_openid_connect_provider.github[0].arn ← role.tf의 resource "aws_iam_openid_connect_provider" "github"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  github_oidc_provider_arn = var.create_github_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.existing[0].arn
}

data "aws_iam_policy_document" "github_assume" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type = "Federated"
      # [리소스 참조] local.github_oidc_provider_arn ← role.tf의 locals.github_oidc_provider_arn; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
      identifiers = [local.github_oidc_provider_arn] # [연결] Github OIDC Provider의 ARN
    }
    condition {
      test = "StringEquals"
      # [유지 권장] GitHub OIDC issuer/condition prefix. 저장소마다 변경하지 않음; sub만 실제 값으로 변경.
      variable = "token.actions.githubusercontent.com:aud"
      # [유지 권장] AWS STS OIDC audience. workflow와 Trust Policy에서 일치해야 함.
      values = ["sts.amazonaws.com"]
    }
    condition {
      test = "StringEquals"
      # [유지 권장] GitHub OIDC issuer/condition prefix. 저장소마다 변경하지 않음; sub만 실제 값으로 변경.
      variable = "token.actions.githubusercontent.com:sub"
      # [리소스 참조] var.github_oidc_subject: 같은 디렉터리 variables.tf의 variable "github_oidc_subject". [환경별 수정] GitHub oidc-inspect.yml 실제 sub. 저장소/브랜치/environment 변경 시 다시 확인. 와일드카드로 완화하지 않음.
      values = [var.github_oidc_subject] # [필수 수정] 실제 GitHub 토큰 sub와 100% 일치!
    }
  }
}
resource "aws_iam_role" "github" {
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  name = "${var.project_name}-github-deploy"
  # [리소스 참조] data.aws_iam_policy_document.github_assume.json ← role.tf의 data "aws_iam_policy_document" "github_assume"; 정책 JSON 문서를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  assume_role_policy = data.aws_iam_policy_document.github_assume.json # [연결] 위 Trust Policy
}
