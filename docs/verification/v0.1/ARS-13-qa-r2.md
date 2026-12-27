## Veredicto: FAIL

**Tarea:** ARS-13  
**Revisión:** 2  
**Baseline revisado:** `f94975cc3ca55c189118f499c9e9abc9d929f9f1..ecd1df74e6599725daa2a312bb9859c669a8a7ef`  
**Alcance:** `conformance/hurl/catalogo.hurl`, `conformance/hurl/auditoria.hurl` y `conformance/hurl/auth.hurl`.

### Contexto recibido

- Plan y aceptación: [plan v0.1](docs/plan/2026-12-21-v0.1-implementacion.md); criterios C1–C3 entregados por el runner.
- Diff y baseline: diff de ARS-13; commit revisado `ecd1df74e6599725daa2a312bb9859c669a8a7ef`.
- Contexto adicional del entorno QA: informe de revisión 1. C1 y C2 quedaron en PASS; C3 quedó en FAIL por falta de evidencia de cobertura de las 23 operaciones protegidas. El diff actual modifica las tres rutas y vuelve a contrastar los tres criterios.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | Every 409 in `catalogo.hurl` duplicates a category name or SKU that the file really created. | `sh conformance/acceptance/ars-13.sh c8` — código 0, `acceptance: ok`. En `conformance/hurl/catalogo.hurl:111-120`, se crea `cat-{{token}}-a` y luego se intenta crear `CAT-{{token}}-A`, duplicado por capitalización; el bloque afirma HTTP 409 y `$.status == 409`. | PASS | no |
| C2 | `auditoria.hurl` finds each audit entry with an action filter, never by list position, since timestamps can tie. | `sh conformance/acceptance/ars-13.sh c10` — código 0, `acceptance: ok`. En `conformance/hurl/auditoria.hurl:91-120`, las consultas usan `action=create`, `action=update` y `action=delete`; cada una comprueba `$.meta.total == 1`, conteo 1 y la acción correspondiente. | PASS | no |
| C3 | `auth.hurl` gets a 401 with `WWW-Authenticate` and no token for each of the 23 protected operations, with op markers. | `sh conformance/acceptance/ars-13.sh c15` — código 0, `acceptance: ok`. `conformance/hurl/auth.hurl:259-459` contiene 23 bloques con marcadores `op`, sin cabecera Authorization, y asserts de `WWW-Authenticate == "Bearer"` y `$.status == 401`. Sin embargo, el paquete no incluye el contenido de `c15` ni una definición de referencia de las 23 operaciones protegidas que permita comprobar que la lista sea completa. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/acceptance/ars-13.sh c8 && sh conformance/acceptance/ars-13.sh c10 && sh conformance/acceptance/ars-13.sh c15` | 0 | PASS |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; el runner indica que está cubierto por el perfil completo. |
| `sh conformance/acceptance/ars-13.sh c8` | 0 | PASS; `acceptance: ok` |
| `sh conformance/acceptance/ars-13.sh c10` | 0 | PASS; `acceptance: ok` |
| `sh conformance/acceptance/ars-13.sh c15` | 0 | PASS; `acceptance: ok` |

### Hallazgos

- **Bloqueante, C3.** Evidencia: `conformance/hurl/auth.hurl:259-459` tiene 23 bloques sin token, cada uno con marcador y asserts de 401 y `WWW-Authenticate`. La salida de `c15` confirma que su prueba pasó, pero no se recibió el código de esa prueba ni una lista de operaciones protegidas con la que contrastar la cobertura completa. Impacto: la evidencia disponible no demuestra que los bloques correspondan a *cada una* de las 23 operaciones protegidas. **Siguiente acción: el Constructor debe aportar o ajustar `c15` para comprobar explícitamente la cobertura de las 23 operaciones protegidas y sus marcadores, junto con los asserts de 401 y `WWW-Authenticate` sin token.**

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos, pruebas ni el perfil completo en esta revisión.
- El perfil completo adjuntado por el runner contiene únicamente `python3 .dcl/dcl.py doc-check` con código de salida 0; no acredita por sí solo los criterios de comportamiento.
- No se propone gate `Vxx-VERIFY`: C3 es un incumplimiento dentro de la aceptación que debe volver al Constructor.

C1: PASS  
C2: PASS  
C3: FAIL

```json
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/hurl/catalogo.hurl:111-120 crea cat-{{token}}-a y luego intenta crear CAT-{{token}}-A, duplicado por capitalización; sh conformance/acceptance/ars-13.sh c8 terminó con código 0 y acceptance: ok.","accion":"ninguna"},{"id":"C2","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/hurl/auditoria.hurl:91-120 consulta por action=create, action=update y action=delete y valida un resultado de la acción correspondiente; sh conformance/acceptance/ars-13.sh c10 terminó con código 0 y acceptance: ok.","accion":"ninguna"},{"id":"C3","resultado":"FAIL","responsable":"constructor","evidencia":"conformance/hurl/auth.hurl:259-459 contiene 23 bloques 401 sin Authorization con marcadores y asserts de WWW-Authenticate y status; el paquete no incluye el código de c15 ni una lista de referencia para cotejar que sean todas las operaciones protegidas.","accion":"Aportar o ajustar c15 para comprobar explícitamente la cobertura de las 23 operaciones protegidas, sus marcadores y los asserts de 401 y WWW-Authenticate sin token."}],"hallazgos":[{"id":"H1","criterio":"C3","bloqueante":true,"responsable":"constructor","detalle":"La evidencia recibida no permite cotejar que los 23 bloques de auth.hurl cubran cada operación protegida. Siguiente acción: el Constructor debe aportar o ajustar c15 para comprobar explícitamente esa cobertura.","estado":"pendiente"}]}
```
