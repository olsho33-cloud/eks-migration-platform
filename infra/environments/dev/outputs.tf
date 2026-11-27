# [리소스 참조] module.eks.cluster_name ← modules/eks/outputs.tf의 output "cluster_name" (aws_eks_cluster.main.name). 자동 연결값; 수동 수정 불필요.
output "cluster_name" { value = module.eks.cluster_name }
# [리소스 참조] module.eks.cluster_endpoint ← modules/eks/outputs.tf의 output "cluster_endpoint" (aws_eks_cluster.main.endpoint). 자동 연결값; 수동 수정 불필요.
output "cluster_endpoint" { value = module.eks.cluster_endpoint }
# [리소스 참조] module.ecr.repository_url ← modules/ecr/outputs.tf의 output "repository_url" (aws_ecr_repository.main.repository_url). 자동 연결값; 수동 수정 불필요.
output "ecr_repository_url" { value = module.ecr.repository_url }
# [리소스 참조] module.ecr.repository_name ← modules/ecr/outputs.tf의 output "repository_name" (aws_ecr_repository.main.name). 자동 연결값; 수동 수정 불필요.
output "ecr_repository_name" { value = module.ecr.repository_name }
# [리소스 참조] module.github_oidc.role_arn ← modules/github-oidc/outputs.tf의 output "role_arn" (aws_iam_role.github.arn). 자동 연결값; 수동 수정 불필요.
output "github_actions_role_arn" { value = module.github_oidc.role_arn }
# [리소스 참조] module.alb_controller_irsa.role_arn ← modules/alb-controller-irsa/outputs.tf의 output "role_arn" (aws_iam_role.controller.arn). 자동 연결값; 수동 수정 불필요.
output "alb_controller_role_arn" { value = module.alb_controller_irsa.role_arn }
# [리소스 참조] module.vpc.vpc_id ← modules/vpc/outputs.tf의 output "vpc_id" (aws_vpc.main.id). 자동 연결값; 수동 수정 불필요.
output "vpc_id" { value = module.vpc.vpc_id }
# [리소스 참조] module.vpc.public_subnet_ids ← modules/vpc/outputs.tf의 output "public_subnet_ids" ([for i in sort(keys(aws_subnet.public)) : aws_subnet.public[i].id]). 자동 연결값; 수동 수정 불필요.
output "public_subnet_ids" { value = module.vpc.public_subnet_ids }
# [리소스 참조] module.vpc.private_subnet_ids ← modules/vpc/outputs.tf의 output "private_subnet_ids" ([for i in sort(keys(aws_subnet.private)) : aws_subnet.private[i].id]). 자동 연결값; 수동 수정 불필요.
output "private_subnet_ids" { value = module.vpc.private_subnet_ids }
# [리소스 참조] module.vpc.nat_gateway_id ← modules/vpc/outputs.tf의 output "nat_gateway_id" (aws_nat_gateway.main.id). 자동 연결값; 수동 수정 불필요.
output "nat_gateway_id" { value = module.vpc.nat_gateway_id }
