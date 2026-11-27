# [고정] Control Plane/Node AMI와 호환되는 최신 기본 Add-on을 EKS에서 선택하게 한다.
# [운영] aws eks describe-addon-versions로 호환 버전을 검토하고 버전 pin 고려.
resource "aws_eks_addon" "vpc_cni" {
  # [리소스 참조] aws_eks_cluster.main.name ← cluster.tf의 resource "aws_eks_cluster" "main"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  cluster_name = aws_eks_cluster.main.name # [연결] cluster.tf
  # [유지 권장] EKS 기본 Add-on 이름. 버전은 클러스터 호환성 검토 후 지정.
  addon_name = "vpc-cni"
  # [참고] 클러스터 생성 과정의 self-managed Add-on과 충돌할 경우 최신 기본 설정으로 교체.
  # [보안/운영 주의] 기존 자체 관리 Add-on 설정을 덮어쓸 수 있음. 기존 클러스터 도입 시 설정 검토.
  resolve_conflicts_on_create = "OVERWRITE"
  # [리소스 참조] aws_eks_node_group.main ← node_groups.tf의 resource "aws_eks_node_group" "main"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  depends_on = [aws_eks_node_group.main]
}
resource "aws_eks_addon" "kube_proxy" {
  # [리소스 참조] aws_eks_cluster.main.name ← cluster.tf의 resource "aws_eks_cluster" "main"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  cluster_name = aws_eks_cluster.main.name # [연결] cluster.tf
  # [유지 권장] EKS 기본 Add-on 이름. 버전은 클러스터 호환성 검토 후 지정.
  addon_name = "kube-proxy"
  # [보안/운영 주의] 기존 자체 관리 Add-on 설정을 덮어쓸 수 있음. 기존 클러스터 도입 시 설정 검토.
  resolve_conflicts_on_create = "OVERWRITE"
  # [리소스 참조] aws_eks_node_group.main ← node_groups.tf의 resource "aws_eks_node_group" "main"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  depends_on = [aws_eks_node_group.main]
}
resource "aws_eks_addon" "coredns" {
  # [리소스 참조] aws_eks_cluster.main.name ← cluster.tf의 resource "aws_eks_cluster" "main"; 생성된 리소스 이름를 전달한다. 직접 ARN/ID를 하드코딩하지 않는다.
  cluster_name = aws_eks_cluster.main.name # [연결] cluster.tf
  # [유지 권장] EKS 기본 Add-on 이름. 버전은 클러스터 호환성 검토 후 지정.
  addon_name = "coredns"
  # [보안/운영 주의] 기존 자체 관리 Add-on 설정을 덮어쓸 수 있음. 기존 클러스터 도입 시 설정 검토.
  resolve_conflicts_on_create = "OVERWRITE"
  # [리소스 참조] aws_eks_node_group.main ← node_groups.tf의 resource "aws_eks_node_group" "main"; 리소스/데이터 의존성을 연결한다. 직접 ARN/ID를 하드코딩하지 않는다.
  depends_on = [aws_eks_node_group.main] # [연결] 노드 생성 후 CoreDNS Pod 스케줄링
}
