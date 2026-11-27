# [프로젝트별 수정] project_name: 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "project_name" { type = string }
# [환경별 수정] github_oidc_subject: GitHub oidc-inspect.yml 실제 sub. 저장소/브랜치/environment 변경 시 다시 확인. 와일드카드로 완화하지 않음.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "github_oidc_subject" { type = string }
# [환경별 수정] create_github_oidc_provider: 계정에 기존 GitHub Provider가 있으면 false. 새로 만들면 destroy 소유권과 타 프로젝트 영향 확인.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "create_github_oidc_provider" { type = bool }
# [리소스 참조] ecr_repository_arn: root main.tf의 module.ecr.repository_arn -> modules/ecr/outputs.tf -> aws_ecr_repository.main.arn. IAM Push 범위를 이 저장소로 제한.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "ecr_repository_arn" { type = string }
# [리소스 참조] eks_cluster_arn: root main.tf의 module.eks.cluster_arn -> modules/eks/outputs.tf -> aws_eks_cluster.main.arn. DescribeCluster 대상 제한.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "eks_cluster_arn" { type = string }
