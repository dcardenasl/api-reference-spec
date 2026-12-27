## Veredicto: PASS

**Tarea:** ARS-21  
**Revisión:** 1  
**Baseline revisado:** `31b35a9e87379050db806f36a00eb447752da2a7..de9f7c6016fc8c73e5b44845d55f041760364bec`  
**Alcance:** métricas estáticas para Spring Boot, NestJS y Laravel, incluyendo conteos, dependencias, quality gates, salida determinista y el caso de repositorio faltante.

### Contexto recibido

- Plan y aceptación: ARS-21, métricas por script. El criterio C1 cubre los tres repositorios leídos desde `REPOS_DIR`, todas las métricas requeridas y la igualdad entre dos ejecuciones.
- Diff y baseline: diff recibido para `benchmarks/metrics.sh` y `conformance/acceptance/ars-21.sh`; baseline inicial `31b35a9e87379050db806f36a00eb447752da2a7`, SHA revisado `de9f7c6016fc8c73e5b44845d55f041760364bec`.
- Contexto adicional del entorno QA: ninguno. No ejecuté comandos; revisé el diff y las salidas adjuntas por el runner.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `benchmarks/metrics.sh` lee los tres repositorios desde `REPOS_DIR`, informa líneas de aplicación y pruebas, cantidad de pruebas, dependencias directas y quality gates; dos ejecuciones producen la misma salida. | `conformance/acceptance/ars-21.sh`, prueba de aceptación: `out1=$(REPOS_DIR=$R sh $m)` y `out2=$(REPOS_DIR=$R sh $m)`; aserción `[ "$out1" = "$out2" ] || fail "two runs differ"`. Las aserciones posteriores comparan toda la salida con `want`, verifican las cinco métricas para las tres aplicaciones y comprueban que un repositorio faltante hace fallar el script. El runner adjunta código 0 y `acceptance: ok`. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/acceptance/ars-21.sh` | 0 | PASS; salida adjunta: `acceptance: ok`. |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; indicado por el runner como cubierto por el perfil completo. |
| `sh conformance/acceptance/ars-21.sh` | 0 | PASS; salida adjunta: `acceptance: ok`. |

### Hallazgos

- Ninguno.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No ejecuté comandos en esta revisión. El resultado se basa en el diff recibido y en las salidas adjuntas por el runner.
- No quedan puntos de aceptación sin verificar que requieran proponer un gate.

C1: PASS

```json
{"dcl":"qa/1","veredicto":"PASS","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-21.sh: las aserciones comparan out1 y out2, comparan la salida completa con want, verifican cada métrica para tres aplicaciones y rechazan un repositorio faltante; salida adjunta del runner: código 0, acceptance: ok.","accion":"ninguna"}],"hallazgos":[]}
```
