## Veredicto: FAIL

**Tarea:** ARS-12-R  
**Revisión:** 1  
**Baseline revisado:** `9ba71c6706ddc86397568cf2e95cea0b4538c0e8..0add2908afe6967cec3f46829a2fb2bfc3e276c4`  
**Alcance:** Revisión del script de cobertura, sus menciones en ambos README y la prueba de aceptación adjunta.

### Contexto recibido

- Plan y aceptación: ARS-12-R, según el paquete entregado; cobertura de 26 operaciones, diagnósticos de operaciones sin escenario y marcadores huérfanos, `--help` y menciones en ambos README.
- Diff y baseline: diff entregado para `README.md`, `conformance/README.md` y `conformance/coverage.sh`; SHA revisado `0add2908afe6967cec3f46829a2fb2bfc3e276c4`.
- Contexto adicional del entorno QA: ninguno.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `coverage.sh` reporta 26/26 y sale 0; sale 1 nombrando cualquier operación sin escenario o marcador sin operación; admite `--help`; ambos README lo mencionan. | `sh conformance/acceptance/ars-12.sh` — salida adjunta `acceptance: ok`, código 0. El paquete no incluye el archivo de prueba ni sus aserciones, así que no es posible citar una aserción que demuestre cada parte del criterio. Revisión del diff: `conformance/coverage.sh:31` usa `sort -u`, eliminando duplicados antes de comparar; por ello, una operación duplicada en el contrato o un marcador duplicado no se detecta como inconsistencia. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/acceptance/ars-12.sh` | 0 | Salidas adjuntas: `doc-check` cubierto por el perfil completo; aceptación reportó `acceptance: ok`. |
| `python3 .dcl/dcl.py doc-check` | 0 | Perfil completo, según salida adjunta. |
| `sh conformance/acceptance/ars-12.sh` | 0 | `acceptance: ok`. |

### Hallazgos

- Bloqueante, C1. Evidencia: `conformance/coverage.sh:31`, donde `sort -u` descarta ocurrencias repetidas de operation IDs y marcadores. Esto puede reportar cobertura correcta aunque haya más de una operación o escenario con el mismo ID, ocultando una correspondencia ambigua. **Impacto:** la comprobación no garantiza una correspondencia válida para cada operación y marcador. **Siguiente acción: el Constructor** debe detectar y reportar IDs duplicados, o validar su unicidad antes de deduplicar y comparar.

## Observaciones no bloqueantes

- Ambos README mencionan `coverage.sh` y describen la invocación y el resultado esperado, según el diff recibido.

## Límites y gates pendientes

- No se ejecutaron comandos en esta revisión. Las salidas del runner se registran arriba sin atribuirlas a una ejecución propia.
- El paquete no adjunta el contenido de `conformance/acceptance/ars-12.sh`; no se pueden identificar sus nombres de prueba ni citar líneas `assert` para verificar qué casos cubrió.
- Gate propuesto: `Vxx-VERIFY` para confirmar detección de IDs duplicados en operaciones y marcadores.

C1: FAIL

```json
{
  "dcl": "qa/1",
  "veredicto": "FAIL",
  "criterios": [
    {
      "id": "C1",
      "resultado": "FAIL",
      "responsable": "constructor",
      "evidencia": "conformance/coverage.sh:31 — sort -u elimina IDs repetidos antes de comparar; el criterio requiere comprobar cobertura y correspondencia de operaciones y marcadores.",
      "accion": "Detectar y reportar IDs duplicados en operaciones y marcadores, o validar su unicidad antes de comparar."
    }
  ],
  "hallazgos": [
    {
      "id": "H1",
      "criterio": "C1",
      "bloqueante": true,
      "responsable": "constructor",
      "detalle": "conformance/coverage.sh:31 deduplica operaciones y marcadores, lo que puede ocultar IDs repetidos y una correspondencia ambigua."
    }
  ]
}
```
