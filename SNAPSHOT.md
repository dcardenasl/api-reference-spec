# api-reference-spec: Snapshot

> Actualizado: 2026-12-27 · Lo escribe `cerrar-sesion`; lo lee `abrir-sesion` y `./dcl hoy`.
> Mantenerlo corto: esto no es un registro, es la forma de retomar en frío.

## Dónde quedé

v0.2.0 verificada y aprobada para publicar: comparativa en `docs/comparison.md`, medición en `benchmarks/`.

## Próximo paso

David decide la próxima entrega.

## Bloqueos

- (ninguno)

## Decisiones pendientes de David

- Próxima entrega del roadmap.
- Gates `V01-COBERTURA` y `V01-SCRIPTS`.

## Verificado y no verificado

- Ver [docs/verification/v0.2.md](docs/verification/v0.2.md).
- No verificado hasta que corran: los workflows de GitHub Actions en el PR a `main` y en el tag.

## Comandos para retomar

```bash
git branch --show-current
git status --short
python3 .dcl/dcl.py doc-check
```
