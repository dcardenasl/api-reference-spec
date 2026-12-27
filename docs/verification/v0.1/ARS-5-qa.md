## Veredicto: FAIL

**Tarea:** ARS-5  
**Revisión:** 1  
**Baseline revisado:** `d91dc581c1ec6190f0914acd7036bb41fe53dba0..64d74ed002b43495c38e24224bff9fc9ee2cb841`  
**Alcance:** Reglas Spectral y script de lint; criterio C1.

### Contexto recibido

- Plan y aceptación: ARS-5, plan v0.1. El script debe pasar con el contrato vigente y fallar con uno inválido.
- Diff y baseline: diff recibido para `.spectral.yaml` y `conformance/lint.sh`; SHA revisado `64d74ed002b43495c38e24224bff9fc9ee2cb841`.
- Contexto adicional del entorno QA: paquete limpio recibido; no se ejecutaron comandos.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | El script de lint falla con un contrato inválido y pasa con el vigente. Pruebas: `sh conformance/lint.sh`. | `sh conformance/lint.sh` — código 0; salida: “No results with a severity of 'warn' or higher found!” y `lint: ok`, que demuestra el contrato vigente. El caso inválido solo se ejecuta con `--self-test` en `conformance/lint.sh:15-33`; la salida adjunta no muestra esa opción ni su aserción negativa. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/lint.sh` | 0 | El perfil completo adjunto indica PASS. |
| `python3 .dcl/dcl.py doc-check` | 0 | `doc-check` pasó, según la salida adjunta del perfil completo. |
| `sh conformance/lint.sh` | 0 | El lint del contrato vigente pasó; no hay resultados con severidad warn o superior. |

### Hallazgos

- Bloqueante, C1. Evidencia: `conformance/lint.sh:15-33`. La ejecución adjunta prueba únicamente el contrato vigente; el caso inválido está condicionado a `--self-test` y no hay salida adjunta que demuestre que ese caso se ejecutó. Siguiente acción: el Constructor debe hacer que la prueba de aceptación ejercite el caso inválido y adjuntar la aserción/salida que demuestre que el lint lo rechaza.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutó `sh conformance/lint.sh --self-test` y la salida adjunta no demuestra el rechazo de un contrato inválido. Proponer `V01-VERIFY` para verificar ese caso negativo antes del cierre de versión.

C1: FAIL

```json
{"dcl":"qa/1","veredicto":"FAIL","criterios":[{"id":"C1","resultado":"FAIL","responsable":"constructor","evidencia":"conformance/lint.sh:15-33; la salida adjunta de `sh conformance/lint.sh` solo demuestra que pasa el contrato vigente, mientras que el rechazo del contrato inválido está condicionado a `--self-test` y no aparece en la salida.","accion":"Añadir el caso inválido a la prueba de aceptación y demostrar con una aserción/salida que el lint lo rechaza."}],"hallazgos":[{"id":"H1","criterio":"C1","bloqueante":true,"responsable":"constructor","detalle":"La salida adjunta no demuestra el rechazo de un contrato inválido. El Constructor debe incluir y demostrar ese caso negativo en la prueba de aceptación."}]}
```
