## Veredicto: PASS

**Tarea:** ARS-20-S  
**Revisión:** primera revisión  
**Baseline revisado:** `aecbb072f873a0b0de4629d44909244f7c1c3936..c6a53224906655abb9cfacdc40f27e6050a2d44c`  
**Alcance:** `benchmarks/` y `conformance/acceptance/ars-20.sh`; límite de tiempo de `benchmarks/run.sh` sin depender de `ps` y demás comprobaciones del harness.

### Contexto recibido

- Plan y aceptación: con `ps` inutilizable, `benchmarks/run.sh` debe detener una llamada bloqueada cerca de `MAX_SECONDS`; también deben pasar las demás comprobaciones del harness.
- Diff y baseline: diff entregado para ARS-20-S, comparado con el baseline indicado arriba.
- Contexto adicional del entorno QA: perfil completo de integración adjunto por el runner; no ejecutado en esta revisión.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | With ps unavailable (the check stubs it to fail), benchmarks/run.sh still stops a blocked call near MAX_SECONDS; the other harness checks of ars-20.sh pass. Pruebas: `sh conformance/acceptance/ars-20.sh`. | `conformance/acceptance/ars-20.sh`, bloque de límite de tiempo: crea un stub de `ps` que sale con código 1; comprueba que la llamada bloqueada devuelve `rc=4`, termina en ≤10 s con `MAX_SECONDS=3` y limpia el stack. La salida adjunta registra código 0 y `acceptance: ok`. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | `doc-check: todo en orden`; aviso R8: sin registro de estado, consistencia fila/registro pendiente de la migración (DCL-REG-5). Ejecutado por el runner antes de QA. |
| `sh conformance/acceptance/ars-20.sh` | 0 | `PASS`; `acceptance: ok`. El caso que verifica un proceso que ignora SIGALRM se omitió porque el entorno no permite señalar un proceso hijo. |

### Hallazgos

- Ninguno.

## Observaciones no bloqueantes

- La aceptación omite el caso SIGALRM-deaf en este entorno, según la salida adjunta. El caso con `ps` inutilizable sí se ejecutó; el criterio C1 queda cubierto por la prueba y el código revisados.

## Límites y gates pendientes

- No se verificó el caso de dependencia que ignora SIGALRM: el runner informó que no podía señalar un proceso hijo. Se propone el gate `V02-VERIFY` para ejecutar ese caso en un entorno que permita la señalización antes del cierre de versión.
- No ejecuté comandos en esta revisión. La salida del perfil completo y la salida de aceptación son resultados adjuntos del runner, no ejecuciones propias.

C1: PASS

```dcl.qa/1
{"dcl":"qa/1","veredicto":"PASS","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-20.sh: el bloque de límite de tiempo instala un stub de ps que falla y comprueba rc=4, duración <=10 s con MAX_SECONDS=3 y limpieza; salida adjunta: sh conformance/acceptance/ars-20.sh, código 0, acceptance: ok.","accion":"ninguna"}],"hallazgos":[]}
```
