# api-reference-spec: Snapshot

> Actualizado: 2026-12-26 · Lo escribe `cerrar-sesion`; lo lee `abrir-sesion` y `./dcl hoy`.
> Mantenerlo corto: esto no es un registro, es la forma de retomar en frío.

## Dónde quedé

v0.1.0 cerrada documentalmente en `dev` (CHANGELOG, ROADMAP, ARCHIVES y `docs/verification/v0.1.md`). David aprobó la
publicación como repositorio público de `dcardenasl`. Aún no hay commit de release, PR, merge ni tag.

## Próximo paso

Con aprobación de David, cada paso por separado: commit `chore: release v0.1.0` como último de `dev` (skill
`commit-flow`), PR de `dev` a `main` (skill `release`), merge, tag `v0.1.0` sobre `main` y comprobación de `release.yml`.

## Bloqueos

- (ninguno)

## Decisiones pendientes de David

- Aprobar, por separado, el commit de release, el merge a `main` y el tag `v0.1.0`.
- Próxima entrega del roadmap: por decidir.
- Gates `V01-*` (cuatro, edad 0 versiones): cerrarlos con evidencia escrita o aceptarlos como «no verificado». En
  particular `V01-SUITE-REAL`: las tres referencias ya ejecutan la suite en sus repos, pero la salida no está adjunta aquí.
- Cierres con límite de ARS-1, ARS-1-S, ARS-13 y ARS-18: aceptar las sucesoras como cierre o abrir gate.
- Los repositorios de las tres referencias deben existir antes de publicar: el README enlaza a ellos.

## Verificado y no verificado

- Verificado hoy (2026-12-26): `dcl doc-check` («todo en orden», aviso R8 de DCL-REG-5, ajeno a v0.1); `dcl release-check
  v0.1.0 --skip-git` (rc 0); `sh conformance/coverage.sh` (26/26); conformidad 5 de 5 en las tres referencias contra el
  contrato de `a68023e`, sin cambios de `openapi/` ni `conformance/` desde entonces.
- No verificado: los workflows de GitHub Actions (`quality.yml`, `release.yml`) hasta que corran en el PR a `main` y en el
  tag. Spectral (`sh conformance/lint.sh`) no se volvió a ejecutar en este cierre.
- Ver los gates `V01-*` en `TASKS.md`.

## Comandos para retomar

```bash
git branch --show-current
git status --short
python3 .dcl/dcl.py doc-check
```
