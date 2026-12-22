#!/bin/sh
. "$(dirname "$0")/lib.sh"
need_file .spectral.yaml; need_str .spectral.yaml 'spectral:oas'
need_file openapi/openapi.yaml; need_str openapi/openapi.yaml 'openapi: 3.1.0' 'contact:' 'servers:' 'bearerAuth'
need_ops "openapi/auth.yaml openapi/users.yaml" healthCheck login refreshToken logout listUsers createUser getUser updateUser deleteUser getCurrentUser updateCurrentUser
need_count 11 openapi/auth.yaml openapi/users.yaml
need_schemas openapi/common.yaml Problem ValidationProblem FieldError PaginationMeta PaginationLinks Uuid Timestamp
need_str openapi/common.yaml bearerAuth application/problem+json WWW-Authenticate
need_schemas openapi/auth.yaml LoginRequest RefreshRequest LogoutRequest TokenPair
need_schemas openapi/users.yaml User UserCreate UserUpdate UserSelfUpdate UserList
need_str openapi/auth.yaml api/v1/health api/v1/auth/login api/v1/auth/refresh api/v1/auth/logout
need_str openapi/users.yaml api/v1/users/me 'api/v1/users/{id}'
need_str openapi/users.yaml 'additionalProperties: false'
no_nullable
done_checks
