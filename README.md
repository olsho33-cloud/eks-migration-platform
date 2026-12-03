# EKS Migration Platform

기존 Flask 주문 API를 Docker로 컨테이너화하고, 로컬 Kubernetes(kind)에서 검증한 뒤 AWS EKS로 이전한 개인 Cloud/DevOps 실습 프로젝트입니다. Terraform 기반 인프라 구축부터 Helm 배포, 자동 확장, 모니터링, GitHub Actions CI/CD 및 리소스 정리까지 수행했습니다.

> **프로젝트 범위:** 기존 애플리케이션의 실행 환경을 Kubernetes로 이전하는 실습입니다. 실제 기업의 온프레미스 네트워크 또는 운영 데이터베이스 마이그레이션을 수행한 프로젝트는 아닙니다.

## 1. 아키텍처

```mermaid
flowchart LR
    Dev["Developer"] --> GH["GitHub Actions"]
    GH -->|OIDC| STS["AWS STS / IAM Role"]
    GH -->|Build and push| ECR["Amazon ECR"]
    GH -->|Helm upgrade| API["EKS Control Plane"]
    User["Allowed client"] --> ALB
    subgraph VPC["AWS VPC · Seoul Region · 2 AZs"]
      subgraph PUB["Public subnets"]
        ALB["Application Load Balancer"]
        NAT["NAT Gateway"]
      end
      subgraph PRI["Private subnets"]
        NG["EKS Managed Node Group"]
        P1["Orders API Pod"]
        P2["Orders API Pod"]
        NG --- P1
        NG --- P2
        LBC["AWS Load Balancer Controller"]
        SVC["ClusterIP Service"]
        ING["Ingress"]
        HPA["HPA"]
        DEP["Orders API Deployment"]
      end
    end
    API --> NG
    NG -->|Image pull via network| ECR
    NG --> NAT
    ING -.->|Backend reference| SVC
    LBC -.->|Reconcile| ALB
    ALB -->|IP targets :5000| P1
    ALB -->|IP targets :5000| P2
    SVC -.-> P1
    SVC -.-> P2
    HPA -.->|Scale replicas| DEP
    DEP -.->|Manage replicas| P1
    DEP -.-> P2
    NG --> CW["CloudWatch Container Insights"]
```

*개념도: ALB의 IP target 방식은 Service의 ClusterIP를 경유하지 않고 Pod IP로 전달합니다. Ingress와 Service는 Controller가 대상 및 라우팅을 구성하는 데 사용됩니다. HPA는 노드 수가 아닌 애플리케이션 Replica 수를 조절합니다.*

## 2. 기술 스택

| 영역 | 사용 기술 |
|---|---|
| Infrastructure as Code | Terraform, AWS Provider |
| AWS | VPC, EC2, EKS, ECR, ALB, IAM, STS, CloudWatch |
| Container | Docker, Python 3.12, Flask, Gunicorn |
| Kubernetes | kind, Deployment, Service, Ingress, RBAC, HPA |
| Deployment | Helm, GitHub Actions, OIDC |
| Testing | pytest, HTTP smoke test, rollout verification |
| Development | Linux (WSL2), Bash, Git, AWS CLI |

## 3. 주요 구현 내용

| 영역 | 구현 및 검증 |
|---|---|
| 네트워크 | 2개 AZ, Public/Private Subnet, IGW, 단일 NAT Gateway, Route Table |
| EKS | Managed Node Group, Private Worker Node, VPC CNI/CoreDNS/kube-proxy, 명시적 관리자 Access Entry |
| 애플리케이션 | Flask API 컨테이너화, 비 root 사용자, Startup/Liveness/Readiness Probe, CPU·메모리 Requests/Limits |
| 외부 접근 | AWS Load Balancer Controller, IRSA, Internet-facing ALB, IP target, 접근 CIDR 제한 |
| 배포 관리 | Helm Chart, 기존 리소스 소유권 이전, Upgrade/Rollback |
| 자동 확장 | Metrics Server와 CPU 기반 HPA, 부하 테스트를 통한 Scale-out/Scale-in |
| 모니터링 | EKS Control Plane 로그, CloudWatch Observability Add-on, 전용 IRSA, 로그 보존 기간 7일 |
| 자동 배포 | GitHub OIDC 인증, ECR 불변 태그, Git SHA 기반 이미지 배포, Helm atomic upgrade |
| 검증 | API 테스트, 컨테이너 준비 상태 검사, EKS Rollout 및 실제 배포 이미지 비교 |

## 4. CI/CD 흐름

```mermaid
flowchart TD
    A["Push to main"] --> B["Python syntax / pytest"]
    B --> C["Validate actual OIDC claims"]
    C --> D["Assume IAM Role / verify AWS identity"]
    D --> E["EKS version and RBAC check"]
    E --> F["Helm validation / ECR login"]
    F --> G["Build image or reuse existing commit SHA"]
    G --> H["Container readiness / smoke test for new image"]
    H --> I["ECR push / verify image"]
    I --> J["Helm upgrade --atomic --wait"]
    J --> K["Rollout / verify deployed image URI"]
```

