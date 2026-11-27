# [고정] 2개 AZ에 각각 Public/Private Subnet 생성.
# for_each의 key "0"/"1"은 availability_zones 및 CIDR 리스트의 같은 인덱스를 연결.
resource "aws_subnet" "public" {
  # [리소스 참조] var.availability_zones: 같은 디렉터리 variables.tf의 variable "availability_zones". [환경별 수정] 리전 내 서로 다른 두 AZ. 두 CIDR 목록의 동일 인덱스와 대응. AZ 3개로 확장하려면 검증/라우팅 구조도 수정.
  for_each = { for i, az in var.availability_zones : tostring(i) => az }
  # [연결] aws_vpc.main.id: vpc.tf의 resource "aws_vpc" "main"가 만든 VPC ID
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id
  # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
  availability_zone = each.value
  # [리소스 참조] var.public_subnet_cidrs: 같은 디렉터리 variables.tf의 variable "public_subnet_cidrs". [환경별 수정] Public A/B CIDR. AZ 목록 순서와 대응; ALB/NAT IP 여유 및 VPC 범위/비중복 확인.
  # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
  cidr_block = var.public_subnet_cidrs[tonumber(each.key)]
  # [보안/운영 주의] false 유지. Worker에 공인 IP 부여하지 않음.
  map_public_ip_on_launch = false # [보안] 퍼블릭 IP 자동 할당 비활성화(관리형 ALB는 자체 IP)
  tags = {
    # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
    # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
    Name = "${var.project_name}-public-${each.key}"
    # [유지 권장] AWS Load Balancer Controller의 서브넷 발견용 태그 키/값. 임의 변경 금지.
    "kubernetes.io/role/elb" = "1" # [연결] AWS LBC가 인터넷 ALB용으로 발견
    # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }
}

resource "aws_subnet" "private" {
  # [리소스 참조] var.availability_zones: 같은 디렉터리 variables.tf의 variable "availability_zones". [환경별 수정] 리전 내 서로 다른 두 AZ. 두 CIDR 목록의 동일 인덱스와 대응. AZ 3개로 확장하려면 검증/라우팅 구조도 수정.
  for_each = { for i, az in var.availability_zones : tostring(i) => az }
  # [연결] vpc.tf -> aws_vpc.main.id: Public과 Private 모두 동일 VPC 소속.
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id
  # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
  availability_zone = each.value
  # [리소스 참조] var.private_subnet_cidrs: 같은 디렉터리 variables.tf의 variable "private_subnet_cidrs". [환경별 수정] Private A/B CIDR. AZ 목록 순서와 대응; 노드/Pod ENI IP 여유 및 비중복 확인.
  # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
  cidr_block = var.private_subnet_cidrs[tonumber(each.key)]
  # [보안/운영 주의] false 유지. Worker에 공인 IP 부여하지 않음.
  map_public_ip_on_launch = false # [고정] Worker Node에 Public IP 없음
  tags = {
    # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
    # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
    Name = "${var.project_name}-private-${each.key}"
    # [유지 권장] AWS Load Balancer Controller의 서브넷 발견용 태그 키/값. 임의 변경 금지.
    "kubernetes.io/role/internal-elb" = "1" # [선택] 내부 ALB용 자동 발견
    # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }
}
