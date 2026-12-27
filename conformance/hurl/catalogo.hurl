# Catalog scenarios (cases C6, C7, C8 and C9).
# Covers the 10 category and product operations: createCategory, listCategories, getCategory, updateCategory,
# deleteCategory, createProduct, listProducts, getProduct, updateProduct and deleteProduct, with pagination, filters,
# sort, and the 201, 204, 401, 404, 409 and 422 outcomes with the field error codes required, too_long, out_of_range,
# invalid_format and unknown_reference. The file signs in as the initial admin, creates its own data and does not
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

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "cat-{{newUuid}}",
  "description": "Catalog scenario category."
}
HTTP 201
[Captures]
category_id: jsonpath "$.id"
category_name: jsonpath "$.name"
token: jsonpath "$.name" regex "^cat-([0-9a-f]{8})"
[Asserts]
header "Location" == "/api/v1/categories/{{category_id}}"
jsonpath "$.id" matches /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/
jsonpath "$.description" == "Catalog scenario category."
jsonpath "$.created_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/
jsonpath "$.updated_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "description": "No name"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.title" exists
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='name')].code" == "required"

# A text value with U+0000 cannot be stored: it is a validation failure, never a server error.
# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "cat-\u0000-nul"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.errors[?(@.field=='name')].code" == "invalid_format"

# op: listCategories
GET {{base_url}}/api/v1/categories?q=a%00b
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.errors[?(@.field=='q')].code" == "invalid_format"

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "012345678901234567890123456789012345678901234567890123456789012345678901234567890"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='name')].code" == "too_long"

# op: createCategory
POST {{base_url}}/api/v1/categories
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getCategory
GET {{base_url}}/api/v1/categories/{{category_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{category_id}}"
jsonpath "$.name" == "{{category_name}}"

# op: getCategory
GET {{base_url}}/api/v1/categories/{{newUuid}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 404

# op: getCategory
GET {{base_url}}/api/v1/categories/not-a-uuid
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{category_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "cat-{{token}}-a",
  "description": null
}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{category_id}}"
jsonpath "$.name" == "cat-{{token}}-a"
jsonpath "$.description" == null

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "CAT-{{token}}-A"
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 409

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{category_id}}
Authorization: Bearer {{admin_token}}
{}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='body')].code" == "required"

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{newUuid}}
Authorization: Bearer {{admin_token}}
{
  "name": "cat-{{token}}-missing"
}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "cat-{{token}}-b"
}
HTTP 201
[Captures]
category_b_id: jsonpath "$.id"

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{category_b_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "CAT-{{token}}-A"
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 409

# op: listCategories
GET {{base_url}}/api/v1/categories?q={{token}}&sort=-name
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 2
jsonpath "$.data" count == 2
jsonpath "$.data[0].name" == "cat-{{token}}-b"
jsonpath "$.data[1].name" == "cat-{{token}}-a"
jsonpath "$.links.self" exists

# op: listCategories
GET {{base_url}}/api/v1/categories?q={{token}}&sort=name&per_page=1
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 2
jsonpath "$.meta.total_pages" == 2
jsonpath "$.data" count == 1
jsonpath "$.data[0].name" == "cat-{{token}}-a"
jsonpath "$.links.next" != null

# Names are measured and stored after trimming whitespace.
# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "  trim-{{newUuid}}  "
}
HTTP 201
[Captures]
trim_category_id: jsonpath "$.id"
trim_category_name: jsonpath "$.name"
[Asserts]
jsonpath "$.name" matches /^trim-[0-9a-f-]{36}$/

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "  {{trim_category_name}}  "
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 409

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{trim_category_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "  {{trim_category_name}}-u  "
}
HTTP 200
[Asserts]
jsonpath "$.name" == "{{trim_category_name}}-u"

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "   "
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='name')].code" exists

