# 1. 네트워크 모듈: Public 2개, Private 2개, IGW, 단일 NAT, 라우팅.
module "vpc" {
  # [유지 권장] 모듈 상대 경로. 폴더 구조를 변경할 때만 수정.
  source = "../../modules/vpc"
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  project_name = var.project_name
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  cluster_name = var.cluster_name
  # [리소스 참조] var.aws_region: 같은 디렉터리 variables.tf의 variable "aws_region". [환경별 수정] AWS 리전. AZ, AWS CLI AWS_REGION, GitHub AWS_REGION도 같은 리전으로 맞춘다.
  aws_region = var.aws_region
  # [리소스 참조] var.vpc_cidr: 같은 디렉터리 variables.tf의 variable "vpc_cidr". [환경별 수정] VPC 주소 범위. Public/Private CIDR을 내부에 배치하고 기존 네트워크와 중복 금지.
  vpc_cidr = var.vpc_cidr
  # [리소스 참조] var.availability_zones: 같은 디렉터리 variables.tf의 variable "availability_zones". [환경별 수정] 리전 내 서로 다른 두 AZ. 두 CIDR 목록의 동일 인덱스와 대응. AZ 3개로 확장하려면 검증/라우팅 구조도 수정.
  availability_zones = var.availability_zones
  # [리소스 참조] var.public_subnet_cidrs: 같은 디렉터리 variables.tf의 variable "public_subnet_cidrs". [환경별 수정] Public A/B CIDR. AZ 목록 순서와 대응; ALB/NAT IP 여유 및 VPC 범위/비중복 확인.
  public_subnet_cidrs = var.public_subnet_cidrs
  # [리소스 참조] var.private_subnet_cidrs: 같은 디렉터리 variables.tf의 variable "private_subnet_cidrs". [환경별 수정] Private A/B CIDR. AZ 목록 순서와 대응; 노드/Pod ENI IP 여유 및 비중복 확인.
  private_subnet_cidrs = var.private_subnet_cidrs
  # [리소스 참조] var.enable_interface_endpoints: 같은 디렉터리 variables.tf의 variable "enable_interface_endpoints". [선택 기능] true면 S3 Gateway 및 ECR/Logs/STS Interface Endpoints 추가. NAT는 유지되며 추가 과금 발생.
  enable_interface_endpoints = var.enable_interface_endpoints
}

# 2. ECR: GitHub Actions가 Docker 이미지를 Push할 저장소.
module "ecr" {
  # [유지 권장] 모듈 상대 경로. 폴더 구조를 변경할 때만 수정.
  source = "../../modules/ecr"
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  project_name = var.project_name
  # [리소스 참조] var.ecr_force_delete: 같은 디렉터리 variables.tf의 variable "ecr_force_delete". [보안/운영 주의] false 유지 권장. true면 destroy 시 이미지까지 삭제; 공유/운영 Repository에서는 금지.
  ecr_force_delete = var.ecr_force_delete
}

# 3. EKS: 모듈 vpc 출력값을 EKS 입력값에 연결한다.
module "eks" {
  # [유지 권장] 모듈 상대 경로. 폴더 구조를 변경할 때만 수정.
  source = "../../modules/eks"
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  project_name = var.project_name
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  cluster_name = var.cluster_name
  # [리소스 참조] var.kubernetes_version: 같은 디렉터리 variables.tf의 variable "kubernetes_version". [환경별 수정] EKS Kubernetes 버전. 대상 리전 지원 버전과 kubectl/Helm/Controller/Add-on 호환성을 확인.
  cluster_version = var.kubernetes_version
  # [연결] module.vpc.private_subnet_ids: modules/vpc/outputs.tf의 private subnet ID 목록.
  # Worker Nodes는 퍼블릭 서브넷이 아닌 Private Subnet A/B에 배치된다.
  # [리소스 참조] module.vpc.private_subnet_ids ← modules/vpc/outputs.tf의 output "private_subnet_ids" ([for i in sort(keys(aws_subnet.private)) : aws_subnet.private[i].id]). 자동 연결값; 수동 수정 불필요.
  private_subnet_ids = module.vpc.private_subnet_ids
  # [리소스 참조] var.node_instance_type: 같은 디렉터리 variables.tf의 variable "node_instance_type". [환경별 수정] 노드 EC2 타입. CPU 아키텍처/AMI 및 Pod requests와 비용 확인.
  node_instance_type = var.node_instance_type
  # [리소스 참조] var.node_desired_size: 같은 디렉터리 variables.tf의 variable "node_desired_size". [환경별 수정] 초기 노드 수. min <= desired <= max, Pod 용량 및 비용을 확인.
  node_desired_size = var.node_desired_size
  # [리소스 참조] var.node_min_size: 같은 디렉터리 variables.tf의 variable "node_min_size". [환경별 수정] 최소 노드 수. desired 이하로 설정; 자동 확장기 별도 필요.
  node_min_size = var.node_min_size
  # [리소스 참조] var.node_max_size: 같은 디렉터리 variables.tf의 variable "node_max_size". [환경별 수정] 최대 노드 수. desired 이상으로 설정; 이 값만으로 자동 확장되지는 않음.
  node_max_size = var.node_max_size
  # [리소스 참조] var.admin_principal_arn: 같은 디렉터리 variables.tf의 variable "admin_principal_arn". [환경별 수정] 실제 IAM Role/User 영구 ARN. STS 세션 ARN 또는 예시 계정 번호 사용 금지.
  admin_principal_arn = var.admin_principal_arn
  # [리소스 참조] var.cluster_public_access_cidrs: 같은 디렉터리 variables.tf의 variable "cluster_public_access_cidrs". [보안/운영 주의] 공개 EKS API 허용 CIDR. 실습 기본 전체 허용은 hosted Runner 편의용; 운영은 사설 Runner/VPN과 접근 제한.
  cluster_public_access_cidrs = var.cluster_public_access_cidrs
  # [중요/연결] Private Subnet ID만 참조하면 NAT/라우팅 완성을 기다린다는 보장이 없다.
  # 이 모듈은 module.vpc 내 NAT Gateway, Route/Route Table Association 생성 이후 진행.
  # Node가 부팅하면서 ECR, EKS API 등으로 나갈 수 있어야 한다.
  # [리소스 참조] module.vpc ← 같은 root main.tf의 module "vpc" 전체. depends_on이면 모듈 완료 후 진행.
  depends_on = [module.vpc]
}

