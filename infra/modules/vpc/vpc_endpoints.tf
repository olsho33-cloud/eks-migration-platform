# [선택] AWS API 접근을 NAT 대신 VPC 내부로 보내기 위한 Endpoint.
# Interface Endpoint는 AZ별 ENI/시간/트래픽 과금. enable_interface_endpoints 기본 false.
resource "aws_vpc_endpoint" "s3" {
  # [리소스 참조] var.enable_interface_endpoints: 같은 디렉터리 variables.tf의 variable "enable_interface_endpoints". [선택 기능] true면 S3 Gateway 및 ECR/Logs/STS Interface Endpoints 추가. NAT는 유지되며 추가 과금 발생.
  count = var.enable_interface_endpoints ? 1 : 0
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id # [연결] vpc.tf VPC
  # [리소스 참조] var.aws_region: 같은 디렉터리 variables.tf의 variable "aws_region". [환경별 수정] AWS 리전. AZ, AWS CLI AWS_REGION, GitHub AWS_REGION도 같은 리전으로 맞춘다.
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  # [연결] route_tables.tf: Private Route Table로 향하는 S3 prefix 경로를 자동 추가
  # [리소스 참조] aws_route_table.private.id ← route_tables.tf의 resource "aws_route_table" "private"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  route_table_ids = [aws_route_table.private.id]
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  tags = { Name = "${var.project_name}-s3-gateway-endpoint" }
}

resource "aws_security_group" "endpoints" {
  # [리소스 참조] var.enable_interface_endpoints: 같은 디렉터리 variables.tf의 variable "enable_interface_endpoints". [선택 기능] true면 S3 Gateway 및 ECR/Logs/STS Interface Endpoints 추가. NAT는 유지되며 추가 과금 발생.
  count = var.enable_interface_endpoints ? 1 : 0
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  name_prefix = "${var.project_name}-vpce-"
  description = "VPC interface endpoints HTTPS from VPC only"
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id # [연결] vpc.tf VPC
  ingress {
    description = "HTTPS from VPC"
    # [유지 권장] Interface Endpoint HTTPS 443. 앱 컨테이너 포트와 별개.
    from_port = 443
    # [유지 권장] Interface Endpoint HTTPS 443. 앱 컨테이너 포트와 별개.
    to_port  = 443
    protocol = "tcp"
    # [리소스 참조] var.vpc_cidr: 같은 디렉터리 variables.tf의 variable "vpc_cidr". [환경별 수정] VPC 주소 범위. Public/Private CIDR을 내부에 배치하고 기존 네트워크와 중복 금지.
    cidr_blocks = [var.vpc_cidr]
  }
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  tags = { Name = "${var.project_name}-vpce-sg" }
}

resource "aws_vpc_endpoint" "interfaces" {
  # [선택] NAT가 유지되므로 이것은 완전 NAT-less 구성은 아님.
  # [리소스 참조] var.enable_interface_endpoints: 같은 디렉터리 variables.tf의 variable "enable_interface_endpoints". [선택 기능] true면 S3 Gateway 및 ECR/Logs/STS Interface Endpoints 추가. NAT는 유지되며 추가 과금 발생.
  for_each = var.enable_interface_endpoints ? toset(["ecr.api", "ecr.dkr", "logs", "sts"]) : toset([])
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id # [연결] vpc.tf VPC
  # [리소스 참조] var.aws_region: 같은 디렉터리 variables.tf의 variable "aws_region". [환경별 수정] AWS 리전. AZ, AWS CLI AWS_REGION, GitHub AWS_REGION도 같은 리전으로 맞춘다.
  # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
  service_name        = "com.amazonaws.${var.aws_region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  # [리소스 참조] aws_subnet.private ← subnets.tf의 resource "aws_subnet" "private"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  subnet_ids = [for s in aws_subnet.private : s.id] # [연결] subnets.tf Private A/B
  # [리소스 참조] aws_security_group.endpoints[0].id ← endpoints.tf의 resource "aws_security_group" "endpoints"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  security_group_ids = [aws_security_group.endpoints[0].id] # [연결] 위 VPCE SG 443
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  # [리소스 참조] each.key/value는 이 resource의 for_each 항목. subnets.tf는 AZ 인덱스/값, route_tables.tf는 Subnet 객체/ID, endpoints.tf는 서비스 이름을 사용.
  tags = { Name = "${var.project_name}-${replace(each.value, ".", "-")}-endpoint" }
}