# op: updateCategory
PATCH {{base_url}}/api/v1/categories/{{trim_category_id}}
Authorization: Bearer {{admin_token}}
{
  "name": " \t "
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.errors[?(@.field=='name')].code" exists

# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{admin_token}}
{
  "name": "  {{newUuid}}bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb  "
}
HTTP 201
[Captures]
trim_max_category_id: jsonpath "$.id"
[Asserts]
jsonpath "$.name" matches /^[0-9a-f-]{36}b{44}$/

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "T-{{newUuid}}",
  "name": "  Trimmed product  ",
  "price_cents": 100,
  "category_id": "{{trim_category_id}}"
}
HTTP 201
[Captures]
trim_product_id: jsonpath "$.id"
[Asserts]
jsonpath "$.name" == "Trimmed product"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{trim_product_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "  Trimmed product v2  "
}
HTTP 200
[Asserts]
jsonpath "$.name" == "Trimmed product v2"

# op: getProduct
GET {{base_url}}/api/v1/products/{{trim_product_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.name" == "Trimmed product v2"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "T-{{newUuid}}",
  "name": "   ",
  "price_cents": 100,
  "category_id": "{{trim_category_id}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.errors[?(@.field=='name')].code" exists

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{trim_product_id}}
Authorization: Bearer {{admin_token}}
{
  "name": "   "
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='name')].code" exists

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "T-{{newUuid}}",
  "name": "  {{newUuid}}pppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppp  ",
  "price_cents": 100,
  "category_id": "{{trim_category_id}}"
}
HTTP 201
[Captures]
trim_max_product_id: jsonpath "$.id"
[Asserts]
jsonpath "$.name" matches /^[0-9a-f-]{36}p{84}$/

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{trim_product_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{trim_max_product_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{trim_category_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{trim_max_category_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: listCategories
GET {{base_url}}/api/v1/categories?per_page=0
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='per_page')].code" == "out_of_range"

# op: listCategories
GET {{base_url}}/api/v1/categories
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 401

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "S-{{token}}-1",
  "name": "P-{{token}}-1",
  "description": "First product.",
  "price_cents": 100,
  "category_id": "{{category_id}}",
  "stock": 5
}
HTTP 201
[Captures]
product1_id: jsonpath "$.id"
[Asserts]
header "Location" == "/api/v1/products/{{product1_id}}"
jsonpath "$.sku" == "S-{{token}}-1"
jsonpath "$.price_cents" == 100
jsonpath "$.category_id" == "{{category_id}}"
jsonpath "$.stock" == 5
jsonpath "$.active" == true
jsonpath "$.created_at" matches /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "S-{{token}}-2",
  "name": "P-{{token}}-2",
  "price_cents": 200,
  "category_id": "{{category_id}}"
}
HTTP 201
[Captures]
product2_id: jsonpath "$.id"
[Asserts]
jsonpath "$.stock" == 0
jsonpath "$.active" == true
jsonpath "$.description" == null

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "S-{{token}}-3",
  "name": "P-{{token}}-3",
  "price_cents": 300,
  "category_id": "{{category_id}}"
}
HTTP 201
[Captures]
product3_id: jsonpath "$.id"
[Asserts]
jsonpath "$.price_cents" == 300

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "s-{{token}}-1",
  "name": "Duplicate sku",
  "price_cents": 100,
  "category_id": "{{category_id}}"
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 409

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "S-{{token}}-neg",
  "name": "Negative price",
  "price_cents": -1,
  "category_id": "{{category_id}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='price_cents')].code" == "out_of_range"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "S-{{token}}-str",
  "name": "String price",
  "price_cents": "100",
  "category_id": "{{category_id}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='price_cents')].code" == "invalid_format"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "S-{{token}}-ref",
  "name": "Unknown category",
  "price_cents": 100,
  "category_id": "{{newUuid}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='category_id')].code" == "unknown_reference"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "S {{token}} space",
  "name": "Sku with spaces",
  "price_cents": 100,
  "category_id": "{{category_id}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='sku')].code" == "invalid_format"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "name": "Missing fields"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='sku')].code" == "required"
jsonpath "$.errors[?(@.field=='price_cents')].code" == "required"
jsonpath "$.errors[?(@.field=='category_id')].code" == "required"

# Only names are trimmed: description is stored as sent and a sku with surrounding spaces is not a valid sku.
# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "pad-{{newUuid}}",
  "name": "  Padded name  ",
  "description": "  padded description  ",
  "price_cents": 100,
  "category_id": "{{category_id}}"
}
HTTP 201
[Captures]
pad_product_id: jsonpath "$.id"
[Asserts]
jsonpath "$.name" == "Padded name"
jsonpath "$.description" == "  padded description  "

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{pad_product_id}}
Authorization: Bearer {{admin_token}}
{
  "description": "  second description  "
}
HTTP 200
[Asserts]
jsonpath "$.description" == "  second description  "

