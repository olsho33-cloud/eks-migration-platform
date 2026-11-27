# ============================================================
# EKS 관리자 접근 설정
# ============================================================
# EKS 인증 모드가 API 또는 API_AND_CONFIG_MAP일 때 사용한다.
# IAM User 또는 IAM Role을 EKS 클러스터에 등록하고
# Kubernetes 클러스터 관리 권한을 부여한다.

resource "aws_eks_access_entry" "admin" {

  # [리소스 참조]
  # 같은 모듈의 aws_eks_cluster.main 리소스의 name 속성.
  # 생성된 EKS 클러스터에 관리자 접근 정보를 등록한다.
  cluster_name = aws_eks_cluster.main.name

  # [리소스 참조]
  # 같은 모듈 variables.tf의 admin_principal_arn 변수.
  # environments/dev/terraform.tfvars에서 설정한 값이
  # environments/dev/min.tf의 module "eks"를 통해 전달된다.
  principal_arn = var.admin_principal_arn

  # 일반 IAM User 또는 IAM Role 접근 유형
  type = "STANDARD"
}

# ============================================================
# EKS 관리자 접근 정책 연결
# ============================================================

resource "aws_eks_access_policy_association" "admin" {

  # [리소스 참조]
  # 같은 모듈의 aws_eks_cluster.main.name
  cluster_name = aws_eks_cluster.main.name

  # [리소스 참조]
  # 위 aws_eks_access_entry.admin 리소스의 principal_arn 속성.
  # Access Entry 생성 이후 정책이 연결되도록 의존성을 구성한다.
  principal_arn = aws_eks_access_entry.admin.principal_arn

  # [보안 주의]
  # AWS에서 제공하는 EKS 클러스터 관리자 접근 정책.
  # 클러스터 전체에 대한 관리자 권한을 부여한다.
  # 일반 개발자 또는 CI/CD Role에는 사용하지 않는다.
  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  # [보안 주의]
  # cluster: 클러스터 전체 접근 권한.
  # 일반 개발자는 namespace 단위 권한을 권장한다.
  access_scope {
    type = "cluster"
  }
}
