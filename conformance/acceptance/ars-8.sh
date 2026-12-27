#!/bin/sh
. "$(dirname "$0")/lib.sh"
need_file conformance/hurl/catalogo.hurl
need_marks conformance/hurl/catalogo.hurl createCategory getCategory updateCategory listCategories deleteCategory createProduct listProducts getProduct updateProduct deleteProduct
need_str conformance/hurl/catalogo.hurl 'HTTP 201' 'HTTP 204' 'HTTP 401' 'HTTP 404' 'HTTP 409' 'HTTP 422' required too_long out_of_range invalid_format unknown_reference 'per_page=2' total_pages links.next min_price_cents max_price_cents 'sort=-price_cents' application/problem+json
done_checks
