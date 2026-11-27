# [보안] 계정 전체 ECR Push가 아니라 이 프로젝트 Repository만 수정 가능.
data "aws_iam_policy_document" "github_permissions" {
  statement {
    sid       = "ECRAuthorizationToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"] # [AWS 제약] ecr:GetAuthorizationToken은 Resource * 필요
  }
  statement {
    sid    = "ProjectECRPush"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability", "ecr:CompleteLayerUpload",
      "ecr:InitiateLayerUpload", "ecr:UploadLayerPart", "ecr:PutImage",
      # [중요] PDF에서 겪었던 ECR 403 방지를 위해 조회 권한도 명시.
      "ecr:BatchGetImage", "ecr:DescribeImages", "ecr:GetDownloadUrlForLayer", "ecr:ListImages"
    ]
    # [리소스 참조] var.ecr_repository_arn: 같은 디렉터리 variables.tf의 variable "ecr_repository_arn". [리소스 참조] root main.tf의 module.ecr.repository_arn -> modules/ecr/outputs.tf -> aws_ecr_repository.main.arn. IAM Push 범위를 이 저장소로 제한.
    resources = [var.ecr_repository_arn] # [연결] modules/ecr/main.tf aws_ecr_repository.main.arn
  }
  statement {
    sid     = "DescribeOneEKSCluster"
    effect  = "Allow"
    actions = ["eks:DescribeCluster"]
    # [리소스 참조] var.eks_cluster_arn: 같은 디렉터리 variables.tf의 variable "eks_cluster_arn". [리소스 참조] root main.tf의 module.eks.cluster_arn -> modules/eks/outputs.tf -> aws_eks_cluster.main.arn. DescribeCluster 대상 제한.
    resources = [var.eks_cluster_arn] # [연결] modules/eks/cluster.tf aws_eks_cluster.main.arn
  }
  # [참고] Kubernetes 실제 변경 권한은 IAM이 아니라 EKS Access Entry + k8s/ci-rbac.yaml.
}
resource "aws_iam_policy" "github" {
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  name = "${var.project_name}-github-deploy-policy"
  # [리소스 참조] data.aws_iam_policy_document.github_permissions.json ← policies.tf의 data "aws_iam_policy_document" "github_permissions"; 정책 JSON 문서를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  policy = data.aws_iam_policy_document.github_permissions.json
}
resource "aws_iam_role_policy_attachment" "github" {
  # [리소스 참조] aws_iam_role.github.name ← role.tf의 resource "aws_iam_role" "github"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  role = aws_iam_role.github.name # [연결] role.tf GitHub Role
  # [리소스 참조] aws_iam_policy.github.arn ← policies.tf의 resource "aws_iam_policy" "github"; IAM/AWS 리소스 ARN를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  policy_arn = aws_iam_policy.github.arn # [연결] 위 프로젝트 전용 IAM Policy
}
