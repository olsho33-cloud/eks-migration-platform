# [프로젝트별 수정] project_name: 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "project_name" { type = string }
# [프로젝트별 수정] cluster_name: EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "cluster_name" { type = string }
# [환경별 수정] aws_region: AWS 리전. AZ, AWS CLI AWS_REGION, GitHub AWS_REGION도 같은 리전으로 맞춘다.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "aws_region" { type = string }
# [환경별 수정] vpc_cidr: VPC 주소 범위. Public/Private CIDR을 내부에 배치하고 기존 네트워크와 중복 금지.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "vpc_cidr" { type = string }
# [환경별 수정] availability_zones: 리전 내 서로 다른 두 AZ. 두 CIDR 목록의 동일 인덱스와 대응. AZ 3개로 확장하려면 검증/라우팅 구조도 수정.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "availability_zones" { type = list(string) }
# [환경별 수정] public_subnet_cidrs: Public A/B CIDR. AZ 목록 순서와 대응; ALB/NAT IP 여유 및 VPC 범위/비중복 확인.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "public_subnet_cidrs" { type = list(string) }
# [환경별 수정] private_subnet_cidrs: Private A/B CIDR. AZ 목록 순서와 대응; 노드/Pod ENI IP 여유 및 비중복 확인.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "private_subnet_cidrs" { type = list(string) }
# [선택 기능] enable_interface_endpoints: true면 S3 Gateway 및 ECR/Logs/STS Interface Endpoints 추가. NAT는 유지되며 추가 과금 발생.
# [리소스 참조] 이 모듈 입력은 environments/dev/main.tf의 module 블록에서 공급; 모듈 자체에 환경별 값을 하드코딩하지 않는다.
variable "enable_interface_endpoints" { type = bool }
