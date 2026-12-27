# api-reference-spec: Archivo de entregas

Registro de lo completado, con su evidencia. Se escribe una vez por versión publicada.
Reglas en el [protocolo de trabajo](docs/protocols/protocolo-trabajo.md#2-archivesmd-lo-completado-con-su-evidencia).

## Índice

- [v0.1: especificación y suite de conformidad (ARS-1 a ARS-18; publicada como v0.1.0)](#v01-especificación-y-suite-de-conformidad-ars-1-a-ars-18-publicada-como-v010)
- [v0.2: comparativa de las tres referencias (ARS-19 a ARS-25; publicada como v0.2.0)](#v02-comparativa-de-las-tres-referencias-ars-19-a-ars-25-publicada-como-v020)

### v0.1: especificación y suite de conformidad (ARS-1 a ARS-18; publicada como v0.1.0)

Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md) · ADR: [0001](docs/adr/0001-convenciones-del-contrato.md), [0002](docs/adr/0002-suite-de-conformidad.md) · Verificación: [v0.1](docs/verification/v0.1.md) · Tareas integradas, con sus sucesoras `-R`, `-S` y `-V`: [docs/tareas/v0.1.md](docs/tareas/v0.1.md) · Release: pendiente (tag `v0.1.0` sobre `main`, tras el merge del PR de `dev`).

Gates abiertos: `V01-SUITE-REAL`, `V01-ANEXO-ACLARAR`, `V01-COBERTURA` y `V01-SCRIPTS` (en `TASKS.md`, sección «Gates externos abiertos»).

Cierres con límite de la cola de v0.1. Su aceptación original quedó sin evidencia; sus sucesoras completaron el trabajo (detalle en [docs/tareas/cierres-con-limite.md](docs/tareas/cierres-con-limite.md)):

- [~] **ARS-1: Documento de dominio.** Cierre con límite: su prueba solo buscaba dos palabras; el documento era correcto. Sucesoras: ARS-1-S y ARS-1-V. → `docs(domain): define entities rules and roles [ARS-1]`
- [~] **ARS-1-S: Sucesora de ARS-1.** Cierre con límite: pruebas mal formadas. Sucesora: ARS-1-V. → `docs: complete the remaining criterion of ars-1 [ARS-1-S]`
- [~] **ARS-13: Corregir escenarios de catálogo, auditoría y 401.** Cierre con límite: el criterio C15 no nombraba las 23 operaciones. Sucesora: ARS-13-S. → `fix(conformance): correct duplicate audit order and 401 scenarios [ARS-13]`
- [~] **ARS-18: CI de publicación y enlaces públicos.** Cierre con límite: las pruebas de la fila no demostraban los criterios. Sucesora: ARS-18-S, con `.github/scripts/check-workflows.sh`. → `ci: add quality and release workflows [ARS-18]`

Tareas integradas (ARS-2-R a ARS-18-S, y sus sucesoras): ver [docs/tareas/v0.1.md](docs/tareas/v0.1.md). Sus commits están en el historial de `dev`.

### v0.2: comparativa de las tres referencias (ARS-19 a ARS-25; publicada como v0.2.0)

Plan: [v0.2](docs/plan/2026-12-27-v0.2-implementacion.md) · ADR: [0003](docs/adr/0003-benchmark-method.md) · Verificación: [v0.2](docs/verification/v0.2.md) · Tareas integradas: [docs/tareas/v0.2.md](docs/tareas/v0.2.md) · Release: `v0.2.0`, 2026-12-27.

Gates cerrados: `V01-SUITE-REAL` y `V01-ANEXO-ACLARAR`. Siguen abiertos `V01-COBERTURA` y `V01-SCRIPTS`.

Cierre con límite, completado por su sucesora ARS-20-S:

- [~] **ARS-20: Arnés de medición con k6.** Carril M. Depende de: ARS-19. Plan: docs/plan/2026-12-27-v0.2-implementacion.md; ADR 0003. Archivos: `benchmarks/`, `conformance/acceptance/ars-20.sh`. Aceptación: (1) benchmarks/run.sh APP SCENARIO applies the ADR 0003 limits and pool size and reseeds before each scenario. Pruebas: `sh conformance/acceptance/ars-20.sh`. (2) It covers health, product list, product creation and login with warm-up, five runs and rotating order. Pruebas: `sh conformance/acceptance/ars-20.sh`. (3) Each call writes a JSON result with SHA, versions and hardware, and ends within 10 minutes. Pruebas: `sh conformance/acceptance/ars-20.sh`. (4) A self-test without Docker shows that HTTP errors reject a run and a variation above 15% marks it inconclusive. Pruebas: `sh conformance/acceptance/ars-20.sh`. → `feat(benchmarks): add the k6 harness [ARS-20]`
