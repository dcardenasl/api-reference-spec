# ADR 0001: Convenciones comunes del contrato

## Status

Proposed

## Context

Tres implementaciones en frameworks distintos deben ser intercambiables detrás del mismo contrato HTTP. Sin
convenciones fijas en errores, paginación, identificadores y autenticación, cada una divergiría y la comparación
perdería sentido.

## Decision

- Errores como `application/problem+json` (RFC 9457), con `errors[]` por campo en validación (422).
- Paginación por `page` y `per_page`, con `meta` (`page`, `per_page`, `total`, `total_pages`) y `links`.
  Orden con `sort` y búsqueda con `q`.
- Identificadores UUID v4.
- Prefijo `/api/v1` y contrato OpenAPI 3.1 dividido en archivos bajo `openapi/`.
- Auth con access token JWT corto (propuesto 15 minutos) y refresh token opaco con rotación en cada uso (propuesto
  7 días). Reutilizar un refresh ya rotado revoca toda su cadena. Dos roles, `admin` y `user`, en el claim `role`.
- La spec lleva su propio SemVer y cada referencia declara qué versión pasa.

## Consequences

- Cada referencia debe emitir Problem Details aunque su framework traiga otro formato por defecto.
- La paginación por offset es simple de probar, a costa de menor escalabilidad que un cursor.
- Cambiar una convención después de la primera referencia obliga a tocar las tres, por eso se congela al cerrar v0.1.
- Los tiempos de vigencia son configuración: la suite no depende de ellos.
