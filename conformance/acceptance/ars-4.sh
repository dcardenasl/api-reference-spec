#!/bin/sh
. "$(dirname "$0")/lib.sh"
need_ops "openapi/audit.yaml openapi/jobs.yaml" listAuditEntries getAuditEntry createProductExport getJob getJobResult
need_count 5 openapi/audit.yaml openapi/jobs.yaml
need_schemas openapi/audit.yaml AuditEntry AuditChanges AuditEntryList
need_schemas openapi/jobs.yaml Job ProductExportRequest
need_str openapi/jobs.yaml text/csv 'id,sku,name,description,price_cents,category_id,stock,active,created_at,updated_at' Location
need_str openapi/openapi.yaml api/v1/audit-entries api/v1/jobs api/v1/products/exports
need_count 26 openapi/auth.yaml openapi/users.yaml openapi/catalog.yaml openapi/audit.yaml openapi/jobs.yaml
no_nullable
done_checks
