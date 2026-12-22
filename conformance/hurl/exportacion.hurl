# Export scenarios (case C11).
# Covers the 3 export operations: createProductExport, getJob and getJobResult. The admin creates a category and two
# products whose descriptions include a comma and quotes, starts an export (202 with Location), polls the job until
# it succeeds and downloads the CSV with the exact header. It also checks that another user gets 404, the 404 of
# unknown jobs, the 422 of an invalid filter and the 401 without token. The file signs in as the initial admin,
# creates its own data and does not depend on other files. Variables: base_url, admin_email, admin_password.

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{admin_email}}",
  "password": "{{admin_password}}"
}
HTTP 200
[Captures]
admin_token: jsonpath "$.access_token"

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "exp-{{newUuid}}"
}
HTTP 201
[Captures]
category_id: jsonpath "$.id"
token: jsonpath "$.name" regex "^exp-([0-9a-f]{8})"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "E-{{token}}-1",
  "name": "Export product one",
  "description": "Tenkeyless, brown switches",
  "price_cents": 8990,
  "category_id": "{{category_id}}",
  "stock": 25
}
HTTP 201

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "E-{{token}}-2",
  "name": "Export product two",
  "description": "Called \"quiet\" by users",
  "price_cents": 1500,
  "category_id": "{{category_id}}",
  "stock": 3
}
HTTP 201

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "E-{{token}}-3",
  "name": "=1+1",
  "description": "Formula-like name",
  "price_cents": 100,
  "category_id": "{{category_id}}",
  "stock": 1
}
HTTP 201

# op: createProductExport
POST {{base_url}}/api/v1/products/exports
Authorization: Bearer {{admin_token}}
{
  "category_id": "{{category_id}}"
}
HTTP 202
[Captures]
job_id: jsonpath "$.id"
[Asserts]
header "Location" == "/api/v1/jobs/{{job_id}}"
jsonpath "$.id" matches /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/
jsonpath "$.type" == "products_export"
jsonpath "$.status" == "pending"
jsonpath "$.created_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/
jsonpath "$.started_at" == null
jsonpath "$.finished_at" == null
jsonpath "$.error" == null
jsonpath "$.result_url" == null

# op: getJob
GET {{base_url}}/api/v1/jobs/{{job_id}}
Authorization: Bearer {{admin_token}}
[Options]
retry: 30
retry-interval: 500ms
HTTP 200
[Asserts]
jsonpath "$.id" == "{{job_id}}"
jsonpath "$.type" == "products_export"
jsonpath "$.status" == "succeeded"
jsonpath "$.error" == null
jsonpath "$.finished_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/
jsonpath "$.result_url" == "/api/v1/jobs/{{job_id}}/result"
jsonpath "$.result_url" endsWith "/result"

# op: getJobResult
GET {{base_url}}/api/v1/jobs/{{job_id}}/result
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
header "Content-Type" contains "text/csv"
header "Content-Disposition" contains "attachment"
header "Content-Disposition" contains "products-{{job_id}}.csv"
body startsWith "id,sku,name,description,price_cents,category_id,stock,active,created_at,updated_at"
body contains "E-{{token}}-1"
body contains "E-{{token}}-2"
body contains "\"Tenkeyless, brown switches\""
body contains "\"Called \"\"quiet\"\" by users\""
body contains "'=1+1"

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
{
  "email": "export-{{newUuid}}@example.test",
  "name": "Export Member",
  "password": "member-password-001"
}
HTTP 201
[Captures]
user_email: jsonpath "$.email"

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{user_email}}",
  "password": "member-password-001"
}
HTTP 200
[Captures]
user_token: jsonpath "$.access_token"

# op: getJob
GET {{base_url}}/api/v1/jobs/{{job_id}}
Authorization: Bearer {{user_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 404

# op: getJobResult
GET {{base_url}}/api/v1/jobs/{{job_id}}/result
Authorization: Bearer {{user_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: createProductExport
POST {{base_url}}/api/v1/products/exports
Authorization: Bearer {{user_token}}
{}
HTTP 202
[Captures]
user_job_id: jsonpath "$.id"
[Asserts]
header "Location" == "/api/v1/jobs/{{user_job_id}}"
jsonpath "$.status" == "pending"

# op: getJob
GET {{base_url}}/api/v1/jobs/{{user_job_id}}
Authorization: Bearer {{user_token}}
[Options]
retry: 30
retry-interval: 500ms
HTTP 200
[Asserts]
jsonpath "$.status" == "succeeded"

# op: getJob
GET {{base_url}}/api/v1/jobs/{{user_job_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{user_job_id}}"

# op: getJob
GET {{base_url}}/api/v1/jobs/{{newUuid}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 404

# op: getJobResult
GET {{base_url}}/api/v1/jobs/{{newUuid}}/result
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: createProductExport
POST {{base_url}}/api/v1/products/exports
Authorization: Bearer {{admin_token}}
{
  "category_id": "not-a-uuid"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.title" exists
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='category_id')].code" == "invalid_format"

# op: createProductExport
POST {{base_url}}/api/v1/products/exports
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 401

# op: getJob
GET {{base_url}}/api/v1/jobs/{{job_id}}
HTTP 401

# op: getJobResult
GET {{base_url}}/api/v1/jobs/{{job_id}}/result
HTTP 401
