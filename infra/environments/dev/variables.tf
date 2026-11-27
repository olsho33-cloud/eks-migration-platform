# [수정] 실제 운영 환경/계정에 맞추는 설정은 terraform.tfvars에서 변경한다.
# [프로젝트별 수정] project_name: 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
variable "project_name" {
  type = string
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = "eks-migration-platform"
}
# [환경별 수정] aws_region: AWS 리전. AZ, AWS CLI AWS_REGION, GitHub AWS_REGION도 같은 리전으로 맞춘다.
variable "aws_region" {
  type = string
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = "ap-northeast-2"
}
# [환경별 수정] aws_profile: 로컬 AWS CLI 인증 프로파일. scripts의 AWS_PROFILE과 일치. CI는 OIDC 사용.
variable "aws_profile" {
  type = string
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = "project"
}
# [프로젝트별 수정] cluster_name: EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
variable "cluster_name" {
  type = string
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = "eks-migration-dev"
}
# [환경별 수정] kubernetes_version: EKS Kubernetes 버전. 대상 리전 지원 버전과 kubectl/Helm/Controller/Add-on 호환성을 확인.
variable "kubernetes_version" {
  type = string
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = "1.37"
}
# [환경별 수정] vpc_cidr: VPC 주소 범위. Public/Private CIDR을 내부에 배치하고 기존 네트워크와 중복 금지.
variable "vpc_cidr" {
  type = string
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = "10.0.0.0/16"
}
# [환경별 수정] availability_zones: 리전 내 서로 다른 두 AZ. 두 CIDR 목록의 동일 인덱스와 대응. AZ 3개로 확장하려면 검증/라우팅 구조도 수정.
variable "availability_zones" {
  description = "[수정] 서로 다른 2개 AZ(서울 리전 예시). 계정에서 실제 사용 가능한 AZ 확인"
  type        = list(string)
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = ["ap-northeast-2a", "ap-northeast-2c"]
  validation {
    # [리소스 참조] var.availability_zones: 같은 디렉터리 variables.tf의 variable "availability_zones". [환경별 수정] 리전 내 서로 다른 두 AZ. 두 CIDR 목록의 동일 인덱스와 대응. AZ 3개로 확장하려면 검증/라우팅 구조도 수정.
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "availability_zones에는 서로 다른 두 AZ를 입력하세요."
  }
}
# [환경별 수정] public_subnet_cidrs: Public A/B CIDR. AZ 목록 순서와 대응; ALB/NAT IP 여유 및 VPC 범위/비중복 확인.
variable "public_subnet_cidrs" {
  type = list(string)
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = ["10.0.1.0/24", "10.0.2.0/24"]
  validation {
    # [리소스 참조] var.public_subnet_cidrs: 같은 디렉터리 variables.tf의 variable "public_subnet_cidrs". [환경별 수정] Public A/B CIDR. AZ 목록 순서와 대응; ALB/NAT IP 여유 및 VPC 범위/비중복 확인.
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Public subnet CIDR은 2개 필요합니다."
  }
}
# [환경별 수정] private_subnet_cidrs: Private A/B CIDR. AZ 목록 순서와 대응; 노드/Pod ENI IP 여유 및 비중복 확인.
variable "private_subnet_cidrs" {
  type = list(string)
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = ["10.0.11.0/24", "10.0.12.0/24"]
  validation {
    # [리소스 참조] var.private_subnet_cidrs: 같은 디렉터리 variables.tf의 variable "private_subnet_cidrs". [환경별 수정] Private A/B CIDR. AZ 목록 순서와 대응; 노드/Pod ENI IP 여유 및 비중복 확인.
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Private subnet CIDR은 2개 필요합니다."
  }
}
# [환경별 수정] node_instance_type: 노드 EC2 타입. CPU 아키텍처/AMI 및 Pod requests와 비용 확인.
variable "node_instance_type" {
  description = "[수정] PDF 기본 t3.small. 메모리 부족 시 t3.medium 검토(비용 상승)."
  type        = string
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = "t3.small"
}
# [환경별 수정] node_desired_size: 초기 노드 수. min <= desired <= max, Pod 용량 및 비용을 확인.
variable "node_desired_size" {
  type = number
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = 2
}
# [환경별 수정] node_min_size: 최소 노드 수. desired 이하로 설정; 자동 확장기 별도 필요.
variable "node_min_size" {
  type = number
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = 2
}
# [환경별 수정] node_max_size: 최대 노드 수. desired 이상으로 설정; 이 값만으로 자동 확장되지는 않음.
variable "node_max_size" {
  type = number
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = 3
}
# [환경별 수정] admin_principal_arn: 실제 IAM Role/User 영구 ARN. STS 세션 ARN 또는 예시 계정 번호 사용 금지.
variable "admin_principal_arn" {
  description = "[필수 수정] EKS 관리자용 영구 IAM Role/User ARN. STS assumed-role 세션 ARN 사용 금지."
  type        = string
  validation {
    # [리소스 참조] var.admin_principal_arn: 같은 디렉터리 variables.tf의 variable "admin_principal_arn". [환경별 수정] 실제 IAM Role/User 영구 ARN. STS 세션 ARN 또는 예시 계정 번호 사용 금지.
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:(role|user)/.+", var.admin_principal_arn))
    error_message = "admin_principal_arn에 IAM Role/User ARN을 넣으세요. arn:aws:sts::...는 사용할 수 없습니다."
  }
}
# [환경별 수정] github_oidc_subject: GitHub oidc-inspect.yml 실제 sub. 저장소/브랜치/environment 변경 시 다시 확인. 와일드카드로 완화하지 않음.
variable "github_oidc_subject" {
  description = "[필수 수정] 실제 GitHub OIDC token sub 값을 정확히 입력(커스텀 subject 가능)."
  type        = string
  validation {
    # [리소스 참조] var.github_oidc_subject: 같은 디렉터리 variables.tf의 variable "github_oidc_subject". [환경별 수정] GitHub oidc-inspect.yml 실제 sub. 저장소/브랜치/environment 변경 시 다시 확인. 와일드카드로 완화하지 않음.
    condition     = startswith(var.github_oidc_subject, "repo:") && !strcontains(var.github_oidc_subject, "YOUR_")
    error_message = "실제 GitHub OIDC sub 값을 입력하세요. 예시 문자열은 사용할 수 없습니다."
  }
}
# [환경별 수정] create_github_oidc_provider: 계정에 기존 GitHub Provider가 있으면 false. 새로 만들면 destroy 소유권과 타 프로젝트 영향 확인.
variable "create_github_oidc_provider" {
  description = "[수정] 같은 AWS 계정에 GitHub OIDC Provider가 이미 있으면 false, 없으면 true."
  type        = bool
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = false
}
# [선택 기능] enable_interface_endpoints: true면 S3 Gateway 및 ECR/Logs/STS Interface Endpoints 추가. NAT는 유지되며 추가 과금 발생.
variable "enable_interface_endpoints" {
  description = "[선택/추가비용] ECR/Logs/STS VPC Interface Endpoints; 기본 false(NAT 사용)."
  type        = bool
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = false
}
# [보안/운영 주의] ecr_force_delete: false 유지 권장. true면 destroy 시 이미지까지 삭제; 공유/운영 Repository에서는 금지.
variable "ecr_force_delete" {
  description = "[주의] 실습용 ECR 이미지를 포함해 Terraform destroy 시 강제 삭제. 기본 false."
  type        = bool
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = false
}
# [보안/운영 주의] cluster_public_access_cidrs: 공개 EKS API 허용 CIDR. 실습 기본 전체 허용은 hosted Runner 편의용; 운영은 사설 Runner/VPN과 접근 제한.
variable "cluster_public_access_cidrs" {
  description = "[보안] EKS API 공개 접근 CIDR. GitHub 호스팅 Runner는 고정 IP가 아님."
  type        = list(string)
  # [환경별 수정] 기본값은 예시. 일반 프로젝트 변경은 terraform.tfvars에서 덮어쓰고 변수 선언 자체는 유지.
  default = ["0.0.0.0/0"]
}