# 4. GitHub OIDC: 이미지 Push 및 EKS Cluster 조회만 IAM에서 허용.
module "github_oidc" {
  # [유지 권장] 모듈 상대 경로. 폴더 구조를 변경할 때만 수정.
  source = "../../modules/github-oidc"
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  project_name = var.project_name
  # [리소스 참조] var.github_oidc_subject: 같은 디렉터리 variables.tf의 variable "github_oidc_subject". [환경별 수정] GitHub oidc-inspect.yml 실제 sub. 저장소/브랜치/environment 변경 시 다시 확인. 와일드카드로 완화하지 않음.
  github_oidc_subject = var.github_oidc_subject
  # [리소스 참조] var.create_github_oidc_provider: 같은 디렉터리 variables.tf의 variable "create_github_oidc_provider". [환경별 수정] 계정에 기존 GitHub Provider가 있으면 false. 새로 만들면 destroy 소유권과 타 프로젝트 영향 확인.
  create_github_oidc_provider = var.create_github_oidc_provider
  # [연결] module.ecr.repository_arn: ECR aws_ecr_repository.main.arn
  # [리소스 참조] module.ecr.repository_arn ← modules/ecr/outputs.tf의 output "repository_arn" (aws_ecr_repository.main.arn). 자동 연결값; 수동 수정 불필요.
  ecr_repository_arn = module.ecr.repository_arn
  # [연결] module.eks.cluster_arn: EKS aws_eks_cluster.main.arn
  # [리소스 참조] module.eks.cluster_arn ← modules/eks/outputs.tf의 output "cluster_arn" (aws_eks_cluster.main.arn). 자동 연결값; 수동 수정 불필요.
  eks_cluster_arn = module.eks.cluster_arn
}

# [연결] IAM 인증 GitHub Role --> EKS Access Entry --> Kubernetes orders-deployers 그룹.
# 별도 root에 두는 이유: EKS 모듈이 GitHub 모듈을 참조하면 순환 의존성이 생길 수 있기 때문.
resource "aws_eks_access_entry" "github" {
  # [리소스 참조] module.eks.cluster_name ← modules/eks/outputs.tf의 output "cluster_name" (aws_eks_cluster.main.name). 자동 연결값; 수동 수정 불필요.
  cluster_name = module.eks.cluster_name # modules/eks/outputs.tf -> aws_eks_cluster.main.name
  # [리소스 참조] module.github_oidc.role_arn ← modules/github-oidc/outputs.tf의 output "role_arn" (aws_iam_role.github.arn). 자동 연결값; 수동 수정 불필요.
  principal_arn = module.github_oidc.role_arn # modules/github-oidc/outputs.tf -> aws_iam_role.github.arn
  # [프로젝트별 수정] 배포 그룹 이름. k8s/ci-rbac.yaml RoleBinding subjects.name과 동일하게 수정.
  kubernetes_groups = ["orders-deployers"] # k8s/ci-rbac.yaml RoleBinding.subjects.name과 동일
  type              = "STANDARD"
}

# 5. ALB Controller는 클러스터별 IRSA OIDC Provider/Role이 필요.
module "alb_controller_irsa" {
  # [유지 권장] 모듈 상대 경로. 폴더 구조를 변경할 때만 수정.
  source = "../../modules/alb-controller-irsa"
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  project_name = var.project_name
  # [리소스 참조] module.eks.cluster_name ← modules/eks/outputs.tf의 output "cluster_name" (aws_eks_cluster.main.name). 자동 연결값; 수동 수정 불필요.
  cluster_name = module.eks.cluster_name
  # [연결] EKS 모듈 oidc_provider_arn: aws_iam_openid_connect_provider.eks.arn
  # [리소스 참조] module.eks.oidc_provider_arn ← modules/eks/outputs.tf의 output "oidc_provider_arn" (aws_iam_openid_connect_provider.eks.arn). 자동 연결값; 수동 수정 불필요.
  oidc_provider_arn = module.eks.oidc_provider_arn
  # [연결] EKS 모듈 oidc_issuer_url: aws_eks_cluster.main.identity[0].oidc[0].issuer
  # [리소스 참조] module.eks.oidc_issuer_url ← modules/eks/outputs.tf의 output "oidc_issuer_url" (aws_eks_cluster.main.identity[0].oidc[0].issuer). 자동 연결값; 수동 수정 불필요.
  oidc_issuer_url = module.eks.oidc_issuer_url
}
