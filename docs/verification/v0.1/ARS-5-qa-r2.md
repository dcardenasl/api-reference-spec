## Veredicto: PASS

**Tarea:** ARS-5  
**Revisión:** 2  
**Baseline revisado:** `d91dc581c1ec6190f0914acd7036bb41fe53dba0..d61c8dfd93ca786a123b9877da384f40efde1dbc`  
**Alcance:** Reglas Spectral y script de lint; criterio C1.

### Contexto recibido

- Plan y aceptación: ARS-5, reglas Spectral y lint. C1 exige que `sh conformance/lint.sh` pase con el contrato vigente y falle con uno inválido.
- Diff y baseline: diff entregado para `.spectral.yaml` y `conformance/lint.sh`; SHA revisado `d61c8dfd93ca786a123b9877da384f40efde1dbc`.
- Contexto adicional del entorno QA: revisión correctiva 2. La revisión previa reportó H1 porque no veía evidencia de la rama inválida. El diff actual de `conformance/lint.sh:2-33` ejecuta ambos casos en una invocación: lint del contrato vigente y lint de una copia cuyo primer `operationId` se elimina. Si la copia inválida es aceptada, el script falla; si es rechazada, informa que fue rechazada como se esperaba.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | El script de lint falla con un contrato inválido y pasa con el vigente. Pruebas: `sh conformance/lint.sh`. | `sh conformance/lint.sh` (código 0): la salida adjunta muestra que el contrato vigente no tiene resultados con severidad warn o superior y que el contrato inválido fue rechazado. `conformance/lint.sh:15-33` contiene las comprobaciones: aborta si no se puede crear la copia modificada y aborta si Spectral acepta el contrato inválido. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/lint.sh` | 0 | PASS. El contrato vigente pasó el lint; la salida también informa que el contrato inválido fue rechazado. |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS. |
| `sh conformance/lint.sh` | 0 | PASS. El contrato vigente pasó y el inválido fue rechazado. |
| `python3 .dcl/dcl.py doc-check` (perfil completo, admitido antes de QA) | 0 | PASS. |

### Hallazgos

- Ninguno. H1 de la revisión previa queda resuelto: `conformance/lint.sh:15-33` ejecuta el caso inválido y la salida adjunta confirma que fue rechazado.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos en esta revisión. Los resultados y códigos de salida de Suites corresponden a las salidas adjuntas por el runner.
- Ningún punto de aceptación quedó sin verificar; no se propone gate adicional.

C1: PASS

```json
{
  "dcl": "qa/1",
  "veredicto": "PASS",
  "criterios": [
    {
      "id": "C1",
      "resultado": "PASS",
      "responsable": "ninguno",
      "evidencia": "`sh conformance/lint.sh` (código 0): salida adjunta confirma que pasa el contrato vigente y rechaza el inválido; `conformance/lint.sh:15-33` implementa ambas comprobaciones.",
      "accion": "Ninguna."
    }
  ],
  "hallazgos": [
    {
      "id": "H1",
      "criterio": "C1",
      "bloqueante": true,
      "responsable": "constructor",
      "detalle": "La revisión previa reportó que no había evidencia del caso inválido. La corrección está resuelta: `conformance/lint.sh:15-33` ejecuta ese caso y la salida adjunta confirma su rechazo.",
      "estado": "resuelto"
    }
  ]
}
```
