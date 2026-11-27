"""Orders API: PDF에서 요구한 /health, /ready, /api/v1/orders.

[실습] 주문 데이터는 메모리에만 저장한다. Pod 재시작/복제 시 데이터가 공유되지 않는다.
[운영] RDS 등 영속 저장소로 바꾸고 readiness에서 필수 의존성을 확인한다.
"""
from __future__ import annotations

import os
from threading import Lock
from flask import Flask, jsonify, request


# [프로젝트별 수정] 실제 비즈니스 로직으로 교체하는 앱 factory. Dockerfile gunicorn app:app 및 tests import와 연결.
def create_app() -> Flask:
    app = Flask(__name__)
    app.config["JSON_SORT_KEYS"] = False

    # [실습] 프로세스별 메모리. Gunicorn worker 2개면 worker마다 별도 데이터다.
    # 데이터 일관성을 기대하면 DB로 전환해야 한다.
    # [보안/운영 주의] 메모리 저장소는 학습용. 다중 Pod/worker에서 공유되지 않으며 운영은 외부 DB와 인증 필요.
    orders: list[dict[str, object]] = []
    lock = Lock()

    # [프로젝트별 수정] liveness/startup 경로를 변경하면 raw/Helm probes와 CI/health-check.sh도 변경.
    @app.get("/health")
    def health():
        # Liveness: 외부 의존성(DB 등)을 검사하지 않아 재시작 루프를 피한다.
        # [프로젝트별 수정] 응답의 서비스 표시 이름. 실제 K8s 리소스 선택에는 사용되지 않음.
        return jsonify(status="ok", service="orders-api"), 200

    # [프로젝트별 수정] readiness 경로. k8s deployment, Helm probes.readiness, Ingress ALB healthcheck-path, CI 및 scripts와 동일.
    @app.get("/ready")
    def ready():
        # [선택] 운영 전환 시 필수 의존성 검사 코드를 추가한다.
        return jsonify(status="ready"), 200

    # [프로젝트별 수정] 주문 도메인 API 예시. 새 프로젝트의 API 경로/입력/출력으로 교체하고 test_api.py, CI smoke test, scripts/health-check.sh 수정.
    @app.get("/api/v1/orders")
    def list_orders():
        with lock:
            snapshot = list(orders)
        return jsonify(orders=snapshot, count=len(snapshot)), 200

    # [프로젝트별 수정] 주문 도메인 API 예시. 새 프로젝트의 API 경로/입력/출력으로 교체하고 test_api.py, CI smoke test, scripts/health-check.sh 수정.
    @app.post("/api/v1/orders")
    def create_order():
        # [프로젝트별 수정] 요청 검증 및 스키마. 새 비즈니스 요구사항에 맞춰 검증/인증/권한/DB 저장 로직을 구현.
        payload = request.get_json(silent=True)
        if not isinstance(payload, dict):
            return jsonify(error="JSON object required"), 400
        item = payload.get("item")
        quantity = payload.get("quantity")
        if not isinstance(item, str) or not item.strip():
            return jsonify(error="item must be a non-empty string"), 400
        if type(quantity) is not int or quantity < 1:  # bool은 int의 하위형이므로 type 검사
            return jsonify(error="quantity must be a positive integer"), 400
        with lock:
            new_order = {"id": len(orders) + 1, "item": item.strip(), "quantity": quantity}
            orders.append(new_order)
        return jsonify(new_order), 201

    @app.get("/")
    def index():
        # [프로젝트별 수정] 서비스 이름 및 APP_VERSION 환경변수. 실제 버전을 주입할 경우 Deployment env 추가.
        return jsonify(service="orders-api", version=os.getenv("APP_VERSION", "dev")), 200

    return app


app = create_app()

if __name__ == "__main__":
    # [고정] 컨테이너 밖에서도 접속 가능하도록 0.0.0.0 바인딩.
    # [프로젝트별 수정] 로컬 앱 포트. app/app.py의 port, Dockerfile EXPOSE 및 Gunicorn --bind, k8s containerPort, Helm service.targetPort, CI/Docker 포트 매핑과 검증 URL을 일치시킨다. Service port 80은 별개.
    # [보안/운영 주의] 개발 서버는 운영에 사용하지 않고 debug=False 유지.
    app.run(host="0.0.0.0", port=5000, debug=False)
