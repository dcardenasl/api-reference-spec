# Audit scenarios (case C10).
# Covers the 2 audit operations: listAuditEntries and getAuditEntry. The admin creates a category and a product,
# edits the product price and deletes it, then reads the three audit entries of the product by entity_id, with the
# before and after values, the actor, the filters, and the 403, 404 and 422 outcomes. The file signs in as the
# initial admin, creates its own data and does not depend on other files. Variables: base_url, admin_email,
# admin_password.

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{admin_email}}",
  "password": "{{admin_password}}"
}
HTTP 200
[Captures]
admin_token: jsonpath "$.access_token"

# op: getCurrentUser
GET {{base_url}}/api/v1/users/me
Authorization: Bearer {{admin_token}}
HTTP 200
[Captures]
admin_id: jsonpath "$.id"

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "aud-{{newUuid}}"
}
HTTP 201
[Captures]
category_id: jsonpath "$.id"
token: jsonpath "$.name" regex "^aud-([0-9a-f]{8})"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "A-{{token}}-1",
  "name": "Audit product {{token}}",
  "price_cents": 100,
  "category_id": "{{category_id}}",
  "stock": 1
}
HTTP 201
[Captures]
product_id: jsonpath "$.id"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{product_id}}
Authorization: Bearer {{admin_token}}
{
  "price_cents": 250
}
HTTP 200
[Asserts]
jsonpath "$.price_cents" == 250

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{product_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{product_id}}&sort=occurred_at
Authorization: Bearer {{admin_token}}
HTTP 200
[Captures]
first_occurred_at: jsonpath "$.data[0].occurred_at"
last_occurred_at: jsonpath "$.data[2].occurred_at"
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.meta.total" == 3
jsonpath "$.data" count == 3
jsonpath "$.data[*].action" includes "create"
jsonpath "$.data[*].action" includes "update"
jsonpath "$.data[*].action" includes "delete"
jsonpath "$.data[*].entity_type" includes "product"
jsonpath "$.data[*].entity_id" includes "{{product_id}}"
jsonpath "$.data[*].actor_id" includes "{{admin_id}}"
jsonpath "$.data[?(@.actor_id!='{{admin_id}}')]" count == 0
jsonpath "$.data[0].occurred_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/
body not contains "password"

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{product_id}}&action=create
Authorization: Bearer {{admin_token}}
HTTP 200
[Captures]
entry_id: jsonpath "$.data[0].id"
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data" count == 1
jsonpath "$.data[0].action" == "create"
jsonpath "$.data[0].entity_type" == "product"
jsonpath "$.data[0].id" matches /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/
jsonpath "$.data[0].changes.before" == null
jsonpath "$.data[0].changes.after" exists

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{product_id}}&action=update
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data" count == 1
jsonpath "$.data[0].action" == "update"
jsonpath "$.data[0].entity_type" == "product"
jsonpath "$.data[0].changes.before.price_cents" == 100
jsonpath "$.data[0].changes.after.price_cents" == 250

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{product_id}}&action=delete
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data" count == 1
jsonpath "$.data[0].action" == "delete"
jsonpath "$.data[0].entity_type" == "product"
jsonpath "$.data[0].changes.before" exists
jsonpath "$.data[0].changes.after" == null

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{product_id}}&actor_id={{admin_id}}&entity_type=product&from={{first_occurred_at}}&to={{last_occurred_at}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 3

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{product_id}}&sort=-occurred_at
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 3
jsonpath "$.data" count == 3

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?from=nofecha
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.title" exists
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='from')].code" includes "invalid_format"

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 401

# op: getAuditEntry
GET {{base_url}}/api/v1/audit-entries/{{entry_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{entry_id}}"
jsonpath "$.action" == "create"
jsonpath "$.entity_type" == "product"
jsonpath "$.entity_id" == "{{product_id}}"
jsonpath "$.actor_id" == "{{admin_id}}"
jsonpath "$.changes.before" == null
body not contains "password"

# op: getAuditEntry
GET {{base_url}}/api/v1/audit-entries/{{newUuid}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 404

# op: getAuditEntry
GET {{base_url}}/api/v1/audit-entries/not-a-uuid
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: getAuditEntry
GET {{base_url}}/api/v1/audit-entries/{{entry_id}}
HTTP 401

# The audit trail is read-only: there is no write route.
POST {{base_url}}/api/v1/audit-entries
Authorization: Bearer {{admin_token}}
{
  "action": "create"
}
HTTP *
[Asserts]
status >= 404

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
{
  "email": "audit-{{newUuid}}@example.test",
  "name": "Audit Member",
  "password": "member-password-001"
}
HTTP 201
[Captures]
member_id: jsonpath "$.id"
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

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries
Authorization: Bearer {{user_token}}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 403

# op: getAuditEntry
GET {{base_url}}/api/v1/audit-entries/{{entry_id}}
Authorization: Bearer {{user_token}}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 403

# Audit entries for a category: create, update and delete a fresh one.
# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "aud2-{{newUuid}}"
}
HTTP 201
[Captures]
category2_id: jsonpath "$.id"

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{category2_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "aud3-{{newUuid}}"
}
HTTP 200

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{category2_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{category2_id}}&action=create
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].action" == "create"
jsonpath "$.data[0].entity_type" == "category"
jsonpath "$.data[0].entity_id" == "{{category2_id}}"

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{category2_id}}&action=update
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].action" == "update"
jsonpath "$.data[0].entity_type" == "category"
jsonpath "$.data[0].entity_id" == "{{category2_id}}"

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{category2_id}}&action=delete
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].action" == "delete"
jsonpath "$.data[0].entity_type" == "category"
jsonpath "$.data[0].entity_id" == "{{category2_id}}"

# Audit entries for a user: update and delete the member created above (its create entry is read here too).
# op: updateUser
PATCH {{base_url}}/api/v1/users/{{member_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "Audit Member Renamed"
}
HTTP 200

# op: deleteUser
DELETE {{base_url}}/api/v1/users/{{member_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{member_id}}&action=create
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].action" == "create"
jsonpath "$.data[0].entity_type" == "user"
jsonpath "$.data[0].entity_id" == "{{member_id}}"
body not contains "password"

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{member_id}}&action=update
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].action" == "update"
jsonpath "$.data[0].entity_type" == "user"
jsonpath "$.data[0].entity_id" == "{{member_id}}"
body not contains "password"

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries?entity_id={{member_id}}&action=delete
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].action" == "delete"
jsonpath "$.data[0].entity_type" == "user"
jsonpath "$.data[0].entity_id" == "{{member_id}}"
body not contains "password"

# An audit entry cannot be edited or removed: there is no PATCH or DELETE route.
PATCH {{base_url}}/api/v1/audit-entries/{{entry_id}}
Authorization: Bearer {{admin_token}}
{
  "action": "delete"
}
HTTP *
[Asserts]
status >= 404

DELETE {{base_url}}/api/v1/audit-entries/{{entry_id}}
Authorization: Bearer {{admin_token}}
HTTP *
[Asserts]
status >= 404
