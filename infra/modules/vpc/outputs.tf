# [리소스 참조] aws_vpc.main.id ← vpc.tf의 resource "aws_vpc" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "vpc_id" { value = aws_vpc.main.id }
# [리소스 참조] aws_subnet.public ← subnets.tf의 resource "aws_subnet" "public"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
# [리소스 참조] aws_subnet.public[i].id ← subnets.tf의 resource "aws_subnet" "public"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "public_subnet_ids" { value = [for i in sort(keys(aws_subnet.public)) : aws_subnet.public[i].id] }
# [리소스 참조] aws_subnet.private ← subnets.tf의 resource "aws_subnet" "private"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
# [리소스 참조] aws_subnet.private[i].id ← subnets.tf의 resource "aws_subnet" "private"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "private_subnet_ids" { value = [for i in sort(keys(aws_subnet.private)) : aws_subnet.private[i].id] }
# [리소스 참조] aws_nat_gateway.main.id ← nat_gateway.tf의 resource "aws_nat_gateway" "main"; 생성된 리소스 ID를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "nat_gateway_id" { value = aws_nat_gateway.main.id }
