# Postman API Tests

## Prerequisites

Install [Newman](https://github.com/postmanlabs/newman) (the Postman CLI runner):

```bash
npm install -g newman
# or
npx newman --version
```

## Running the collection

Make sure the backend is running on `http://localhost:8000`, then:

```bash
# From the project root
npx newman run tests/postman/haikus.postman_collection.json

# With a custom base URL
npx newman run tests/postman/haikus.postman_collection.json \
  --env-var "baseUrl=http://localhost:8000"

# HTML report (requires newman-reporter-htmlextra)
npx newman run tests/postman/haikus.postman_collection.json \
  -r htmlextra --reporter-htmlextra-export tests/postman/report.html
```

## Collection overview

| Folder | Requests |
|--------|----------|
| Health | GET /health |
| Items  | GET /api/items/, POST /api/items/, GET /api/items/:id/, PATCH /api/items/:id/, DELETE /api/items/:id/ |

The collection runs in order: it creates an item, retrieves it, updates it, deletes it, and verifies the 404 after deletion. Collection variables (`itemId`) chain the requests together.
