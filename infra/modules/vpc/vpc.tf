resource "aws_vpc" "main" {
  # [리소스 참조] 같은 모듈의 variables.tf에 선언된 vpc_cidr 변수
  # [환경별 수정] VPC 전체 사설 주소 범위
  cidr_block = var.vpc_cidr

  # VPC 내부 DNS 해석 활성화
  enable_dns_support = true

  # VPC 내부 DNS 호스트 이름 활성화
  enable_dns_hostnames = true

  # [리소스 참조] 같은 모듈의 variables.tf에 선언된 project_name 변수
  # [프로젝트별 수정] 프로젝트 이름에 따라 VPC 이름 결정
  tags = {
    Name = "${var.project_name}-vpc"
  }
}
