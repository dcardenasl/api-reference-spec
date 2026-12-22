#!/bin/sh
. "$(dirname "$0")/lib.sh"
need_ops openapi/catalog.yaml listCategories createCategory getCategory updateCategory deleteCategory listProducts createProduct getProduct updateProduct deleteProduct
need_count 10 openapi/catalog.yaml
need_schemas openapi/catalog.yaml Category CategoryCreate CategoryUpdate CategoryList Product ProductCreate ProductUpdate ProductList
for p in q sort category_id active min_price_cents max_price_cents; do grep -Eq "name: $p\$" openapi/catalog.yaml || fail "listProducts parameter missing: $p"; done
need_str openapi/catalog.yaml 'default: -created_at' 'default: name' Location price_cents 'type: integer' '409' 'additionalProperties: false'
need_str openapi/openapi.yaml api/v1/products api/v1/categories
no_nullable
done_checks
