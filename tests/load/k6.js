import http from "k6/http";
import { check, sleep } from "k6";

const BASE_URL = __ENV.BASE_URL || "http://localhost:8000";

export const options = {
  stages: [
    { duration: "10s", target: 10 }, // ramp up to 10 VUs
    { duration: "20s", target: 10 }, // hold at 10 VUs
    { duration: "10s", target: 0 },  // ramp down
  ],
  thresholds: {
    http_req_duration: ["p(95)<500"], // 95th percentile under 500ms
    http_req_failed: ["rate<0.01"],   // less than 1% errors
  },
};

const headers = { "Content-Type": "application/json" };

export default function () {
  // Health check
  const healthRes = http.get(`${BASE_URL}/health`);
  check(healthRes, {
    "health status 200": (r) => r.status === 200,
  });

  // List items
  const listRes = http.get(`${BASE_URL}/api/items/`, { headers });
  check(listRes, {
    "list status 200": (r) => r.status === 200,
  });

  // Create item
  const payload = JSON.stringify({
    title: `Load test item ${Date.now()}`,
    description: "Created during k6 load test",
    completed: false,
  });
  const createRes = http.post(`${BASE_URL}/api/items/`, payload, { headers });
  check(createRes, {
    "create status 201": (r) => r.status === 201,
  });

  if (createRes.status === 201) {
    const itemId = createRes.json("id");

    // Get item
    const getRes = http.get(`${BASE_URL}/api/items/${itemId}/`, { headers });
    check(getRes, {
      "get status 200": (r) => r.status === 200,
    });

    // Update item
    const updateRes = http.patch(
      `${BASE_URL}/api/items/${itemId}/`,
      JSON.stringify({ completed: true }),
      { headers },
    );
    check(updateRes, {
      "update status 200": (r) => r.status === 200,
    });

    // Delete item
    const deleteRes = http.del(`${BASE_URL}/api/items/${itemId}/`);
    check(deleteRes, {
      "delete status 204": (r) => r.status === 204,
    });
  }

  sleep(1);
}
