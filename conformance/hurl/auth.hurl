# Auth scenarios: health, login, refresh and logout.
# Run: hurl --test --variable base_url=... --variable admin_email=... --variable admin_password=... auth.hurl

# op: healthCheck
GET {{base_url}}/api/v1/health
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.status" == "ok"

# op: login
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
{
  "email": "{{admin_email}}",
  "password": "{{admin_password}}"
}
HTTP 200
[Captures]
access_token: jsonpath "$.access_token"
refresh_token: jsonpath "$.refresh_token"
[Asserts]
jsonpath "$.token_type" == "Bearer"
jsonpath "$.expires_in" >= 1
jsonpath "$.refresh_token" matches /^.{32,}$/

# login 401: wrong password
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
{
  "email": "{{admin_email}}",
  "password": "{{newUuid}}"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.type" == "urn:api-reference:problem:unauthorized"
jsonpath "$.status" == 401
jsonpath "$.title" exists
jsonpath "$.errors" not exists

# login 401: unknown email
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
{
  "email": "{{newUuid}}@example.test",
  "password": "{{newUuid}}"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.type" == "urn:api-reference:problem:unauthorized"
jsonpath "$.status" == 401

# login 400: malformed JSON
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
```
{"email":
```
HTTP 400
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:bad-request"
jsonpath "$.status" == 400

# login 422: missing password
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
{
  "email": "{{admin_email}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='password' && @.code=='required')]" count == 1

# login 422: invalid email format
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
{
  "email": "not-an-email",
  "password": "{{admin_password}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='email' && @.code=='invalid_format')]" count == 1

# login 422: unknown field
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
{
  "email": "{{admin_email}}",
  "password": "{{admin_password}}",
  "extra": true
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='extra' && @.code=='unknown_field')]" count == 1

# op: refreshToken
POST {{base_url}}/api/v1/auth/refresh
Content-Type: application/json
{
  "refresh_token": "{{refresh_token}}"
}
HTTP 200
[Captures]
new_access_token: jsonpath "$.access_token"
new_refresh_token: jsonpath "$.refresh_token"
[Asserts]
jsonpath "$.token_type" == "Bearer"
jsonpath "$.expires_in" >= 1
jsonpath "$.refresh_token" != "{{refresh_token}}"

# refresh 401: the used token cannot be presented again
POST {{base_url}}/api/v1/auth/refresh
Content-Type: application/json
{
  "refresh_token": "{{refresh_token}}"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.type" == "urn:api-reference:problem:unauthorized"
jsonpath "$.status" == 401

# refresh 401: reuse revoked the whole family, so the newest token fails too
POST {{base_url}}/api/v1/auth/refresh
Content-Type: application/json
{
  "refresh_token": "{{new_refresh_token}}"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# refresh 401: unknown token
POST {{base_url}}/api/v1/auth/refresh
Content-Type: application/json
{
  "refresh_token": "{{newUuid}}{{newUuid}}"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.type" == "urn:api-reference:problem:unauthorized"

# refresh 400: malformed JSON
POST {{base_url}}/api/v1/auth/refresh
Content-Type: application/json
```
{"refresh_token":
```
HTTP 400
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:bad-request"
jsonpath "$.status" == 400

# refresh 422: missing refresh_token
POST {{base_url}}/api/v1/auth/refresh
Content-Type: application/json
{}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.errors[?(@.field=='refresh_token' && @.code=='required')]" count == 1

# Fresh session for the logout scenarios
POST {{base_url}}/api/v1/auth/login
Content-Type: application/json
{
  "email": "{{admin_email}}",
  "password": "{{admin_password}}"
}
HTTP 200
[Captures]
session_access_token: jsonpath "$.access_token"
session_refresh_token: jsonpath "$.refresh_token"

# logout 401: no access token
POST {{base_url}}/api/v1/auth/logout
Content-Type: application/json
{
  "refresh_token": "{{session_refresh_token}}"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.type" == "urn:api-reference:problem:unauthorized"
jsonpath "$.status" == 401

# logout 400: malformed JSON
POST {{base_url}}/api/v1/auth/logout
Authorization: Bearer {{session_access_token}}
Content-Type: application/json
```
{"refresh_token":
```
HTTP 400
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:bad-request"
jsonpath "$.status" == 400

# logout 422: missing refresh_token
POST {{base_url}}/api/v1/auth/logout
Authorization: Bearer {{session_access_token}}
Content-Type: application/json
{}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.errors[?(@.field=='refresh_token' && @.code=='required')]" count == 1

# op: logout
POST {{base_url}}/api/v1/auth/logout
Authorization: Bearer {{session_access_token}}
Content-Type: application/json
{
  "refresh_token": "{{session_refresh_token}}"
}
HTTP 204

# logout revoked the family: the refresh token no longer renews
POST {{base_url}}/api/v1/auth/refresh
Content-Type: application/json
{
  "refresh_token": "{{session_refresh_token}}"
}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"

# logout 204: an unknown refresh token succeeds without effect
POST {{base_url}}/api/v1/auth/logout
Authorization: Bearer {{session_access_token}}
Content-Type: application/json
{
  "refresh_token": "{{newUuid}}{{newUuid}}"
}
HTTP 204

# Protected operations without a token: each answers 401 with WWW-Authenticate (one request per operation).

# op: logout
POST {{base_url}}/api/v1/auth/logout
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: listUsers
GET {{base_url}}/api/v1/users
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: createUser
POST {{base_url}}/api/v1/users
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getUser
GET {{base_url}}/api/v1/users/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: updateUser
PATCH {{base_url}}/api/v1/users/{{newUuid}}
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: deleteUser
DELETE {{base_url}}/api/v1/users/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getCurrentUser
GET {{base_url}}/api/v1/users/me
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: updateCurrentUser
PATCH {{base_url}}/api/v1/users/me
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: listCategories
GET {{base_url}}/api/v1/categories
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: createCategory
POST {{base_url}}/api/v1/categories
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getCategory
GET {{base_url}}/api/v1/categories/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{newUuid}}
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: listProducts
GET {{base_url}}/api/v1/products
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: createProduct
POST {{base_url}}/api/v1/products
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getProduct
GET {{base_url}}/api/v1/products/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{newUuid}}
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: createProductExport
POST {{base_url}}/api/v1/products/exports
Content-Type: application/json
{}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getJob
GET {{base_url}}/api/v1/jobs/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getJobResult
GET {{base_url}}/api/v1/jobs/{{newUuid}}/result
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: listAuditEntries
GET {{base_url}}/api/v1/audit-entries
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getAuditEntry
GET {{base_url}}/api/v1/audit-entries/{{newUuid}}
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401
