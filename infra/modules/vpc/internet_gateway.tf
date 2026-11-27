resource "aws_internet_gateway" "main" {
  # [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  vpc_id = aws_vpc.main.id # [연결] vpc.tf의 aws_vpc.main.id
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  tags = { Name = "${var.project_name}-igw" }
}
