#!/bin/sh
. "$(dirname "$0")/lib.sh"
need_file conformance/hurl/auditoria.hurl; need_file conformance/hurl/exportacion.hurl
need_marks conformance/hurl/auditoria.hurl listAuditEntries getAuditEntry
need_marks conformance/hurl/exportacion.hurl createProductExport getJob getJobResult
need_str conformance/hurl/auditoria.hurl 'HTTP 403' 'HTTP 404' invalid_format actor_id entity_id before after application/problem+json
need_str conformance/hurl/exportacion.hurl 'HTTP 202' 'HTTP 401' 'HTTP 404' Location 'retry: 30' succeeded text/csv Content-Disposition 'id,sku,name,description,price_cents,category_id,stock,active,created_at,updated_at'
done_checks
