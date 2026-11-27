resource "aws_route_table" "public" {
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id # [연결] vpc.tf의 VPC에 퍼블릭 라우팅 테이블 생성
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  tags = { Name = "${var.project_name}-public-rt" }
}
resource "aws_route" "public_default" {
  # [리소스 참조] aws_route_table.public.id ← route_tables.tf의 resource "aws_route_table" "public"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  route_table_id = aws_route_table.public.id # [연결] 바로 위 Public Route Table
  # [유지 권장] 기본 경로 0.0.0.0/0은 모든 IPv4 목적지 라우팅이며 SG의 공개 인바운드와 다름.
  destination_cidr_block = "0.0.0.0/0"
  # [리소스 참조] aws_internet_gateway.main.id ← internet_gateway.tf의 resource "aws_internet_gateway" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  gateway_id = aws_internet_gateway.main.id # [연결] internet_gateway.tf의 IGW -> 인터넷
}
resource "aws_route_table_association" "public" {
  # [리소스 참조] aws_subnet.public ← subnets.tf의 resource "aws_subnet" "public"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  for_each = aws_subnet.public # [연결] subnets.tf의 Public Subnet 두 개 순회
  # [리소스 참조] for_each = aws_subnet.public (subnets.tf)이므로 each.value.id는 현재 Public Subnet의 ID.
  subnet_id = each.value.id
  # [리소스 참조] aws_route_table.public.id ← route_tables.tf의 resource "aws_route_table" "public"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  route_table_id = aws_route_table.public.id # [연결] Public Subnet A/B 모두 Public Route Table 사용
}

resource "aws_route_table" "private" {
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id # [연결] vpc.tf의 VPC에 프라이빗 라우팅 테이블 생성
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  tags = { Name = "${var.project_name}-private-rt" }
}
resource "aws_route" "private_default" {
  # [리소스 참조] aws_route_table.private.id ← route_tables.tf의 resource "aws_route_table" "private"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  route_table_id = aws_route_table.private.id # [연결] 위 Private Route Table
  # [유지 권장] 기본 경로 0.0.0.0/0은 모든 IPv4 목적지 라우팅이며 SG의 공개 인바운드와 다름.
  destination_cidr_block = "0.0.0.0/0"
  # [리소스 참조] aws_nat_gateway.main.id ← nat_gateway.tf의 resource "aws_nat_gateway" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  nat_gateway_id = aws_nat_gateway.main.id # [연결] nat_gateway.tf의 NAT로 outbound만 중계
}
resource "aws_route_table_association" "private" {
  # [리소스 참조] aws_subnet.private ← subnets.tf의 resource "aws_subnet" "private"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  for_each = aws_subnet.private # [연결] subnets.tf Private Subnet 두 개 순회
  # [리소스 참조] for_each = aws_subnet.private (subnets.tf)이므로 each.value.id는 현재 Private Subnet의 ID.
  subnet_id = each.value.id
  # [리소스 참조] aws_route_table.private.id ← route_tables.tf의 resource "aws_route_table" "private"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  route_table_id = aws_route_table.private.id # [연결] Private A/B -> 공용 NAT(학습 비용 절감)
}
# [운영] AZ 독립성이 필요하면 각 AZ NAT+별도 Private Route Table을 고려(비용 증가).