- 테스트 성공 후에만 배포 작업 실행
- OIDC의 issuer, audience, subject 및 repository/ref 실제값 비교
- AWS 장기 Access Key를 GitHub에 저장하지 않고 임시 자격 증명 사용
- 동일한 Git SHA 이미지가 이미 존재하면 재사용하여 불변 태그 충돌 방지
- 새 이미지의 컨테이너 시작 상태와 API 응답을 확인한 후 Push
- Helm Upgrade 실패 시 이전 Release로 복구하도록 구성
- 배포 후 Deployment의 이미지 URI와 예상 Git SHA 이미지 URI 비교

Workflow: [ci-cd.yaml](.github/workflows/ci-cd.yaml)

## 5. 보안 설계와 운영상 한계

| 보안 영역 | 적용 내용 |
|---|---|
| IAM | GitHub 배포 Role의 ECR 접근을 프로젝트 Repository로 제한하고 EKS 조회 대상을 프로젝트 Cluster로 제한 |
| EKS 인증/인가 | 관리자 Access Entry와 CI 배포용 Access Entry 분리, `orders` Namespace의 Role/RoleBinding 사용 |
| IRSA | ALB Controller 및 CloudWatch Agent에 전용 IAM Role 연결 |
| 컨테이너 | 비 root 실행, 권한 상승 제한, 읽기 전용 Root Filesystem, Linux capabilities 제거 |
| 이미지 | ECR AES256 암호화, Push 시 스캔, 불변 이미지 태그 및 Lifecycle 관리 |
| 네트워크 | Worker Node의 Private Subnet 배치, ALB 접근 허용 CIDR 제한 |
| 감사 | EKS API/Audit/Authenticator 로그, Container Insights |

**실습 환경의 한계 및 운영 전 개선 사항**

- GitHub-hosted Runner 접근을 위한 공개 EKS API를 사용했습니다. 운영 환경에서는 사설 Runner/VPN 및 API 접근 범위 제한을 고려해야 합니다.
- ALB는 실습용 HTTP입니다. 운영 환경에는 ACM 인증서와 HTTPS, 사용자 인증 및 권한 검사가 필요합니다.
- 단일 NAT Gateway는 비용을 고려한 구성으로, AZ 장애에 대한 고가용성을 보장하지 않습니다.
- 주문 데이터는 프로세스 메모리에 저장됩니다. 여러 Pod 간 공유되지 않고 재시작 시 사라지므로 운영 환경에서는 외부 영속 저장소와 인증을 도입해야 합니다.
- Helm Release 저장을 위한 Namespace Secret 권한은 같은 Namespace의 다른 Secret 접근도 허용할 수 있으므로 운영에서는 배포 경계와 권한을 재검토해야 합니다.
- HPA는 Pod 수를 확장하지만 Node 자동 확장은 별도 구성이 필요합니다.

## 6. 트러블슈팅

실습 중 발생한 장애를 서비스 계층별로 분리하여 원인을 확인하고 수정했습니다.

| 발생 문제 | 원인 및 조사 | 해결 |
|---|---|---|
| Terraform Backend 초기화 실패 | 존재하지 않는 S3 Bucket을 Backend 설정에서 참조 | Local Backend로 변경하고 환경별 Backend 설정 분리 |
| Terraform Module 오류 | 하위 모듈 누락, 중복 VPC 선언, 입력/출력 불일치 | 실제 모듈 경로와 리소스 선언, 변수 및 Output 연결 수정 |
| kubectl Unauthorized | AWS 인증은 정상이나 관리자 EKS Access Entry와 정책 연결 누락 | Terraform으로 관리자 Access Entry 및 Access Policy Association 추가 |
| Service port-forward 실패 | 컨테이너 Port 5000과 Service Port 80 혼동 | Service Port를 확인하고 `8080:80`으로 연결 |
| ALB DNS 해석 실패 | ALB/Target 등록 및 DNS 준비 상태 확인 필요 | ALB 상태, Target Health, DNS 해석을 순차적으로 확인 |
| GitHub OIDC Subject 불일치 | 실제 토큰의 Subject에 소유자·저장소 ID가 포함됨 | 실제 Claims를 확인하고 IAM Trust Policy와 Workflow 기대값을 일치시킴 |
| AWS 자격 증명 로딩 실패 | Repository Variable과 Role ARN 확인 필요 | 변수의 존재 여부 및 실제 IAM Role ARN 비교 단계 추가 |
| CI 컨테이너 Connection reset | 로컬 재현에서는 정상 실행되어 컨테이너 시작 시점의 연결 실패 가능성을 확인 | 제한된 Readiness 재시도, 컨테이너 실행 상태 확인 및 실패 로그 수집 추가 |

