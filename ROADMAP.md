# api-reference-spec: Roadmap

Este documento decide el orden y el alcance de las versiones. Lo gobierna el
[protocolo del roadmap](docs/protocols/protocolo-roadmap.md). David decide; quien trabaje aquí propone.

| | |
|---|---|
| Última revisión | 2026-12-21 |
| Última versión publicada | ninguna |
| Próxima entrega | v0.1 |

## Secuencia acordada

| Versión | Entrega | Estado | Depende de |
|---|---|---|---|
| v0.1 | Especificación y suite de conformidad | Planificada | Nada |

Estados permitidos: `Planificada` y `Publicada vX.Y.Z`. Los estados intermedios se leen en `TASKS.md`.

## Última entrega publicada

Aún no hay entregas publicadas.

## Reserva de futuras funcionalidades

Ideas sin versión ni compromiso. Una línea y el motivo.

- (vacío)

## Registro de cambios de alcance

Se añade una entrada por decisión, la más reciente arriba. No se borran las anteriores.
Usa la plantilla `entrada-registro.md`.

### 2026-12-21: Creación del roadmap

- **Decisión:** primera secuencia acordada. v0.1 es la especificación (dominio, contrato OpenAPI, ADR y suite de
  conformidad en Hurl y Spectral). Las tres referencias (Spring Boot, NestJS, Laravel) viven en repos aparte.
- **Por qué ahora:** sin spec primero, las implementaciones divergen.
- **Fuera de alcance:** cualquier implementación y la publicación en GitHub.
- **Renumeración:** ninguna.
- **Entrevista:** `grill-me` del 2026-12-21: dominio catálogo con usuarios y auditoría, Problem Details, offset, UUID,
  Hurl con Spectral. Abierto: gate `V01-SUITE-REAL`.
