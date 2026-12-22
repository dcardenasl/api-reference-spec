# api-reference-spec: Snapshot

> Actualizado: 2026-12-22 · Lo escribe `cerrar-sesion`; lo lee `abrir-sesion` y `./dcl hoy`.
> Mantenerlo corto: esto no es un registro, es la forma de retomar en frío.

## Dónde quedé

v0.1 integrada y verificada en `dev` (`docs/verification/v0.1.md`, 16 de 16 casos). Sin publicar: no hay remoto y `main`
solo tiene el arranque del kit.

## Próximo paso

Decidir con David la publicación de v0.1 (skill `release`, repo en GitHub). Después, v0.2: referencia en Spring Boot.

## Bloqueos

- (ninguno)

## Decisiones pendientes de David

- Publicar v0.1 y crear el repositorio remoto. Los cuatro gates y las notas de `TASKS.md` están en el árbol sin
  commitear: los commitea `dcl cierre-version` al publicar (ADR 0025).
- Puntos del gate `V01-ANEXO-ACLARAR`, antes de v0.2.

## Verificado y no verificado

- Verificado: lint del contrato, cobertura 26/26, formato de los escenarios y códigos de salida de `run.sh` con stubs.
- No verificado: ningún escenario se ha ejecutado contra una API (`V01-SUITE-REAL`). Ver los gates en `TASKS.md`.

## Comandos para retomar

```bash
git branch --show-current
git status --short
python3 .dcl/dcl.py doc-check
```
