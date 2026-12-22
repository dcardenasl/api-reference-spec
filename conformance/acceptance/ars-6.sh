#!/bin/sh
. "$(dirname "$0")/lib.sh"
need_file conformance/hurl/auth.hurl
need_marks conformance/hurl/auth.hurl healthCheck login refreshToken logout
need_str conformance/hurl/auth.hurl 'HTTP 200' 'HTTP 204' 'HTTP 400' 'HTTP 401' 'HTTP 422' application/problem+json WWW-Authenticate refresh_token '{{base_url}}/api/v1/' admin_email admin_password
done_checks
