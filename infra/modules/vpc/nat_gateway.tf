# [PDF 기준] 단일 NAT Gateway를 Public Subnet A에 생성. NAT 및 EIP 과금 발생.
resource "aws_eip" "nat" {
  domain = "vpc"
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  tags = { Name = "${var.project_name}-nat-eip" }
}
resource "aws_nat_gateway" "main" {
  # [리소스 참조] aws_eip.nat.id ← nat_gateway.tf의 resource "aws_eip" "nat"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  allocation_id = aws_eip.nat.id # [연결] 위 aws_eip.nat.id: NAT에 공인 IPv4 할당
  # [리소스 참조] aws_subnet.public["0"].id ← subnets.tf의 resource "aws_subnet" "public"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  # [환경별 수정] NAT 위치는 첫 번째 Public AZ. AZ별 NAT로 전환하면 private route를 AZ별로 재구성.
  subnet_id = aws_subnet.public["0"].id # [연결] subnets.tf Public Subnet A에 NAT 생성
  # [리소스 참조] aws_internet_gateway.main ← internet_gateway.tf의 resource "aws_internet_gateway" "main"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  depends_on = [aws_internet_gateway.main] # [연결] internet_gateway.tf IGW 생성 이후 NAT 준비
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  tags = { Name = "${var.project_name}-nat" }
}
