resource "aws_eks_node_group" "main" {
  # [리소스 참조] aws_eks_cluster.main.name ← cluster.tf의 resource "aws_eks_cluster" "main"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  cluster_name = aws_eks_cluster.main.name # [연결] cluster.tf EKS Cluster
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  node_group_name = "${var.cluster_name}-nodes"
  # [리소스 참조] aws_iam_role.node.arn ← iam.tf의 resource "aws_iam_role" "node"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  node_role_arn = aws_iam_role.node.arn # [연결] iam.tf Node IAM Role
  # [리소스 참조] var.private_subnet_ids: 같은 디렉터리 variables.tf의 variable "private_subnet_ids". [리소스 참조] root main.tf에서 module.vpc.private_subnet_ids를 전달; modules/vpc/subnets.tf의 aws_subnet.private[*].id에 해당. 수동 ID 입력하지 않음.
  subnet_ids = var.private_subnet_ids # [연결] VPC Private Subnet A/B (Public Subnet 사용 금지)
  # [환경별 수정] 노드 CPU 아키텍처와 Docker 이미지 플랫폼을 일치시킨다.
  ami_type = "AL2023_x86_64_STANDARD" # [수정] Worker CPU 아키텍처/지원 AMI 확인
  # [환경별 수정] ON_DEMAND 기본; SPOT 변경 시 중단 대응 설계 필요.
  capacity_type = "ON_DEMAND" # [수정] SPOT은 저렴하나 중단 가능
  # [리소스 참조] var.node_instance_type: 같은 디렉터리 variables.tf의 variable "node_instance_type". [환경별 수정] 노드 EC2 타입. CPU 아키텍처/AMI 및 Pod requests와 비용 확인.
  instance_types = [var.node_instance_type] # PDF t3.small * 2
  # [환경별 수정] 노드 EBS 크기 GiB. 이미지/로그 용량 및 비용 검토.
  disk_size = 20
  scaling_config {
    # [리소스 참조] var.node_desired_size: 같은 디렉터리 variables.tf의 variable "node_desired_size". [환경별 수정] 초기 노드 수. min <= desired <= max, Pod 용량 및 비용을 확인.
    desired_size = var.node_desired_size
    # [리소스 참조] var.node_min_size: 같은 디렉터리 variables.tf의 variable "node_min_size". [환경별 수정] 최소 노드 수. desired 이하로 설정; 자동 확장기 별도 필요.
    min_size = var.node_min_size
    # [리소스 참조] var.node_max_size: 같은 디렉터리 variables.tf의 variable "node_max_size". [환경별 수정] 최대 노드 수. desired 이상으로 설정; 이 값만으로 자동 확장되지는 않음.
    max_size = var.node_max_size
  }
  # [환경별 수정] 노드 업데이트 중 허용 불가용 수. 노드/Pod 가용성 목표와 함께 결정.
  update_config { max_unavailable = 1 }
  depends_on = [
    # [리소스 참조] aws_iam_role_policy_attachment.node_worker ← iam.tf의 resource "aws_iam_role_policy_attachment" "node_worker"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
    aws_iam_role_policy_attachment.node_worker,
    # [리소스 참조] aws_iam_role_policy_attachment.node_ecr ← iam.tf의 resource "aws_iam_role_policy_attachment" "node_ecr"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
    aws_iam_role_policy_attachment.node_ecr,
    # [리소스 참조] aws_iam_role_policy_attachment.node_cni ← iam.tf의 resource "aws_iam_role_policy_attachment" "node_cni"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
    aws_iam_role_policy_attachment.node_cni,
  ]
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  tags = { Name = "${var.cluster_name}-nodes" }
}
