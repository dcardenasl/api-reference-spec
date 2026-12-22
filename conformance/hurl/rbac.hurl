# RBAC and user management scenarios (cases C5 and C16).
# Covers the 7 users operations: createUser, listUsers, getUser, updateUser, deleteUser, getCurrentUser and
# updateCurrentUser, with the 201, 204, 403, 404, 409 and 422 outcomes, the field error codes, the admin
# self-protection rules and users/me. The file signs in as the initial admin, creates its own data and does not
# depend on other files. Variables: base_url, admin_email, admin_password.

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
[Asserts]
jsonpath "$.role" == "admin"
jsonpath "$.active" == true
jsonpath "$.password" not exists

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
{
  "email": "rbac-{{newUuid}}@example.test",
  "name": "Rbac Member",
  "password": "member-password-001"
}
HTTP 201
[Captures]
user_id: jsonpath "$.id"
user_email: jsonpath "$.email"
suffix: jsonpath "$.email" regex "^rbac-(.*)@"
[Asserts]
header "Location" == "/api/v1/users/{{user_id}}"
jsonpath "$.id" matches /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/
jsonpath "$.role" == "user"
jsonpath "$.active" == true
jsonpath "$.name" == "Rbac Member"
jsonpath "$.created_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/
jsonpath "$.updated_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/
jsonpath "$.password" not exists

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
{
  "email": "RBAC-{{suffix}}@example.test",
  "name": "Duplicate Email",
  "password": "member-password-001"
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 409

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
{
  "email": "rbac-short-{{newUuid}}@example.test",
  "name": "Short Password",
  "password": "short"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.title" exists
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='password')].code" includes "too_short"

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
{
  "email": "not-an-email",
  "name": "Bad Email",
  "password": "member-password-001"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='email')].code" includes "invalid_format"

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
{
  "email": "rbac-extra-{{newUuid}}@example.test",
  "name": "Extra Field",
  "password": "member-password-001",
  "nickname": "extra"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='nickname')].code" includes "unknown_field"

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{user_email}}",
  "password": "member-password-001"
}
HTTP 200
[Captures]
user_token: jsonpath "$.access_token"

# op: listUsers
GET {{base_url}}/api/v1/users
Authorization: Bearer {{user_token}}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 403

# op: createUser
POST {{base_url}}/api/v1/users
Authorization: Bearer {{user_token}}
{
  "email": "rbac-denied-{{newUuid}}@example.test",
  "name": "Denied",
  "password": "member-password-001"
}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 403

# op: getUser
GET {{base_url}}/api/v1/users/{{admin_id}}
Authorization: Bearer {{user_token}}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 403

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{user_token}}
{
  "role": "admin"
}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 403

# op: deleteUser
DELETE {{base_url}}/api/v1/users/{{admin_id}}
Authorization: Bearer {{user_token}}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 403

# A user also gets 403 on the audit log.
GET {{base_url}}/api/v1/audit-entries
Authorization: Bearer {{user_token}}
HTTP 403
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 403

# op: listUsers
GET {{base_url}}/api/v1/users
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" exists
jsonpath "$.status" == 401

# op: listUsers
GET {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
[QueryStringParams]
q: {{user_email}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data" count == 1
jsonpath "$.data[0].id" == "{{user_id}}"
jsonpath "$.links.self" exists

# op: listUsers
GET {{base_url}}/api/v1/users
Authorization: Bearer {{admin_token}}
[QueryStringParams]
q: {{user_email}}
role: user
active: true
sort: -email
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].role" == "user"

# op: listUsers
GET {{base_url}}/api/v1/users?sort=bogus
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='sort')].code" includes "invalid_value"

# op: listUsers
GET {{base_url}}/api/v1/users?per_page=0
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='per_page')].code" includes "out_of_range"

# op: getUser
GET {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{user_id}}"
jsonpath "$.email" == "{{user_email}}"
jsonpath "$.role" == "user"

# op: getUser
GET {{base_url}}/api/v1/users/not-a-uuid
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 404

# op: getUser
GET {{base_url}}/api/v1/users/{{newUuid}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "Rbac Member Renamed",
  "role": "admin"
}
HTTP 200
[Asserts]
jsonpath "$.name" == "Rbac Member Renamed"
jsonpath "$.role" == "admin"

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
{
  "role": "user"
}
HTTP 200
[Asserts]
jsonpath "$.role" == "user"

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
{}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='body')]" exists

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
{
  "email": "not-an-email"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='email')].code" includes "invalid_format"

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{admin_id}}
Authorization: Bearer {{admin_token}}
{
  "email": "{{user_email}}"
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 409

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{newUuid}}
Authorization: Bearer {{admin_token}}
{
  "name": "Nobody"
}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
{
  "active": false
}
HTTP 200
[Asserts]
jsonpath "$.active" == false

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{user_email}}",
  "password": "member-password-001"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 401

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
{
  "active": true
}
HTTP 200
[Asserts]
jsonpath "$.active" == true

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{admin_id}}
Authorization: Bearer {{admin_token}}
{
  "role": "user"
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 409

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{admin_id}}
Authorization: Bearer {{admin_token}}
{
  "active": false
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 409

# op: deleteUser
DELETE {{base_url}}/api/v1/users/{{admin_id}}
Authorization: Bearer {{admin_token}}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 409

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{user_email}}",
  "password": "member-password-001"
}
HTTP 200
[Captures]
user_token: jsonpath "$.access_token"

# op: getCurrentUser
GET {{base_url}}/api/v1/users/me
Authorization: Bearer {{user_token}}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{user_id}}"
jsonpath "$.email" == "{{user_email}}"
jsonpath "$.role" == "user"
jsonpath "$.password" not exists

# op: getCurrentUser
GET {{base_url}}/api/v1/users/me
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" exists
jsonpath "$.status" == 401

# op: updateCurrentUser
PATCH {{base_url}}/api/v1/users/me
Authorization: Bearer {{user_token}}
{
  "name": "Rbac Self Renamed"
}
HTTP 200
[Asserts]
jsonpath "$.name" == "Rbac Self Renamed"
jsonpath "$.id" == "{{user_id}}"

# op: updateCurrentUser
PATCH {{base_url}}/api/v1/users/me
Authorization: Bearer {{user_token}}
{
  "current_password": "wrong-password-999",
  "new_password": "another-long-passphrase"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='current_password')].code" includes "invalid_value"

# op: updateCurrentUser
PATCH {{base_url}}/api/v1/users/me
Authorization: Bearer {{user_token}}
{
  "role": "admin"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='role')].code" includes "unknown_field"

# op: updateCurrentUser
PATCH {{base_url}}/api/v1/users/me
Authorization: Bearer {{user_token}}
{}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='body')]" exists

# op: updateCurrentUser
PATCH {{base_url}}/api/v1/users/me
Authorization: Bearer {{user_token}}
{
  "current_password": "member-password-001",
  "new_password": "another-long-passphrase"
}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{user_id}}"

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{user_email}}",
  "password": "another-long-passphrase"
}
HTTP 200

# op: deleteUser
DELETE {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteUser
DELETE {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404