# op: getProduct
GET {{base_url}}/api/v1/products/{{pad_product_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.description" == "  second description  "

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": " pad-{{newUuid}} ",
  "name": "Padded sku",
  "price_cents": 100,
  "category_id": "{{category_id}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='sku')].code" == "invalid_format"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{pad_product_id}}
Authorization: Bearer {{admin_token}}
{
  "sku": " pad-{{newUuid}} "
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='sku')].code" == "invalid_format"

# Body category_id: a value that is not a UUID is invalid_format, an unknown UUID is unknown_reference, and on
# creation an absent, null or empty value is required.
# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "cid-{{newUuid}}",
  "name": "Bad category id",
  "price_cents": 100,
  "category_id": "not-a-uuid"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='category_id')].code" == "invalid_format"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "cid-{{newUuid}}",
  "name": "Null category id",
  "price_cents": 100,
  "category_id": null
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='category_id')].code" == "required"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{admin_token}}
{
  "sku": "cid-{{newUuid}}",
  "name": "Empty category id",
  "price_cents": 100,
  "category_id": ""
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='category_id')].code" == "required"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{pad_product_id}}
Authorization: Bearer {{admin_token}}
{
  "category_id": "not-a-uuid"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='category_id')].code" == "invalid_format"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{pad_product_id}}
Authorization: Bearer {{admin_token}}
{
  "category_id": "{{newUuid}}"
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.errors[?(@.field=='category_id')].code" == "unknown_reference"

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{pad_product_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# q takes at most 200 characters: 200 is accepted, 201 is a 422 too_long (categories, products and users).
# op: listCategories
GET {{base_url}}/api/v1/categories?q=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
Authorization: Bearer {{admin_token}}
HTTP 200

# op: listCategories
GET {{base_url}}/api/v1/categories?q=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='q')].code" == "too_long"

# op: listProducts
GET {{base_url}}/api/v1/products?q=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
Authorization: Bearer {{admin_token}}
HTTP 200

# op: listProducts
GET {{base_url}}/api/v1/products?q=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='q')].code" == "too_long"

# op: listUsers
GET {{base_url}}/api/v1/users?q=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
Authorization: Bearer {{admin_token}}
HTTP 200

# op: listUsers
GET {{base_url}}/api/v1/users?q=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='q')].code" == "too_long"

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 3
jsonpath "$.meta.page" == 1
jsonpath "$.data" count == 3
jsonpath "$.links.self" exists
jsonpath "$.links.first" exists
jsonpath "$.links.last" exists

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}&per_page=2&sort=price_cents
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.page" == 1
jsonpath "$.meta.per_page" == 2
jsonpath "$.meta.total" == 3
jsonpath "$.meta.total_pages" == 2
jsonpath "$.data" count == 2
jsonpath "$.links.next" != null
jsonpath "$.links.prev" == null

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}&per_page=2&page=2&sort=price_cents
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.page" == 2
jsonpath "$.data" count == 1
jsonpath "$.data[0].price_cents" == 300
jsonpath "$.links.next" == null
jsonpath "$.links.prev" != null

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}&per_page=2&page=3
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.data" count == 0
jsonpath "$.meta.total" == 3

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}&min_price_cents=200
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 2
jsonpath "$.data" count == 2

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}&max_price_cents=200
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 2
jsonpath "$.data" count == 2

# op: listProducts
GET {{base_url}}/api/v1/products?category_id={{category_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 3
jsonpath "$.data" count == 3

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}&active=false
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 0
jsonpath "$.data" count == 0

# op: listProducts
GET {{base_url}}/api/v1/products?q={{token}}&sort=-price_cents
Authorization: Bearer {{admin_token}}
HTTP 200
[Asserts]
jsonpath "$.data[0].price_cents" == 300
jsonpath "$.data[2].price_cents" == 100

# op: listProducts
GET {{base_url}}/api/v1/products?sort=bogus
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='sort')].code" == "invalid_value"

