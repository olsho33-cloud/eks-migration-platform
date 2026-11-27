# [리소스 참조] aws_eks_cluster.main.name ← cluster.tf의 resource "aws_eks_cluster" "main"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "cluster_name" { value = aws_eks_cluster.main.name }
# [리소스 참조] aws_eks_cluster.main.arn ← cluster.tf의 resource "aws_eks_cluster" "main"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "cluster_arn" { value = aws_eks_cluster.main.arn }
# [리소스 참조] aws_eks_cluster.main.endpoint ← cluster.tf의 resource "aws_eks_cluster" "main"; API endpoint를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "cluster_endpoint" { value = aws_eks_cluster.main.endpoint }
# [리소스 참조] aws_iam_openid_connect_provider.eks.arn ← oidc.tf의 resource "aws_iam_openid_connect_provider" "eks"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "oidc_provider_arn" { value = aws_iam_openid_connect_provider.eks.arn }
# [리소스 참조] aws_eks_cluster.main.identity[0].oidc[0].issuer ← cluster.tf의 resource "aws_eks_cluster" "main"; OIDC issuer URL을 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
output "oidc_issuer_url" { value = aws_eks_cluster.main.identity[0].oidc[0].issuer }
