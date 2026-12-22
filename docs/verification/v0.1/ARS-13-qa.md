## Veredicto: FAIL

**Tarea:** ARS-13  
**Revisión:** 1  
**Baseline revisado:** `f94975cc3ca55c189118f499c9e9abc9d929f9f1..9baf40f437d21d3ccc4a197945d4aa94f4fb80a7`  
**Alcance:** `conformance/hurl/catalogo.hurl`, `conformance/hurl/auditoria.hurl` y `conformance/hurl/auth.hurl`.

### Contexto recibido

- Plan y aceptación: ARS-13, corregir escenarios de catálogo, auditoría y 401; criterios C1–C3 del paquete.
- Diff y baseline: diff recibido para los tres archivos de alcance; baseline y SHA final indicados arriba.
- Contexto adicional del entorno QA: ninguno. El paquete contiene salidas del runner, pero no el contenido de los scripts `conformance/acceptance/ars-13.sh`; por ello no puedo citar sus aserciones internas.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | Every 409 in `catalogo.hurl` duplicates a category name or SKU that the file really created. | `conformance/hurl/catalogo.hurl:111-120`: el escenario crea `cat-{{token}}-a` antes de enviar `CAT-{{token}}-A` y esperar 409. Es el mismo nombre tras normalización de mayúsculas/minúsculas. El runner reportó `sh conformance/acceptance/ars-13.sh c8` con código 0 y `acceptance: ok`; el script y su aserción no fueron incluidos. | PASS | no |
| C2 | `auditoria.hurl` finds each audit entry with an action filter, never by list position, since timestamps can tie. | `conformance/hurl/auditoria.hurl:91-120`: las consultas `action=create`, `action=update` y `action=delete` comprueban la acción en `$.data[0]`; los asserts verifican un solo resultado para cada consulta. El runner reportó `sh conformance/acceptance/ars-13.sh c10` con código 0 y `acceptance: ok`; el script y su aserción no fueron incluidos. | PASS | no |
| C3 | `auth.hurl` gets a 401 with `WWW-Authenticate` and no token for each of the 23 protected operations, with op markers. | `conformance/hurl/auth.hurl:259-459`: aparecen 23 bloques de operación protegida, cada uno sin cabecera `Authorization`, con marcador `# op:`, respuesta `HTTP 401` y asserts de `WWW-Authenticate == "Bearer"` y `$.status == 401`. El runner reportó `sh conformance/acceptance/ars-13.sh c15` con código 0 y `acceptance: ok`; el script y su aserción no fueron incluidos. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/acceptance/ars-13.sh c8 && sh conformance/acceptance/ars-13.sh c10 && sh conformance/acceptance/ars-13.sh c15` | no indicado | El paquete enumera el comando como aceptación, pero no adjunta una salida independiente para esta línea. |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; el runner indica que quedó cubierto por el perfil completo y admitido antes de QA. |
| `sh conformance/acceptance/ars-13.sh c8` | 0 | PASS; `acceptance: ok`. |
| `sh conformance/acceptance/ars-13.sh c10` | 0 | PASS; `acceptance: ok`. |
| `sh conformance/acceptance/ars-13.sh c15` | 0 | PASS; `acceptance: ok`. |

### Hallazgos

- **Bloqueante, C3.** Evidencia: `conformance/hurl/auth.hurl:259-459` contiene 23 bloques sin token, pero el paquete no incluye la definición de las 23 operaciones protegidas ni el contenido de la prueba `c15` que las cotejaría con esa cobertura. La salida mecánica en verde no demuestra por sí sola que la lista esté completa. Impacto: no se puede comprobar con el material recibido que estén cubiertas *cada una* de las 23 operaciones protegidas. Siguiente acción: el Constructor debe aportar o ajustar la prueba `c15` para que compruebe explícitamente cobertura y marcadores de las 23 operaciones protegidas, junto con los asserts de 401 y `WWW-Authenticate` sin token.

### Observaciones no bloqueantes

- El paquete no contiene los scripts de aceptación; por tanto, las salidas `acceptance: ok` se registran como resultados del runner y no se atribuyen a una ejecución de QA.

### Límites y gates pendientes

- No se ejecutaron comandos, pruebas ni el perfil completo en esta revisión.
- El perfil completo adjuntado por el runner contiene únicamente `python3 .dcl/dcl.py doc-check` con código de salida 0. No acredita por sí mismo los tres criterios de comportamiento.
- No se propone gate `Vxx-VERIFY`: C3 es un incumplimiento dentro de la aceptación y debe volver al Constructor.

C1: PASS  
C2: PASS  
C3: FAIL

```json
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/hurl/catalogo.hurl:111-120 crea cat-{{token}}-a y luego intenta crear CAT-{{token}}-A, un duplicado por capitalización; el runner reportó sh conformance/acceptance/ars-13.sh c8, código 0, acceptance: ok.","accion":"ninguna"},{"id":"C2","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/hurl/auditoria.hurl:91-120 consulta por action=create, action=update y action=delete y valida cada resultado; el runner reportó sh conformance/acceptance/ars-13.sh c10, código 0, acceptance: ok.","accion":"ninguna"},{"id":"C3","resultado":"FAIL","responsable":"constructor","evidencia":"conformance/hurl/auth.hurl:259-459 contiene 23 bloques 401 sin Authorization con marcadores y asserts WWW-Authenticate y status, pero no se recibió ars-13.sh c15 para comprobar que sean todas las operaciones protegidas.","accion":"Ajustar o aportar la prueba c15 para comprobar explícitamente cobertura de las 23 operaciones protegidas y sus marcadores, además de 401 y WWW-Authenticate sin token."}],"hallazgos":[{"id":"H1","criterio":"C3","bloqueante":true,"responsable":"constructor","detalle":"La prueba c15 no fue incluida en el paquete; con las fuentes recibidas no se puede cotejar que los 23 bloques correspondan a todas las operaciones protegidas. Debe comprobar explícitamente esa cobertura."}]}
```