# op: listProducts
GET {{base_url}}/api/v1/products?category_id=not-a-uuid
Authorization: Bearer {{admin_token}}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='category_id')].code" == "invalid_format"

# op: listProducts
GET {{base_url}}/api/v1/products
HTTP 401
[Asserts]
header "Content-Type" contains "application/problem+json"
header "WWW-Authenticate" == "Bearer"
jsonpath "$.status" == 401

# op: getProduct
GET {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
HTTP 200
[Captures]
product1_created_at: jsonpath "$.created_at"
product1_updated_at: jsonpath "$.updated_at"
[Asserts]
jsonpath "$.id" == "{{product1_id}}"
jsonpath "$.sku" == "S-{{token}}-1"
jsonpath "$.description" == "First product."

# op: getProduct
GET {{base_url}}/api/v1/products/{{newUuid}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 404

# op: getProduct
GET {{base_url}}/api/v1/products/not-a-uuid
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" exists
jsonpath "$.title" exists
jsonpath "$.status" == 404

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
[Options]
delay: 1100ms
{
  "price_cents": 150,
  "description": null
}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{product1_id}}"
jsonpath "$.price_cents" == 150
jsonpath "$.description" == null
jsonpath "$.created_at" == "{{product1_created_at}}"
jsonpath "$.updated_at" != "{{product1_updated_at}}"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
{}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.type" == "urn:api-reference:problem:validation-error"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='body')].code" == "required"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
{
  "sku": "S-{{token}}-2"
}
HTTP 409
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 409

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
{
  "price_cents": -5
}
HTTP 422
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 422
jsonpath "$.errors[?(@.field=='price_cents')].code" == "out_of_range"

# op: updateProduct
PATCH {{base_url}}/api/v1/products/{{newUuid}}
Authorization: Bearer {{admin_token}}
{
  "price_cents": 10
}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: getProduct
GET {{base_url}}/api/v1/products/{{product1_id}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{category_id}}
Authorization: Bearer {{admin_token}}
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
  "email": "catalog-{{newUuid}}@example.test",
  "name": "Catalog Member",
  "password": "member-password-001"
}
HTTP 201
[Captures]
user_id: jsonpath "$.id"
user_email: jsonpath "$.email"
[Asserts]
jsonpath "$.role" == "user"

# op: login
POST {{base_url}}/api/v1/auth/login
{
  "email": "{{user_email}}",
  "password": "member-password-001"
}
HTTP 200
[Captures]
user_token: jsonpath "$.access_token"

# A normal user can read and write the catalog.
# op: createCategory
POST {{base_url}}/api/v1/categories
Authorization: Bearer {{user_token}}
{
  "name": "cat-{{token}}-user"
}
HTTP 201
[Captures]
user_category_id: jsonpath "$.id"

# op: createProduct
POST {{base_url}}/api/v1/products
Authorization: Bearer {{user_token}}
{
  "sku": "S-{{token}}-user",
  "name": "P-{{token}}-user",
  "price_cents": 400,
  "category_id": "{{user_category_id}}"
}
HTTP 201
[Captures]
user_product_id: jsonpath "$.id"

# op: listProducts
GET {{base_url}}/api/v1/products?category_id={{user_category_id}}
Authorization: Bearer {{user_token}}
HTTP 200
[Asserts]
jsonpath "$.meta.total" == 1
jsonpath "$.data[0].id" == "{{user_product_id}}"

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{user_product_id}}
Authorization: Bearer {{user_token}}
HTTP 204

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{user_category_id}}
Authorization: Bearer {{user_token}}
HTTP 204

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{product2_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteProduct
DELETE {{base_url}}/api/v1/products/{{product3_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{category_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{category_id}}
Authorization: Bearer {{admin_token}}
HTTP 404
[Asserts]
header "Content-Type" contains "application/problem+json"
jsonpath "$.status" == 404

# op: deleteCategory
DELETE {{base_url}}/api/v1/categories/{{category_b_id}}
Authorization: Bearer {{admin_token}}
HTTP 204

# op: deleteUser
DELETE {{base_url}}/api/v1/users/{{user_id}}
Authorization: Bearer {{admin_token}}
HTTP 204
