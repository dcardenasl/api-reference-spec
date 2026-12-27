## Veredicto: FAIL

**Tarea:** ARS-20  
**Revisión:** 1  
**Baseline revisado:** `42dfef62aef58adbe43d7147aa44027f950c3049..94ffb0dfc9102613a24cc49de92353d86da4ec81`  
**Alcance:** Revisión de `benchmarks/` y `conformance/acceptance/ars-20.sh` contra los cuatro criterios de ARS-20.

### Contexto recibido

- Plan y aceptación: ARS-20, arnés de medición con k6; criterios C1–C4 del paquete.
- Diff y baseline: diff recibido para los archivos del alcance; baseline inicial `42dfef62aef58adbe43d7147aa44027f950c3049`, SHA revisado `94ffb0dfc9102613a24cc49de92353d86da4ec81`.
- Contexto adicional del entorno QA: ninguno.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `benchmarks/run.sh APP SCENARIO` aplica los límites ADR 0003, el tamaño de pool y reseedea antes de cada escenario. | `sh conformance/acceptance/ars-20.sh` — código 0, `acceptance: ok` (salida adjunta). Las aserciones comprueban límites y pool en `conformance/acceptance/ars-20.sh` (aprox. líneas 45–52) y orden de recreación, seed y primera corrida (aprox. líneas 55–61). Defecto: `benchmarks/run.sh:73-75` recrea la DB y API solo una vez, antes de seed y de las cinco corridas; no reseedea antes de cada escenario/corrida como afirma el criterio. | FAIL | sí |
| C2 | Cubre health, lista de productos, creación y login con warm-up, cinco corridas y orden rotatorio. | `sh conformance/acceptance/ars-20.sh` — código 0, `acceptance: ok` (salida adjunta). Asersiones de cinco corridas y warm-up/duración en `conformance/acceptance/ars-20.sh` (aprox. líneas 68–76); rotación en aprox. líneas 80–86. Defecto: `benchmarks/run.sh:122-123` registra `ROUND` y el orden, pero no lo usa para ejecutar ni distribuir las apps en orden rotatorio; el arnés solo ejecuta el `APP` que recibió. | FAIL | sí |
| C3 | Cada llamada escribe un resultado JSON con SHA, versiones y hardware, y termina en 10 minutos. | `sh conformance/acceptance/ars-20.sh` — código 0, `acceptance: ok` (salida adjunta). La prueba comprueba campos del JSON y `elapsed_seconds <= 600` (aprox. líneas 89–98). Defecto: `benchmarks/run.sh:101-106` solo estima si cabe una corrida antes de iniciarla; no aplica un timeout al proceso `k6` ni al resto de la llamada. Una ejecución de k6 o consulta de metadatos que se bloquee puede superar 600 s, por lo que el límite prometido no queda garantizado. | FAIL | sí |
| C4 | Un self-test sin Docker demuestra que errores HTTP rechazan una corrida y variación superior a 15% marca el resultado inconcluso. | `sh conformance/acceptance/ars-20.sh` — código 0, `acceptance: ok` (salida adjunta). `conformance/acceptance/ars-20.sh` (aprox. líneas 107–118) comprueba rechazo con errores y resultado inconcluso con variación; `benchmarks/judge.py:54-65` implementa esos casos en `self_test()`. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/acceptance/ars-20.sh` | 0 | PASS; la salida adjunta informa `acceptance: ok`. |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; perfil completo cubierto antes de QA, según la salida adjunta. |
| `sh conformance/acceptance/ars-20.sh` | 0 | PASS; la salida adjunta informa `acceptance: ok`. |

### Hallazgos

- **Bloqueante, C1.** Evidencia: `benchmarks/run.sh:73-75`; la base de datos y la API se inician una sola vez antes de seed y de todas las corridas. Impacto: los datos no se restablecen antes de cada escenario/corrida y los escenarios posteriores pueden heredar estado. **Siguiente acción: el Constructor** debe recrear y reseedear la base antes de cada escenario según el criterio, y ajustar la prueba para comprobarlo.
- **Bloqueante, C2.** Evidencia: `benchmarks/run.sh:122-123`; el orden rotatorio solo se añade a los metadatos, no gobierna la ejecución de apps. Impacto: las llamadas no producen la secuencia rotatoria prometida. **Siguiente acción: el Constructor** debe hacer que `ROUND` determine el orden efectivo de ejecución de la campaña y cubrirlo con una aserción.
- **Bloqueante, C3.** Evidencia: `benchmarks/run.sh:101-106`; la comprobación de tiempo es una estimación previa por corrida, sin límite duro para el proceso completo. Impacto: una dependencia bloqueada puede mantener la llamada activa más de diez minutos. **Siguiente acción: el Constructor** debe imponer un timeout real de 600 segundos a la llamada completa y cubrir el vencimiento en la prueba.

## Observaciones no bloqueantes

- La prueba de C1 verifica el seed antes de la primera corrida, pero no comprueba el reseed antes de cada escenario/corrida.
- La prueba de C2 verifica que la función `order` rota y que el valor se registra; no comprueba que el arnés use ese orden para ejecutar aplicaciones.
- La prueba de C3 valida el campo `elapsed_seconds` producido por el fake y su valor, pero no fuerza una operación bloqueada para comprobar el límite de tiempo real.

## Límites y gates pendientes

- No ejecuté comandos; las salidas listadas son las adjuntas por el runner.
- Propongo `V02-VERIFY` para verificar el límite duro de diez minutos después de la corrección de C3. No hay otros puntos de aceptación sin verificación adjunta.

C1: FAIL  
C2: FAIL  
C3: FAIL  
C4: PASS

```dcl.qa/1
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"FAIL","responsable":"constructor","evidencia":"benchmarks/run.sh:73-75 — la base se inicia una vez antes de seed y corridas; no hay reseed antes de cada escenario/corrida.","accion":"Recrear y reseedear antes de cada escenario/corrida y añadir una aserción que lo compruebe."},{"id":"C2","resultado":"FAIL","responsable":"constructor","evidencia":"benchmarks/run.sh:122-123 — ROUND solo se registra en metadatos; no determina el orden efectivo de ejecución de apps.","accion":"Aplicar ROUND al orden efectivo de ejecución de la campaña y añadir una aserción que lo compruebe."},{"id":"C3","resultado":"FAIL","responsable":"constructor","evidencia":"benchmarks/run.sh:101-106 — hay una estimación previa por corrida, pero no un timeout duro para la llamada completa.","accion":"Imponer un timeout real de 600 segundos a la llamada completa y cubrir el vencimiento en la prueba."},{"id":"C4","resultado":"PASS","responsable":"ninguno","evidencia":"sh conformance/acceptance/ars-20.sh, código 0, acceptance: ok; sus aserciones de errores HTTP y variación están en conformance/acceptance/ars-20.sh (aprox. líneas 107-118), respaldadas por benchmarks/judge.py:54-65.","accion":"ninguno"}],"hallazgos":[{"id":"H1","criterio":"C1","bloqueante":true,"responsable":"constructor","detalle":"benchmarks/run.sh:73-75 inicia la base una vez y no la recrea ni reseedea antes de cada escenario/corrida; corregir el ciclo de ejecución y probar el reseed repetido."},{"id":"H2","criterio":"C2","bloqueante":true,"responsable":"constructor","detalle":"benchmarks/run.sh:122-123 registra ROUND y order sin usarlo para ordenar la ejecución de apps; conectar la rotación con la ejecución y probarla."},{"id":"H3","criterio":"C3","bloqueante":true,"responsable":"constructor","detalle":"benchmarks/run.sh:101-106 no impone un timeout duro a toda la llamada; añadirlo y cubrir el vencimiento."}]}
```
