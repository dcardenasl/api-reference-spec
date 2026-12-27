#!/bin/sh
. "$(dirname "$0")/lib.sh"
need_file conformance/hurl/rbac.hurl
need_marks conformance/hurl/rbac.hurl createUser listUsers getUser updateUser deleteUser getCurrentUser updateCurrentUser
need_str conformance/hurl/rbac.hurl 'HTTP 201' 'HTTP 204' 'HTTP 403' 'HTTP 404' 'HTTP 409' 'HTTP 422' too_short invalid_format unknown_field invalid_value out_of_range users/me 'sort=bogus' application/problem+json
done_checks
