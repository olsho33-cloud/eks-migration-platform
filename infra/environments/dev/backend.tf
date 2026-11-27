# [실습 기본] 로컬 State 사용
# 별도의 S3 버킷이 필요하지 않음.
# 현재 디렉터리의 terraform.tfstate에 상태를 저장함.
# State에는 민감한 정보가 포함될 수 있으므로
# GitHub에 업로드하지 않도록 주의할 것.

terraform {
  backend "local" {}
}
