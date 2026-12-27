# Informe de QA de tarea

## Veredicto: FAIL

**Tarea:** ARS-23  
**Revisión:** r2  
**Baseline revisado:** `6b0b1c4b8290c4c35b760430ce3b2e4fb12694a1..431d5bed5af5ab939378266413cf91b1e252e497`  
**Alcance:** Comparativa publicada, enlace desde README y generación y correspondencia de las tablas con los archivos de resultados.

### Contexto recibido

- Plan y aceptación: ARS-23; comparar las tres referencias por capa con enlaces, declarar límites de medición y no nombrar ganador; producir las tablas desde los archivos de resultados y hacerlas coincidir exactamente.
- Diff y baseline: diff literal del paquete; baseline inicial `6b0b1c4b8290c4c35b760430ce3b2e4fb12694a1`; SHA revisado `431d5bed5af5ab939378266413cf91b1e252e497`.
- Contexto adicional del entorno QA: no se recibió `revision_previa`; no se proporcionó otra evidencia.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `docs/comparison.md` está en inglés, compara las tres referencias por capa con enlaces a cada ADR o archivo, README enlaza el documento, declara los límites de medición y no nombra ganador. | `sh conformance/acceptance/ars-23.sh` — salida adjunta: código 0, `acceptance: ok`. La prueba comprueba el enlace de README (`need_str README.md "(docs/comparison.md)"`), títulos y cadenas requeridas (`need_str $c ...`), filas de capas con al menos tres enlaces, enlaces ADR para cada app, enlaces relativos resolubles y términos de ganador (`grep -Eiq ...`). El diff muestra el contenido en inglés y la sección de límites. | PASS | no |
| C2 | Las tablas de métricas y benchmarks se producen mediante `benchmarks/report.sh` desde los archivos de resultados y coinciden exactamente. | `sh conformance/acceptance/ars-23.sh` — salida adjunta: código 0, `acceptance: ok`. La aserción `cmp -s $tmp/report.md $tmp/doc.md` compara byte por byte el bloque entre marcadores con la salida de `report.sh`; la prueba también revisa celdas frente a los JSON y `metrics.txt`. | FAIL | sí |

### Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; salida adjunta por el runner, cubierto por el perfil completo. |
| `sh conformance/acceptance/ars-23.sh` | 0 | PASS; salida adjunta: `acceptance: ok`. |

### Hallazgos

- **Bloqueante, C2.** Evidencia: `conformance/acceptance/ars-23.sh:62` — la comprobación de métricas usa una condición que busca el valor de cada métrica entre las celdas de todas las filas de la tabla. No comprueba que cada valor aparezca en la columna de la aplicación correspondiente ni que las filas estáticas estén correctamente etiquetadas. Así, la prueba puede aceptar una tabla que no represente fielmente `metrics.txt`, pese a que C2 exige correspondencia exacta. Impacto: parte de la aceptación puede pasar con métricas mal asignadas o ausentes. **Siguiente acción: el Constructor** debe comparar las filas de métricas con sus claves y valores esperados por aplicación y añadir cobertura que demuestre la correspondencia exacta.

### Observaciones no bloqueantes

- La aceptación mecánica reportó PASS para ambos criterios; el hallazgo de C2 surge de la inspección de la aserción de métricas, que es insuficiente para demostrar toda la correspondencia reclamada.

### Límites y gates pendientes

- No se ejecutaron comandos en esta revisión. Se registran únicamente las salidas adjuntas por el runner; no se atribuyen ejecuciones al QA.
- No se recibió evidencia independiente que confirme cada fila de métricas contra cada aplicación. Proponer gate `V02-VERIFY` para verificar la correspondencia de las métricas por aplicación y la cobertura de esa comprobación antes del cierre de versión.

C1: PASS  
C2: FAIL

```json
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-23.sh — salida adjunta del runner: código 0, acceptance: ok; comprueba el enlace README, las filas de capas y enlaces, límites y ausencia de declaración de ganador.","accion":"ninguno"},{"id":"C2","resultado":"FAIL","responsable":"constructor","evidencia":"conformance/acceptance/ars-23.sh:62 — la comprobación de métricas busca valores en celdas globales de las tablas y no valida la asignación por aplicación frente a metrics.txt.","accion":"Comparar cada métrica con su clave y valor en la columna de aplicación correspondiente, y cubrir la correspondencia exacta."}],"hallazgos":[{"id":"H1","criterio":"C2","bloqueante":true,"responsable":"constructor","detalle":"conformance/acceptance/ars-23.sh:62 no verifica que los valores de metrics.txt correspondan a la fila y columna correctas; fortalecer la comprobación por aplicación y métrica."}]}
```
