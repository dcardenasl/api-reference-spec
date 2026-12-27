# Informe de QA de tarea

## Veredicto: FAIL

**Tarea:** ARS-19  
**Revisión:** 1  
**Baseline revisado:** `5adaf3fc7425367ce511c26df379c6d45ffd9f58..ba61b5621d6f36b7e53cf58cc7b72db8f6fc9483`  
**Alcance:** Revisión del diff de ARS-19, sus cinco criterios de aceptación y las salidas adjuntas por el runner.

### Contexto recibido

- Plan y aceptación: ARS-19, plan `docs/plan/2026-12-27-v0.2-implementacion.md`.
- Diff y baseline: diff recibido para `CHANGELOG.md`, `conformance/`, `docs/dominio.md` y `openapi/`; baseline indicado en el paquete y SHA revisado `ba61b5621d6f36b7e53cf58cc7b72db8f6fc9483`.
- Contexto adicional del entorno QA: ninguno. No se recibió `revision_previa`.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | The domain doc and openapi say only names are trimmed, not description or sku; a hurl scenario checks it. | `docs/dominio.md:52` aclara que `sku` no se recorta y `docs/dominio.md:53` que `description` se almacena como se envía. `openapi/catalog.yaml:210` documenta la regla de creación. En `conformance/hurl/catalogo.hurl:541`–`:572`, el escenario comprueba el nombre recortado y la descripción conservada; escenarios posteriores comprueban `sku` con espacios y `invalid_format`. `conformance/acceptance/ars-19.sh` pasó según la salida adjunta. | PASS | no |
| C2 | Body category_id: non-UUID is invalid_format, unknown is unknown_reference; on create absent, null or empty is required; hurl checks each. | `docs/dominio.md:54` y `openapi/catalog.yaml:210` describen los casos. `conformance/hurl/catalogo.hurl:609`–`:660` comprueba `invalid_format` para no UUID, `required` para `null` y vacío, y `unknown_reference` para un UUID desconocido. La salida adjunta informa que `conformance/acceptance/ars-19.sh` terminó con código 0. | PASS | no |
| C3 | q takes at most 200 characters, else 422 too_long; docs, openapi and hurl scenarios at 200 and 201 agree. | `docs/dominio.md:139` documenta el límite; `openapi/common.yaml:40` y `openapi/catalog.yaml:148` lo reflejan. `conformance/hurl/catalogo.hurl:687`–`:741` incluye solicitudes de 200 y 201 caracteres para categorías, productos y usuarios; las de 201 comprueban `too_long`. La salida adjunta informa que `conformance/acceptance/ars-19.sh` terminó con código 0. | PASS | no |
| C4 | Unknown refresh is 401, malformed login email is invalid_format, WWW-Authenticate is exactly Bearer: written and checked. | `openapi/auth.yaml:40` documenta el email mal formado; `openapi/auth.yaml:67` documenta el refresh desconocido y el header. `conformance/acceptance/ars-19.sh:14` solo comprueba que `conformance/hurl/auth.hurl` contenga ciertos fragmentos de texto; el paquete no incluye el contenido de `auth.hurl` que permita citar una aserción que conecte el email mal formado con `invalid_format` ni el refresh desconocido con HTTP 401. | FAIL | sí |
| C5 | The CHANGELOG records the new rules. | `CHANGELOG.md:8`–`:11` registra las reglas. `conformance/acceptance/ars-19.sh:7` comprueba las frases correspondientes; la salida adjunta informa que la suite terminó con código 0. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; “cubierto por el perfil completo, admitido antes de QA”. |
| `sh conformance/acceptance/ars-19.sh` | 0 | PASS; `acceptance: ok`. |

### Hallazgos

- **Bloqueante — C4.** Evidencia: `conformance/acceptance/ars-19.sh:14` comprueba presencia de texto en `conformance/hurl/auth.hurl`, pero el paquete no aporta una aserción inspeccionable que demuestre los resultados solicitados para el refresh desconocido y el email mal formado. Impacto: no queda demostrado que Hurl compruebe ambos comportamientos. **Siguiente acción: el Constructor** debe añadir o ajustar aserciones explícitas para esos casos y hacer que la aceptación las compruebe.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos en esta revisión. Se registraron las salidas proporcionadas por el runner.
- El contenido de `conformance/hurl/auth.hurl` no está incluido en el paquete, así que sus aserciones no se pudieron revisar directamente. Se propone el gate `V02-VERIFY` para verificar los escenarios de C4 cuando estén disponibles.

C1: PASS  
C2: PASS  
C3: PASS  
C4: FAIL  
C5: PASS

```json
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"docs/dominio.md:52-54, openapi/catalog.yaml:210 y conformance/hurl/catalogo.hurl:541-572; el diff documenta el recorte y la prueba compara nombre y descripción, además de comprobar SKU inválido.","accion":"ninguna"},{"id":"C2","resultado":"PASS","responsable":"ninguno","evidencia":"docs/dominio.md:54, openapi/catalog.yaml:210 y conformance/hurl/catalogo.hurl:609-660; los escenarios comprueban no UUID, null, vacío y UUID desconocido con sus códigos.","accion":"ninguna"},{"id":"C3","resultado":"PASS","responsable":"ninguno","evidencia":"docs/dominio.md:139, openapi/common.yaml:40 y conformance/hurl/catalogo.hurl:687-741; los escenarios contrastan 200 con 201 caracteres en las tres listas.","accion":"ninguna"},{"id":"C4","resultado":"FAIL","responsable":"constructor","evidencia":"conformance/acceptance/ars-19.sh:14 solo comprueba presencia de fragmentos en conformance/hurl/auth.hurl; el paquete no incluye aserciones inspeccionables que demuestren HTTP 401 para refresh desconocido e invalid_format para email mal formado.","accion":"Añadir o ajustar aserciones explícitas para ambos casos y comprobarlas desde la aceptación."},{"id":"C5","resultado":"PASS","responsable":"ninguno","evidencia":"CHANGELOG.md:8-11 registra las reglas y conformance/acceptance/ars-19.sh:7 comprueba las frases correspondientes.","accion":"ninguna"}],"hallazgos":[{"id":"H1","criterio":"C4","bloqueante":true,"responsable":"constructor","detalle":"La aceptación solo busca fragmentos de texto en auth.hurl; no aporta evidencia inspeccionable de aserciones que comprueben el resultado de cada caso. Siguiente acción: el Constructor debe añadir o ajustar esas aserciones y hacer que la aceptación las compruebe."}]}
```
