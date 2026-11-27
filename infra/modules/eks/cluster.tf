# [연결] EKS Control Plane 로그 그룹을 선생성. 삭제 시 로그 보존/비용 관리.
resource "aws_cloudwatch_log_group" "eks" {
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  name = "/aws/eks/${var.cluster_name}/cluster"
  # [환경별 수정] 로그 보존 일수. 감사 요구/비용에 맞게 조정.
  retention_in_days = 7 # [수정] 학습 7일, 운영은 컴플라이언스에 맞춰 조정
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  tags = { Name = "${var.cluster_name}-control-plane-logs" }
}
resource "aws_eks_cluster" "main" {
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  name = var.cluster_name
  # [리소스 참조] var.cluster_version: 같은 디렉터리 variables.tf의 variable "cluster_version". [환경별 수정] root main.tf의 var.kubernetes_version을 받음. 대상 리전 지원 및 도구 호환성을 확인.
  version = var.cluster_version # [PDF] 1.37: apply 전 ap-northeast-2 지원 여부 확인
  # [리소스 참조] aws_iam_role.cluster.arn ← iam.tf의 resource "aws_iam_role" "cluster"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  role_arn = aws_iam_role.cluster.arn # [연결] iam.tf aws_iam_role.cluster

  vpc_config {
    # [리소스 참조] var.private_subnet_ids: 같은 디렉터리 variables.tf의 variable "private_subnet_ids". [리소스 참조] root main.tf에서 module.vpc.private_subnet_ids를 전달; modules/vpc/subnets.tf의 aws_subnet.private[*].id에 해당. 수동 ID 입력하지 않음.
    subnet_ids              = var.private_subnet_ids # [연결] Root module.vpc.private_subnet_ids -> subnets.tf
    endpoint_private_access = true
    # [보안/운영 주의] hosted Runner용 공개 API. private-only 전환 시 VPN/사설 Runner 및 접근 경로 먼저 준비.
    endpoint_public_access = true # [실습] GitHub hosted Runner에서 kube API 접속용
    # [리소스 참조] var.cluster_public_access_cidrs: 같은 디렉터리 variables.tf의 variable "cluster_public_access_cidrs". [보안/운영 주의] 공개 EKS API 허용 CIDR. 실습 기본 전체 허용은 hosted Runner 편의용; 운영은 사설 Runner/VPN과 접근 제한.
    public_access_cidrs = var.cluster_public_access_cidrs # [보안] 운영 전 반드시 제한
  }
  access_config {
    authentication_mode = "API" # [연결] access_entries.tf API 기반 Access Entry
    # [보안/운영 주의] false 유지; 명시적 관리자 Access Entry를 생성한다.
    bootstrap_cluster_creator_admin_permissions = false # [보안] 관리자 명시 지정
  }
  enabled_cluster_log_types = ["api", "audit", "authenticator"]
  # [리소스 참조] aws_iam_role_policy_attachment.cluster ← iam.tf의 resource "aws_iam_role_policy_attachment" "cluster"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  # [리소스 참조] aws_cloudwatch_log_group.eks ← cluster.tf의 resource "aws_cloudwatch_log_group" "eks"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  depends_on = [aws_iam_role_policy_attachment.cluster, aws_cloudwatch_log_group.eks]
  # [리소스 참조] var.cluster_name: 같은 디렉터리 variables.tf의 variable "cluster_name". [프로젝트별 수정] EKS 클러스터 이름. GitHub EKS_CLUSTER_NAME과 kubeconfig를 새 output으로 갱신; 기존 클러스터 이름 변경은 교체 가능.
  tags = { Name = var.cluster_name }
}
