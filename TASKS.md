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

- [~] **ARS-20: Arnés de medición con k6.** Carril M. Depende de: ARS-19. Plan: docs/plan/2026-12-27-v0.2-implementacion.md; ADR 0003. Archivos: `benchmarks/`, `conformance/acceptance/ars-20.sh`. Aceptación: (1) benchmarks/run.sh APP SCENARIO applies the ADR 0003 limits and pool size and reseeds before each scenario. Pruebas: `sh conformance/acceptance/ars-20.sh`. (2) It covers health, product list, product creation and login with warm-up, five runs and rotating order. Pruebas: `sh conformance/acceptance/ars-20.sh`. (3) Each call writes a JSON result with SHA, versions and hardware, and ends within 10 minutes. Pruebas: `sh conformance/acceptance/ars-20.sh`. (4) A self-test without Docker shows that HTTP errors reject a run and a variation above 15% marks it inconclusive. Pruebas: `sh conformance/acceptance/ars-20.sh`. → `feat(benchmarks): add the k6 harness [ARS-20]`
- [ ] **ARS-25: Puertas de calidad completas y diferencia de q en la comparativa.** Carril S. Depende de: ARS-23. Archivos: `benchmarks/metrics.sh`, `benchmarks/results/metrics.txt`, `docs/comparison.md`, `conformance/acceptance/ars-25.sh`. Aceptación: (1) metrics.sh also reports ArchUnit, oxlint, dependency-cruiser and Deptrac, and metrics.txt and the tables of the comparison show them for the v0.2.0 tags. Pruebas: `sh conformance/acceptance/ars-25.sh`. (2) The comparison declares that NestJS trims q before checking its length and searching, that Spring Boot and Laravel do not, and that the conformance suite does not test it. Pruebas: `sh conformance/acceptance/ars-25.sh`. → `fix(benchmarks): report every quality gate and declare the q difference [ARS-25]`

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
