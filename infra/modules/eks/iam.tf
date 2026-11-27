data "aws_iam_policy_document" "eks_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}
resource "aws_iam_role" "cluster" {
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  name = "${var.cluster_name}-cluster-role"
  # [리소스 참조] data.aws_iam_policy_document.eks_assume.json ← iam.tf의 data "aws_iam_policy_document" "eks_assume"; 정책 JSON 문서를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  assume_role_policy = data.aws_iam_policy_document.eks_assume.json # [연결] 위 EKS Service Trust Policy
}
resource "aws_iam_role_policy_attachment" "cluster" {
  # [리소스 참조] aws_iam_role.cluster.name ← iam.tf의 resource "aws_iam_role" "cluster"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  role = aws_iam_role.cluster.name # [연결] 위 Cluster IAM Role
  # [보안/운영 주의] AWS 관리형 정책 ARN. 기능을 바꿀 때 권한을 검토; 일반 이름 변경과 무관.
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

data "aws_iam_policy_document" "node_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}
resource "aws_iam_role" "node" {
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  name = "${var.cluster_name}-node-role"
  # [리소스 참조] data.aws_iam_policy_document.node_assume.json ← iam.tf의 data "aws_iam_policy_document" "node_assume"; 정책 JSON 문서를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  assume_role_policy = data.aws_iam_policy_document.node_assume.json # [연결] EC2가 Role Assume
}
resource "aws_iam_role_policy_attachment" "node_worker" {
  # [리소스 참조] aws_iam_role.node.name ← iam.tf의 resource "aws_iam_role" "node"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  role = aws_iam_role.node.name # [연결] Node IAM Role
  # [보안/운영 주의] AWS 관리형 정책 ARN. 기능을 바꿀 때 권한을 검토; 일반 이름 변경과 무관.
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}
resource "aws_iam_role_policy_attachment" "node_ecr" {
  # [리소스 참조] aws_iam_role.node.name ← iam.tf의 resource "aws_iam_role" "node"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  role = aws_iam_role.node.name # [연결] Node가 ECR 이미지 Pull
  # [보안/운영 주의] AWS 관리형 정책 ARN. 기능을 바꿀 때 권한을 검토; 일반 이름 변경과 무관.
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}
resource "aws_iam_role_policy_attachment" "node_cni" {
  # [실습] AWS VPC CNI의 ENI/IP 관리 권한을 노드에 제공.
  # [운영] VPC CNI 전용 IRSA/Pod Identity Role을 구성해 노드 권한에서 분리.
  # [리소스 참조] aws_iam_role.node.name ← iam.tf의 resource "aws_iam_role" "node"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  role = aws_iam_role.node.name
  # [보안/운영 주의] AWS 관리형 정책 ARN. 기능을 바꿀 때 권한을 검토; 일반 이름 변경과 무관.
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}
