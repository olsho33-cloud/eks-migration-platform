
# [프로젝트별 수정] project_name: 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "project_name" { type = string }
# [보안/운영 주의] ecr_force_delete: false 유지 권장. true면 destroy 시 이미지까지 삭제; 공유/운영 Repository에서는 금지.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "ecr_force_delete" { type = bool }
