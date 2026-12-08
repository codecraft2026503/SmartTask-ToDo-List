import pytest

from app import create_app
from app.config import TestConfig


@pytest.fixture()
def client():
    return create_app(TestConfig).test_client()


def auth(client):
    r = client.post("/api/auth/register", json={"name": "Demo", "email": "d@x.com", "password": "secret1"})
    assert r.status_code == 201
    return {"Authorization": "Bearer " + r.get_json()["token"]}


def test_full_flow(client):
    h = auth(client)
    assert client.post("/api/auth/login", json={"email": "d@x.com", "password": "secret1"}).status_code == 200
    r = client.post("/api/tasks", json={"title": "Write report", "importance": 5, "effort": 3}, headers=h)
    assert r.status_code == 201
    tid = r.get_json()["task"]["id"]
    assert client.get("/api/tasks", headers=h).get_json()["tasks"]
    assert client.post(f"/api/tasks/{tid}/complete", headers=h).get_json()["xp"] == 10
    v = client.post("/api/voice/command", json={"text": "add meeting urgent"}, headers=h)
    assert v.status_code == 201 and v.get_json()["task"]["importance"] == 5
    assert client.put("/api/priority/energy", json={"energy": 3}, headers=h).status_code == 200
    s = client.post("/api/scheduler/generate", json={}, headers=h)
    assert s.status_code == 201 and s.get_json()["blocks"]
    a = client.get("/api/analytics/summary", headers=h).get_json()
    assert a["total"] == 2 and a["done"] == 1
    assert client.post("/api/subscriptions/subscribe", json={"plan": "pro"}, headers=h).get_json()["plan"] == "pro"


def test_auth_required(client):
    assert client.get("/api/tasks").status_code == 401
    assert client.get("/api/health").headers.get("X-Build-Id")
