## Veredicto: PASS

**Tarea:** ARS-1-V  
**Revisión:** 2  
**Baseline revisado:** `7baccce568fb9f15928c46655305883e4f5dd686..881e29b28d19cfac9e70250e1d855db139c090de`  
**Alcance:** `docs/dominio.md` y `scripts/check-dominio.sh`: siete secciones, cinco entidades como subsecciones, roles, campos requeridos y ruta de archivo opcional.

### Contexto recibido

- Plan y aceptación: el script acepta una ruta opcional (por defecto `docs/dominio.md`) y valida las secciones, entidades, roles y campos indicados.
- Diff y baseline: diff recibido para `docs/dominio.md` y `scripts/check-dominio.sh`; baseline y SHA final según el paquete entregado.
- Contexto adicional del entorno QA: revisión correctiva. El hallazgo anterior H1 señalaba que la búsqueda de roles no era literal y fiable.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `scripts/check-dominio.sh` acepta una ruta opcional (por defecto `docs/dominio.md`) y solo devuelve 0 si contiene las siete secciones, las cinco entidades como subsecciones `###`, `admin` y `user` en Roles and permissions, `price_cents` y `actor_id`. | El runner informa que `sh scripts/check-dominio.sh docs/dominio.md` terminó con código 0 y sin salida, y que `! sh scripts/check-dominio.sh /dev/null` terminó con código 0 mostrando el error de archivo vacío. En `scripts/check-dominio.sh:19-22`, la comprobación de roles construye cada nombre y usa `grep -Fq`; las secciones, entidades y campos se comprueban en las líneas 8-17 y 24-26. El diff corrige la búsqueda literal señalada en H1. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh scripts/check-dominio.sh docs/dominio.md && ! sh scripts/check-dominio.sh /dev/null` | 0 | PASS según el runner. |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS según el runner; cubierto por el perfil completo. |
| `sh scripts/check-dominio.sh docs/dominio.md` | 0 | PASS; sin salida. |
| `! sh scripts/check-dominio.sh /dev/null` | 0 | PASS; salida: `check-dominio: missing or empty file: /dev/null`. |

### Hallazgos

- H1, de la revisión previa: resuelto. En `scripts/check-dominio.sh:19-22`, los nombres de rol se buscan con `grep -Fq` usando una variable `needle`; el diff reemplaza la construcción anterior que motivó el hallazgo.

## Observaciones no bloqueantes

- Las salidas adjuntas no demuestran por separado que la ruta predeterminada funcione ni que el script falle al faltar cada sección, entidad, rol o campo. El criterio pasa por el código visible y las pruebas adjuntas del documento completo y del archivo vacío; esos casos adicionales quedan pendientes de verificación.

## Límites y gates pendientes

- No se ejecutaron comandos durante esta revisión. Los códigos y resultados de Suites proceden de las salidas adjuntas por el runner.
- Se propone el gate `V01-VERIFY` para comprobar la ruta predeterminada y documentos a los que les falte cada sección, entidad, rol o campo requerido.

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
      "evidencia": "sh scripts/check-dominio.sh docs/dominio.md: código 0, sin salida; ! sh scripts/check-dominio.sh /dev/null: código 0, con error de archivo vacío. scripts/check-dominio.sh:19-22 usa grep -Fq para buscar literalmente ambos roles; líneas 8-17 y 24-26 comprueban secciones, entidades y campos.",
      "accion": "Ninguna."
    }
  ],
  "hallazgos": [
    {
      "id": "H1",
      "criterio": "C1",
      "bloqueante": true,
      "responsable": "constructor",
      "detalle": "Resuelto: scripts/check-dominio.sh:19-22 ahora construye cada nombre de rol y lo busca con grep -Fq."
    }
  ],
  "gates_pendientes": [
    {
      "id": "V01-VERIFY",
      "detalle": "Comprobar la ruta predeterminada y documentos a los que les falte cada sección, entidad, rol o campo requerido."
    }
  ],
  "comandos_no_ejecutados": [
    "python3 .dcl/dcl.py doc-check && sh scripts/check-dominio.sh docs/dominio.md && ! sh scripts/check-dominio.sh /dev/null",
    "python3 .dcl/dcl.py doc-check",
    "sh scripts/check-dominio.sh docs/dominio.md",
    "! sh scripts/check-dominio.sh /dev/null"
  ],
  "limites": "Esta revisión no ejecutó comandos. Los códigos y resultados proceden de las salidas adjuntas por el runner. No hay pruebas adjuntas separadas para la ruta predeterminada ni para la ausencia individual de cada requisito."
}
```
