resource "aws_ecr_repository" "main" {
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  # [프로젝트별 수정] 앱/저장소 이름의 orders-api 부분. 변경 시 새 ECR output을 CI/Helm/스크립트에 전달; 기존 ECR 교체에 주의.
  name = "${var.project_name}-orders-api" # [수정] CI가 Push할 repository 이름
  # [보안/운영 주의] 불변 태그 유지. 재배포는 새로운 태그 또는 기존 digest 사용.
  image_tag_mutability = "IMMUTABLE" # [보안] 같은 태그에 다른 이미지를 덮어쓰지 않는다.
  # [리소스 참조] var.ecr_force_delete: 같은 디렉터리 variables.tf의 variable "ecr_force_delete". [보안/운영 주의] false 유지 권장. true면 destroy 시 이미지까지 삭제; 공유/운영 Repository에서는 금지.
  force_delete = var.ecr_force_delete # [주의] true면 destroy 시 이미지도 삭제됨.
  # [보안/운영 주의] AES256 기본. 고객 관리 KMS 요구 시 key 정책/비용 포함 검토.
  encryption_configuration { encryption_type = "AES256" } # [선택] 운영 KMS key로 대체 가능
  # [보안/운영 주의] push 시 스캔 유지. 운영에서 스캔 결과 차단 정책 추가 검토.
  image_scanning_configuration { scan_on_push = true }
  # [리소스 참조] var.project_name: 같은 디렉터리 variables.tf의 variable "project_name". [프로젝트별 수정] 프로젝트 공통 이름. ECR/ IAM Role/ VPC 태그 접두사에 전달된다. 새 프로젝트에서 tfvars를 변경; 기존 state 변경은 교체 가능.
  # [프로젝트별 수정] 앱/저장소 이름의 orders-api 부분. 변경 시 새 ECR output을 CI/Helm/스크립트에 전달; 기존 ECR 교체에 주의.
  tags = { Name = "${var.project_name}-orders-api" }
}
