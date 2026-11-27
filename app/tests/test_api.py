# [리소스 참조] app/app.py create_app 함수. 모듈 구조 변경 시 import도 변경.
from app import create_app


# [프로젝트별 수정] 헬스체크 계약. 앱 라우트 변경 시 테스트와 배포 probe를 함께 수정.
def test_health_and_ready():
    client = create_app().test_client()
    assert client.get("/health").status_code == 200
    assert client.get("/ready").status_code == 200


# [프로젝트별 수정] 실제 API 경로/요청/응답 스키마에 맞게 수정. 성공/오류 테스트를 모두 유지.
def test_orders_create_and_list():
    client = create_app().test_client()
    assert client.get("/api/v1/orders").json["count"] == 0
    response = client.post("/api/v1/orders", json={"item": "keyboard", "quantity": 2})
    assert response.status_code == 201
    assert response.json["id"] == 1
    listing = client.get("/api/v1/orders")
    assert listing.status_code == 200
    assert listing.json["orders"][0]["item"] == "keyboard"


# [프로젝트별 수정] 실제 API 경로/요청/응답 스키마에 맞게 수정. 성공/오류 테스트를 모두 유지.
def test_orders_validation():
    client = create_app().test_client()
    assert client.post("/api/v1/orders", json={"item": "", "quantity": 1}).status_code == 400
    assert client.post("/api/v1/orders", json={"item": "x", "quantity": 0}).status_code == 400
    assert client.post("/api/v1/orders", json={"item": "x", "quantity": True}).status_code == 400
