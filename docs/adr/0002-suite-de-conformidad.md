# ADR 0002: Suite de conformidad con Hurl y Spectral

## Status

Proposed

## Context

La spec solo sirve si cada referencia puede demostrar que la cumple con un comando reproducible, sin atar el
repositorio a ningún lenguaje de las implementaciones.

## Decision

- Los escenarios se escriben en Hurl, un archivo por área, y corren por HTTP contra una `BASE_URL`.
- Spectral valida el OpenAPI con reglas propias del repositorio.
- `conformance/run.sh <BASE_URL>` ejecuta lint y escenarios, falla con código distinto de cero y no requiere datos
  precargados: la suite crea los suyos y recibe el primer admin por variable de entorno.
- La suite no usa mock server con estado.

## Consequences

- Los escenarios son legibles en GitHub y neutrales al stack.
- Hurl expresa bien flujos secuenciales y capturas, pero no hace pruebas basadas en propiedades: casos aleatorios
  quedan fuera.
- Sin una implementación, la suite solo se verifica en sintaxis. La verificación real queda como gate hasta la
  primera referencia (v0.2).