마지막 Connection reset의 정확한 최초 원인은 당시 Runner 로그만으로 확정하지 못했습니다. 준비 상태 검증과 로그 수집을 강화한 뒤 자동 배포 성공을 확인했습니다.

## 7. 구축 및 검증 결과

| 항목 | 실습 결과 |
|---|---|
| EKS | Cluster 연결 성공, Worker Node 2개 Ready |
| Kubernetes | Deployment 2/2 Available, Service 및 EndpointSlice 확인 |
| API | /health, /ready, /api/v1/orders 정상 응답 |
| ALB | Target 등록 및 외부 접속 확인 |
| Helm | 기존 리소스의 Helm 전환 및 배포 관리 실습 |
| HPA | 부하 테스트에서 Replica 2 → 4 → 2 조절 확인 |
| CI/CD | GitHub Actions의 Orders API CI-CD 성공 확인 |

**확인된 CI/CD 실행 기록:** [성공한 Workflow Run](https://github.com/olsho33-cloud/eks-migration-platform/actions/runs/46022877593) · [해당 Commit](https://github.com/olsho33-cloud/eks-migration-platform/commit/3b987cb074ebf7c30b7526f4542396c84b63cd7c)

위 결과는 실습 시점의 기록이며, 현재 서비스의 상시 운영이나 가용성을 의미하지 않습니다. AWS 리소스는 실습 종료 후 비용이 발생하지 않도록 정리하는 것을 원칙으로 합니다.

## 8. 프로젝트 구조

```text
eks-migration-platform/
├── app/
│   ├── app.py
│   ├── dockerfile
│   ├── requirements.txt
│   └── tests/
├── infra/
│   ├── environments/dev/     # Terraform Root Module
│   │   ├── min.tf
│   │   └── monitoring.tf
│   └── modules/
│       ├── vpc/
│       ├── ecr/
│       ├── eks/
│       ├── github-oidc/
│       └── alb-controller-irsa/
├── k8s/                     # 기본 배포, Ingress, RBAC
├── helm/
│   └── orders-api/           # 애플리케이션 Helm Chart
└── .github/workflows/        # 인증 테스트 및 CI/CD
```

주요 코드: [애플리케이션](app/app.py) · [Terraform 모듈 연결](infra/environments/dev/min.tf) · [관리자 Access Entry](infra/modules/eks/access_entries.tf) · [배포 RBAC](k8s/ci-rbac.yaml) · [Helm Chart](helm/orders-api/) · [모니터링](infra/environments/dev/monitoring.tf)

## 9. 실행 및 비용 관리

로컬에서 앱 테스트 및 이미지 빌드:

```bash
cd app
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt pytest
python -m pytest tests/ -v
docker build -f dockerfile -t orders-api:v1 .
```

AWS 재구축 전에는 대상 계정, 리전, 실제 OIDC Subject, 관리자 IAM Principal, 지원 Kubernetes/Add-on 버전, Controller IAM Policy, 접근 CIDR, ECR 주소 및 Workflow 기대값을 현재 환경에 맞게 검토해야 합니다. Terraform 변수 파일과 GitHub Repository Variables도 별도 설정이 필요합니다.

인프라 작업은 `infra/environments/dev`에서 수행하며, 변경 계획 검토 이후에만 Apply합니다.

```bash
cd infra/environments/dev
terraform init
terraform validate
terraform plan -input=false -out=tfplan
# Review the plan before applying:
# terraform apply tfplan
```

종료 시에는 배포 Workflow 중지 → Helm 애플리케이션/Ingress 삭제 → ALB 및 Target Group 삭제 확인 → Controller/Add-on 정리 → 공유 OIDC Provider 확인 및 ECR 이미지 정리 → Terraform Destroy Plan 검토 및 적용 → 잔여 리소스와 Billing 점검 순서로 진행합니다.

> 이 저장소는 실습 당시의 구성입니다. AWS 리소스를 다시 생성하면 요금이 발생할 수 있으며, 현재 환경에 맞춘 설정 변경 없이 바로 배포할 수 있는 범용 운영 템플릿은 아닙니다.

## 10. 학습 목표 및 성과

- Terraform 모듈과 Output을 활용한 AWS 리소스 간 의존성 관리
- Kubernetes 배포, 네트워킹, Probe 및 Rollback 동작 이해
- AWS IAM 인증과 Kubernetes RBAC 인가의 구분 및 장애 해결
- OIDC 기반 임시 자격 증명과 자동 배포 구현
- 로그, 이벤트, Target Health, 실제 이미지 URI를 이용한 계층별 트러블슈팅

단순 리소스 생성보다 **재현 가능한 인프라 구성, 배포 검증, 장애 분석, 보안과 비용 관리**에 집중한 프로젝트입니다.
