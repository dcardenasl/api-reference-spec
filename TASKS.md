# api-reference-spec: Tareas

Contiene las colas activas y las colas preparadas para versiones planificadas. Lo completado vive en [ARCHIVES.md](ARCHIVES.md).
Reglas en el [protocolo de trabajo](docs/protocols/protocolo-trabajo.md).

## Siguiente paso

v0.1.0 cerrada en `dev` (CHANGELOG, ROADMAP, ARCHIVES y [verificación](docs/verification/v0.1.md)). Pendiente, cada
paso con aprobación de David: commit `chore: release v0.1.0` como último de `dev`, PR de `dev` a `main`, merge, tag
`v0.1.0` sobre `main` y comprobación de `release.yml`. Después, David decide la próxima entrega.

## Cola activa

Vacía. La cola de v0.1 está archivada en [ARCHIVES.md](ARCHIVES.md).

### v0.2: comparativa de las tres referencias

- [ ] **ARS-21: Métricas estáticas por script.** Carril S. Plan: docs/plan/2026-12-27-v0.2-implementacion.md. Archivos: `benchmarks/metrics.sh`, `conformance/acceptance/ars-21.sh`. Aceptación: (1) benchmarks/metrics.sh reads the three repositories from REPOS_DIR and writes application and test lines, test count, direct dependencies and quality gates; two runs give identical output. Pruebas: `sh conformance/acceptance/ars-21.sh`. → `feat(benchmarks): add static code metrics [ARS-21]`
- [ ] **ARS-22: Medir las tres referencias en sus tags.** Carril M. Depende de: ARS-20. Requiere las tres apps publicadas con imagen. Archivos: `benchmarks/results/`, `benchmarks/`, `docs/verification/v0.2/`, `conformance/acceptance/ars-22.sh`. Aceptación: (1) There are five accepted runs per app and scenario, plus image size, cold start, memory and export duration, each with published tag, SHA, versions, hardware and spread. Pruebas: `sh conformance/acceptance/ars-22.sh`. (2) The conformance output of each app, inside its image, is attached under docs/verification/v0.2/ with exit code 0. Pruebas: `sh conformance/acceptance/ars-22.sh`. → `test(benchmarks): record the measurements of the three references [ARS-22]`
- [ ] **ARS-23: Comparativa publicada.** Carril M. Depende de: ARS-21, ARS-22. Archivos: `docs/comparison.md`, `benchmarks/report.sh`, `README.md`, `conformance/acceptance/ars-23.sh`. Aceptación: (1) docs/comparison.md in English compares the three by layer with a link to each ADR or file, and the README links it; it declares the limits of the measurement and names no winner. Pruebas: `sh conformance/acceptance/ars-23.sh`. (2) Its metric and benchmark tables are produced by benchmarks/report.sh from the result files and match them exactly. Pruebas: `sh conformance/acceptance/ars-23.sh`. → `docs: add the comparison of the three references [ARS-23]`
- [ ] **ARS-19: Reglas pendientes del contrato y sus escenarios.** Carril M. Plan: docs/plan/2026-12-27-v0.2-implementacion.md. Archivos: `docs/dominio.md`, `openapi/`, `conformance/`, `CHANGELOG.md`. Aceptación: (1) The domain doc and openapi say only names are trimmed, not description or sku; a hurl scenario checks it. Pruebas: `sh conformance/acceptance/ars-19.sh`. (2) Body category_id: non-UUID is invalid_format, unknown is unknown_reference; on create absent, null or empty is required; hurl checks each. Pruebas: `sh conformance/acceptance/ars-19.sh`. (3) q takes at most 200 characters, else 422 too_long; docs, openapi and hurl scenarios at 200 and 201 agree. Pruebas: `sh conformance/acceptance/ars-19.sh`. (4) Unknown refresh is 401, malformed login email is invalid_format, WWW-Authenticate is exactly Bearer: written and checked. Pruebas: `sh conformance/acceptance/ars-19.sh`. (5) The CHANGELOG records the new rules. Pruebas: `sh conformance/acceptance/ars-19.sh`. → `feat(contract): fix the open rules of the contract [ARS-19]`
- [ ] **ARS-20: Arnés de medición con k6.** Carril M. Depende de: ARS-19. Plan: docs/plan/2026-12-27-v0.2-implementacion.md; ADR 0003. Archivos: `benchmarks/`, `conformance/acceptance/ars-20.sh`. Aceptación: (1) benchmarks/run.sh APP SCENARIO applies the ADR 0003 limits and pool size and reseeds before each scenario. Pruebas: `sh conformance/acceptance/ars-20.sh`. (2) It covers health, product list, product creation and login with warm-up, five runs and rotating order. Pruebas: `sh conformance/acceptance/ars-20.sh`. (3) Each call writes a JSON result with SHA, versions and hardware, and ends within 10 minutes. Pruebas: `sh conformance/acceptance/ars-20.sh`. (4) A self-test without Docker shows that HTTP errors reject a run and a variation above 15% marks it inconclusive. Pruebas: `sh conformance/acceptance/ars-20.sh`. → `feat(benchmarks): add the k6 harness [ARS-20]`

## Versiones planificadas

Las versiones aprobadas cuyo plan está listo pueden tener una cola preparada aquí. No es ejecutable hasta que David apruebe iniciar la versión y se cumplan sus dependencias.

<!-- Formato de una cola:

### v0.1: <entrega>

Plan: docs/plan/<fecha>-v0.1-implementacion.md · ADR: docs/adr/0001-<tema>.md · Roadmap: ROADMAP.md

- [ ] **ABC-1: Título corto.** Depende de: nada. Casos: C1, C2. Archivos: src/...
      → feat(scope): subject in english
-->

## Gates externos abiertos

Verificaciones que no se pudieron ejecutar. Se cierran solo con evidencia escrita.
Revisión en cada release con `dcl gate-report`.

- [ ] **V01-SUITE-REAL: Ejecutar la suite contra una implementación.** **Pendiente, sin evidencia:** las tres referencias
  ejecutan la suite en sus repositorios, pero esta spec no tiene aún la salida adjunta.
  Se cierra cuando una referencia pase `sh conformance/run.sh <BASE_URL>` con código 0 y la salida se adjunte en `docs/verification/`.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.
- [ ] **V01-ANEXO-ACLARAR: Puntos que el Anexo A no fija.** **Pendiente, sin evidencia:** ruta de health, refresh
  desconocido, email mal formado en login, máximo de `q` y `WWW-Authenticate` comparado de forma exacta. Se cierra con
  la decisión de David antes de v0.2.
  Tipo: verificacion. Dueño: David. Abierto: v0.1.
- [ ] **V01-COBERTURA: Reglas del Anexo A sin escenario.** **Pendiente, sin evidencia:** observaciones O-5 y O-6 del
  informe de v0.1. Se cierra con escenarios ejecutados contra v0.2 o con su paso a la Reserva por decisión de David.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.
- [ ] **V01-SCRIPTS: Diferencias de los scripts con la guía del plan.** **Pendiente, sin evidencia:** espera de salud de
  `run.sh`, contraseña en la línea de comandos, `HURL_BIN` y `lint.sh --self-test` (O-7 a O-9 del informe). Se cierra con
  los cambios o con la enmienda del plan.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.

<!-- Formato de un gate:

- [ ] **V01-VERIFY: Qué falta verificar.** **Pendiente, sin evidencia:** motivo y cómo se cerrará.
-->
