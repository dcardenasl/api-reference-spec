## Veredicto: FAIL

**Tarea:** ARS-18  
**Revisión:** 3  
**Baseline revisado:** `a1e28dd8104904f6a7b0119b14272607dcffc566..5e635874a7d25fb96927ab3aa06ba254fccb1e2f`  
**Alcance:** Flujos de calidad y publicación en GitHub Actions y su descripción en README.

### Contexto recibido

- Plan y aceptación: ARS-18, CI de publicación y enlaces públicos.
- Diff y baseline: diff entregado para `.github/workflows/` y `README.md`; SHA revisado `5e635874a7d25fb96927ab3aa06ba254fccb1e2f`.
- Contexto adicional del entorno QA: el runner adjuntó el resultado del perfil completo y las salidas de aceptación. No se ejecutaron comandos durante esta revisión.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | quality.yml runs on pull requests to main and by hand; release.yml runs on v* tags and by hand with a tag input, and creates the GitHub Release from the CHANGELOG. Pruebas: `python3 .dcl/dcl.py workflow-check`, `grep -q 'tag:' .github/workflows/release.yml`. | `python3 .dcl/dcl.py workflow-check` — código 0, `workflow-check: el CI solo corre en PR a main y en tags`; esto no comprueba el disparador manual ni la creación de la publicación desde el CHANGELOG. `grep -q 'tag:' .github/workflows/release.yml` — código 0; solo comprueba la presencia de ese texto. El diff sí muestra los eventos y pasos en `.github/workflows/quality.yml:3` y `.github/workflows/release.yml:3`, pero la prueba de aceptación no los verifica completos. | FAIL | sí |
| C2 | quality.yml runs the offline lint and coverage checks of the suite with Spectral. Pruebas: `grep -q 'coverage.sh' .github/workflows/quality.yml`. | `grep -q 'coverage.sh' .github/workflows/quality.yml` — código 0; la aserción del comando solo demuestra que aparece ese texto. El diff muestra los pasos de lint con Spectral y cobertura en `.github/workflows/quality.yml:23` y `.github/workflows/quality.yml:25`. La prueba no comprueba que el lint sea offline ni que ambos checks se ejecuten. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | Perfil completo adjunto por el runner: aviso `[R8] sin registro de estado: consistencia fila/registro pendiente de la migración (DCL-REG-5)` y `doc-check: todo en orden`. |
| `python3 .dcl/dcl.py workflow-check` | 0 | PASS; `workflow-check: el CI solo corre en PR a main y en tags`. |
| `grep -q 'tag:' .github/workflows/release.yml` | 0 | PASS; sin salida. |
| `grep -q 'coverage.sh' .github/workflows/quality.yml` | 0 | PASS; sin salida. |

### Hallazgos

- **Bloqueante, C1.** Evidencia: `.github/workflows/release.yml:3` y `.github/workflows/quality.yml:3`; las pruebas adjuntas no comprueban los disparadores manuales ni que las notas de la publicación se extraigan y publiquen desde CHANGELOG. Aunque el diff muestra configuración para esos casos, la aceptación no tiene una prueba que los verifique. Impacto: la evidencia de aceptación no cubre el criterio completo. **Siguiente acción: el Constructor debe añadir pruebas que comprueben los eventos manuales, el input `tag` y la creación de la publicación con las notas extraídas del CHANGELOG.**
- **Bloqueante, C2.** Evidencia: `.github/workflows/quality.yml:23`; la prueba adjunta busca `coverage.sh`, pero no comprueba que se ejecute el lint con Spectral ni que los checks sean offline. Impacto: la prueba no demuestra el criterio completo. **Siguiente acción: el Constructor debe añadir pruebas que comprueben la ejecución del lint con Spectral y de cobertura en el flujo offline.**

## Observaciones no bloqueantes

- El README describe ambos flujos y enlaza el CHANGELOG, según el diff recibido.

## Límites y gates pendientes

- No se ejecutaron comandos durante esta revisión; las salidas de Suites son las adjuntas por el runner.
- Gate propuesto: `V01-VERIFY` para los puntos de C1 y C2 que no están comprobados por las pruebas de aceptación actuales. El Mantenedor debe incorporarlo a `TASKS.md` antes del cierre de versión.

C1: FAIL  
C2: FAIL

```dcl.qa/1
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"FAIL","responsable":"constructor","evidencia":".github/workflows/release.yml:3 — las pruebas adjuntas no comprueban los disparadores manuales, el input tag ni que las notas de release provengan del CHANGELOG.","accion":"Añadir pruebas que comprueben los eventos manuales, el input tag y la creación de la publicación con notas extraídas del CHANGELOG."},{"id":"C2","resultado":"FAIL","responsable":"constructor","evidencia":".github/workflows/quality.yml:23 — la prueba adjunta solo comprueba la presencia de coverage.sh; no demuestra que se ejecute el lint con Spectral ni que ambos checks sean offline.","accion":"Añadir pruebas que comprueben la ejecución del lint con Spectral y de cobertura en el flujo offline."}],"hallazgos":[{"id":"H1","criterio":"C1","bloqueante":true,"responsable":"constructor","detalle":"Las pruebas de aceptación adjuntas no comprueban los disparadores manuales, el input tag ni la creación de la publicación con notas desde CHANGELOG. Siguiente acción: el Constructor debe añadir esas comprobaciones."},{"id":"H2","criterio":"C2","bloqueante":true,"responsable":"constructor","detalle":"La prueba adjunta solo busca coverage.sh y no comprueba el lint con Spectral ni el modo offline. Siguiente acción: el Constructor debe añadir esas comprobaciones."}]}
```
