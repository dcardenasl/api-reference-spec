## Veredicto: PASS

**Tarea:** ARS-12-R  
**Revisión:** 2  
**Baseline revisado:** `4f8f31148448cb563b38c536ac78b00bdc5535be`  
**Alcance:** Script de cobertura, menciones en ambos README y aceptación adjunta.

### Contexto recibido

- Plan y aceptación: ARS-12-R; C1 exige cobertura 26/26, errores nombrados para operaciones sin escenario o marcadores sin operación, `--help` y menciones en ambos README.
- Diff y baseline: diff entregado para `README.md`, `conformance/README.md` y `conformance/coverage.sh`; SHA revisado `4f8f31148448cb563b38c536ac78b00bdc5535be`.
- Contexto adicional del entorno QA: revisión previa 1 registró H1 por IDs de operación duplicados ocultos al deduplicar. La corrección incorpora detección de IDs de operación duplicados; README permite escenarios con marcadores repetidos.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `coverage.sh` reporta 26/26 y sale 0; sale 1 nombrando cualquier operación sin escenario o marcador sin operación; admite `--help`; ambos README lo mencionan. | `sh conformance/acceptance/ars-12.sh` — salida adjunta: código 0, `acceptance: ok`. El contenido de la prueba y sus aserciones no se adjuntó. En el diff, `conformance/coverage.sh:20-24` implementa `--help`; `conformance/coverage.sh:31-39` calcula y nombra operaciones sin escenario, marcadores sin operación e IDs de operación duplicados; `conformance/coverage.sh:41-43` devuelve error si encuentra esos casos. `README.md:4-6` y `conformance/README.md:48-59` documentan el comando. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS |
| `sh conformance/acceptance/ars-12.sh` | 0 | `acceptance: ok` |

### Hallazgos

- H1, revisión previa, C1: resuelto. La versión revisada detecta y reporta IDs duplicados de operación en `conformance/coverage.sh:31`, `conformance/coverage.sh:37` y `conformance/coverage.sh:41-43`. Los marcadores repetidos entre escenarios se describen como permitidos en `conformance/README.md:57`.

## Observaciones no bloqueantes

- El paquete no incluye `conformance/acceptance/ars-12.sh`; por ello no se pueden citar el nombre de cada prueba ni sus líneas `assert`. La salida adjunta sí registra que la aceptación terminó con código 0 y `acceptance: ok`.

## Límites y gates pendientes

- No se ejecutaron comandos en esta revisión. Se registran las salidas adjuntas del runner.
- No se propone gate: el punto pendiente de la revisión previa sobre IDs duplicados queda corregido en el diff y la aceptación adjunta pasó.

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
      "evidencia": "sh conformance/acceptance/ars-12.sh — salida adjunta: código 0, acceptance: ok. El diff implementa --help, reporta operaciones sin escenario, marcadores sin operación e IDs de operación duplicados, y ambos README mencionan coverage.sh; no se adjuntó el contenido de la prueba ni sus aserciones.",
      "accion": "ninguno"
    }
  ],
  "hallazgos": [
    {
      "id": "H1",
      "criterio": "C1",
      "bloqueante": false,
      "responsable": "ninguno",
      "detalle": "resuelto: conformance/coverage.sh detecta IDs de operación duplicados; conformance/README.md aclara que varios escenarios pueden compartir marcador."
    }
  ]
}
```
