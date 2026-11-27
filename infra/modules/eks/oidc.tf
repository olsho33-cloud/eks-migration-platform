# [고정] EKS ServiceAccount용 IRSA OIDC Provider.
# GitHub OIDC(issuer token.actions.githubusercontent.com)와 발급자가 완전히 다르다.
data "tls_certificate" "eks_oidc" {
  # [리소스 참조] aws_eks_cluster.main.identity[0].oidc[0].issuer ← cluster.tf의 resource "aws_eks_cluster" "main"; OIDC issuer URL을 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer # [연결] cluster.tf EKS Cluster OIDC URL
}
resource "aws_iam_openid_connect_provider" "eks" {
  # [리소스 참조] aws_eks_cluster.main.identity[0].oidc[0].issuer ← cluster.tf의 resource "aws_eks_cluster" "main"; OIDC issuer URL을 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer # [연결] EKS Cluster OIDC Issuer URL
  # [유지 권장] AWS STS OIDC audience. workflow와 Trust Policy에서 일치해야 함.
  client_id_list = ["sts.amazonaws.com"]
  # [리소스 참조] data.tls_certificate.eks_oidc.certificates ← oidc.tf의 data "tls_certificate" "eks_oidc"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  # [리소스 참조] oidc.tf의 data "tls_certificate" "eks_oidc".certificates 목록의 마지막 요소([length(...) - 1])의 sha1_fingerprint를 IAM OIDC Provider thumbprint에 전달한다.
  thumbprint_list = [data.tls_certificate.eks_oidc.certificates[length(data.tls_certificate.eks_oidc.certificates) - 1].sha1_fingerprint]
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  tags = { Name = "${var.cluster_name}-irsa-oidc" }
}
