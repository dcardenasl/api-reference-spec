# Informe de QA de tarea

## Veredicto: FAIL

**Tarea:** ARS-18  
**Revisión:** 4  
**Baseline revisado:** `a1e28dd8104904f6a7b0119b14272607dcffc566..cc7a182e604c897837ab869e4ec474aa3b68358a`  
**Alcance:** Flujos de calidad y publicación en GitHub Actions y su descripción en README.

### Contexto recibido

- Plan y aceptación: CI de calidad en PR a `main` y manual; publicación en tags `v*` y manual con input `tag`, usando notas de `CHANGELOG`; lint offline y cobertura con Spectral.
- Diff y baseline: diff entregado en el paquete, desde `a1e28dd8104904f6a7b0119b14272607dcffc566` hasta el SHA revisado `cc7a182e604c897837ab869e4ec474aa3b68358a`.
- Contexto adicional del entorno QA: revisión correctiva 4; se recibió el informe íntegro de la revisión 3.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `quality.yml` corre en PR a `main` y manualmente; `release.yml` corre en tags `v*` y manualmente con input `tag`, y crea el GitHub Release desde `CHANGELOG`. | `python3 .dcl/dcl.py workflow-check` — código 0, salida `workflow-check: el CI solo corre en PR a main y en tags`; comprueba lo que su salida describe. `grep -q tag: .github/workflows/release.yml` — código 0, sin salida; solo comprueba presencia de `tag:`. No se adjuntó prueba ni aserción que compruebe los disparadores manuales, el input de publicación y la extracción y uso de notas de `CHANGELOG`. El diff muestra esas configuraciones en `.github/workflows/quality.yml:3-6` y `.github/workflows/release.yml:3-56`, pero la evidencia de aceptación no las verifica. | FAIL | sí |
| C2 | `quality.yml` corre los checks offline de lint y cobertura de la suite con Spectral. | `grep -q coverage.sh .github/workflows/quality.yml` — código 0, sin salida; comprueba la presencia de `coverage.sh`. No se adjuntó prueba ni aserción que compruebe la ejecución de lint con Spectral y el modo offline. El diff muestra los pasos en `.github/workflows/quality.yml:23-27`, pero la evidencia de aceptación no verifica el criterio completo. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && python3 .dcl/dcl.py workflow-check && grep -q 'tag:' .github/workflows/release.yml && grep -q 'coverage.sh' .github/workflows/quality.yml` | 0 | PASS según la salida del runner. |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS según la salida del runner; cubierto por el perfil completo. |
| `python3 .dcl/dcl.py workflow-check` | 0 | `workflow-check: el CI solo corre en PR a main y en tags`. |
| `grep -q tag: .github/workflows/release.yml` | 0 | Sin salida; PASS según el runner. |
| `grep -q coverage.sh .github/workflows/quality.yml` | 0 | Sin salida; PASS según el runner. |
| `python3 .dcl/dcl.py doc-check` | 0 | Perfil completo adjunto por el runner; PASS. |

### Hallazgos

- **Bloqueante, C1.** Evidencia: `.github/workflows/release.yml:3` — las pruebas adjuntas no comprueban el disparador manual, el input `tag` ni que la publicación use las notas extraídas de `CHANGELOG`. Impacto: la evidencia no cubre la aceptación completa. **Siguiente acción: el Constructor debe añadir pruebas que comprueben esos comportamientos.**
- **Bloqueante, C2.** Evidencia: `.github/workflows/quality.yml:23` — la prueba adjunta solo comprueba la presencia de `coverage.sh`; no demuestra la ejecución de lint con Spectral ni que los checks sean offline. Impacto: la evidencia no cubre la aceptación completa. **Siguiente acción: el Constructor debe añadir pruebas que comprueben el lint con Spectral, la cobertura y el modo offline.**

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos durante esta revisión. Las salidas de Suites son las adjuntas por el runner y no se atribuyen a una ejecución de QA.
- Gate propuesto: `V01-VERIFY` para los puntos de C1 y C2 que no están comprobados por las pruebas adjuntas. El Mantenedor debe incorporarlo a `TASKS.md` antes del cierre de versión.

C1: FAIL  
C2: FAIL

```dcl.qa/1
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"FAIL","responsable":"constructor","evidencia":".github/workflows/release.yml:3 — las pruebas adjuntas comprueban workflow-check y la presencia de tag:, pero no comprueban el disparador manual, el input tag ni el uso de notas extraídas de CHANGELOG.","accion":"Añadir pruebas que comprueben los disparadores manuales, el input tag y la creación o actualización de la publicación con notas extraídas de CHANGELOG."},{"id":"C2","resultado":"FAIL","responsable":"constructor","evidencia":".github/workflows/quality.yml:23 — la prueba adjunta solo comprueba la presencia de coverage.sh; no demuestra el lint con Spectral ni el modo offline.","accion":"Añadir pruebas que comprueben la ejecución de lint con Spectral, cobertura y modo offline."}],"hallazgos":[{"id":"H1","criterio":"C1","bloqueante":true,"responsable":"constructor","detalle":"Las pruebas adjuntas no comprueban el disparador manual, el input tag ni que la publicación use notas extraídas de CHANGELOG. Siguiente acción: el Constructor debe añadir esas comprobaciones."},{"id":"H2","criterio":"C2","bloqueante":true,"responsable":"constructor","detalle":"La prueba adjunta solo busca coverage.sh y no comprueba el lint con Spectral ni el modo offline. Siguiente acción: el Constructor debe añadir esas comprobaciones."}]}
```
