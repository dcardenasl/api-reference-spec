# api-reference-spec: Roadmap

Este documento decide el orden y el alcance de las versiones. Lo gobierna el
[protocolo del roadmap](docs/protocols/protocolo-roadmap.md). David decide; quien trabaje aquí propone.

| | |
|---|---|
| Última revisión | 2026-12-27 |
| Última versión publicada | v0.2.0 (2026-12-27) |
| Próxima entrega | Por decidir |

## Secuencia acordada

| Versión | Entrega | Estado | Depende de |
|---|---|---|---|
| v0.1 | Especificación y suite de conformidad | Publicada v0.1.0 | Nada |
| v0.2 | Comparativa de las tres referencias, con rendimiento | Publicada v0.2.0 | v0.1 |

Estados permitidos: `Planificada` y `Publicada vX.Y.Z`. Los estados intermedios se leen en `TASKS.md`.

## Última entrega publicada

**v0.2.0 (2026-12-27):** comparativa de las tres referencias por capa y con mediciones, arnés de medición con k6,
métricas estáticas y las reglas nuevas del contrato con sus escenarios. Detalle en [CHANGELOG.md](CHANGELOG.md),
[ARCHIVES.md](ARCHIVES.md) y [la verificación](docs/verification/v0.2.md).

## Reserva de futuras funcionalidades

Ideas sin versión ni compromiso. Una línea y el motivo.

- (vacío)

## Registro de cambios de alcance

Se añade una entrada por decisión, la más reciente arriba. No se borran las anteriores.
Usa la plantilla `entrada-registro.md`.

### 2026-12-27: Publicación de v0.2.0

- **Decisión:** David aprueba publicar `v0.2.0`: push de `dev`, PR a `main`, merge, tag y release.
- **Por qué ahora:** la comparativa está verificada y las tres apps ya publicaron `v0.2.0`.
- **Fuera de alcance:** repetir la medición; la latencia queda como inconclusa por decisión de David.
- **Renumeración:** ninguna.
- **Entrevista:** sin entrevista nueva. Abiertos: gates `V01-COBERTURA` y `V01-SCRIPTS`.

### 2026-12-27: v0.2, comparativa de las tres referencias

- **Decisión:** David pide planificar la comparativa (v0.5 del programa) en este repositorio, con rendimiento, igualando
  antes las diferencias entre apps y cerrando solo las verificaciones `V01` que la afectan.
- **Por qué ahora:** las tres referencias están publicadas.
- **Fuera de alcance:** `V01-COBERTURA`, `V01-SCRIPTS`, un cuarto framework y afinar las apps para la medición.
- **Renumeración:** ninguna.
- **Entrevista:** cuatro preguntas en sesión. David aprueba el plan y el ADR 0003 el mismo día, con `category_id` como `invalid_format` y `q` hasta 200.

### 2026-12-26: Publicación de v0.1.0

- **Decisión:** David aprueba publicar la especificación como repositorio público de `dcardenasl` con la etiqueta
  `v0.1.0`. El commit de release, el PR de `dev` a `main`, el merge y el tag se ejecutan uno a uno, con su aprobación.
- **Por qué ahora:** las tres referencias (Spring Boot, NestJS y Laravel) ya pasan la suite en sus versiones v0.1.
- **Fuera de alcance:** cualquier cambio de contrato o de suite después de v0.1.0.
- **Renumeración:** ninguna.
- **Entrevista:** sin entrevista nueva. Abiertos: gates `V01-SUITE-REAL`, `V01-ANEXO-ACLARAR`, `V01-COBERTURA` y
  `V01-SCRIPTS`, y la próxima entrega, por decidir.

### 2026-12-21: Aprobación del plan de v0.1

- **Decisión:** David aprueba el plan `docs/plan/2026-12-21-v0.1-implementacion.md` con sus 12 tareas, los roles
  `admin` y `user` y las vigencias de 15 minutos y 7 días. El proyecto entra a `portfolio.yaml` de dcl-os.
- **Por qué ahora:** las siete decisiones del programa están cerradas y el entorno tiene Hurl 8.1.0 y Spectral 6.17.1.
- **Fuera de alcance:** cualquier implementación y la publicación en GitHub.
- **Renumeración:** ninguna.
- **Entrevista:** sin entrevista nueva. Abiertos: gates `V01-ENTORNO` (cumplido) y `V01-SUITE-REAL` (hasta v0.2).

### 2026-12-21: Creación del roadmap

- **Decisión:** primera secuencia acordada. v0.1 es la especificación (dominio, contrato OpenAPI, ADR y suite de
  conformidad en Hurl y Spectral). Las tres referencias (Spring Boot, NestJS, Laravel) viven en repos aparte.
- **Por qué ahora:** sin spec primero, las implementaciones divergen.
- **Fuera de alcance:** cualquier implementación y la publicación en GitHub.
- **Renumeración:** ninguna.
- **Entrevista:** `grill-me` del 2026-12-21: dominio catálogo con usuarios y auditoría, Problem Details, offset, UUID,
  Hurl con Spectral. Abierto: gate `V01-SUITE-REAL`.
