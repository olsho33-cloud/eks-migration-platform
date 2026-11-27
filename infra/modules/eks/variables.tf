# [프로젝트별 수정] project_name: 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "project_name" { type = string }
# [프로젝트별 수정] cluster_name: EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "cluster_name" { type = string }
# [환경별 수정] cluster_version: root main.tf의 var.kubernetes_version을 받음. 대상 리전 지원 및 도구 호환성을 확인.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "cluster_version" { type = string }
# [리소스 참조] private_subnet_ids: root main.tf에서 module.vpc.private_subnet_ids를 전달; modules/vpc/subnets.tf의 aws_subnet.private[*].id에 해당. 수동 ID 입력하지 않음.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "private_subnet_ids" { type = list(string) }
# [환경별 수정] node_instance_type: 노드 EC2 타입. CPU 아키텍처/AMI 및 Pod requests와 비용 확인.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "node_instance_type" { type = string }
# [환경별 수정] node_desired_size: 초기 노드 수. min <= desired <= max, Pod 용량 및 비용을 확인.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "node_desired_size" { type = number }
# [환경별 수정] node_min_size: 최소 노드 수. desired 이하로 설정; 자동 확장기 별도 필요.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "node_min_size" { type = number }
# [환경별 수정] node_max_size: 최대 노드 수. desired 이상으로 설정; 이 값만으로 자동 확장되지는 않음.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "node_max_size" { type = number }
# [환경별 수정] admin_principal_arn: 실제 IAM Role/User 영구 ARN. STS 세션 ARN 또는 예시 계정 번호 사용 금지.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "admin_principal_arn" { type = string }
# [보안/운영 주의] cluster_public_access_cidrs: 공개 EKS API 허용 CIDR. 실습 기본 전체 허용은 hosted Runner 편의용; 운영은 사설 Runner/VPN과 접근 제한.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "cluster_public_access_cidrs" { type = list(string) }
