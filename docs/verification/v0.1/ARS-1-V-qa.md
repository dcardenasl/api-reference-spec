## Veredicto: FAIL

**Tarea:** ARS-1-V  
**Revisión:** 1  
**Baseline revisado:** `7baccce568fb9f15928c46655305883e4f5dd686..6d9190fd8fa5e398f55e1cfecd69fd5c245c4dd9`  
**Alcance:** `docs/dominio.md` y `scripts/check-dominio.sh`; comprobación de las siete secciones, cinco entidades, roles, campos requeridos y ruta de archivo opcional.

### Contexto recibido

- Plan y aceptación: ARS-1-V; el script debe aceptar una ruta opcional, usar `docs/dominio.md` por defecto y devolver éxito solo si están presentes los elementos indicados.
- Diff y baseline: diff entregado para los dos archivos del alcance; baseline y SHA final recibidos en el paquete.
- Contexto adicional del entorno QA: paquete limpio de tarea. No se ejecutaron comandos en esta revisión.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `scripts/check-dominio.sh` acepta una ruta opcional (por defecto `docs/dominio.md`) y solo devuelve 0 si contiene las siete secciones, las cinco entidades como subsecciones `###`, `admin` y `user` en Roles and permissions, `price_cents` y `actor_id`. Pruebas: `sh scripts/check-dominio.sh docs/dominio.md`, `! sh scripts/check-dominio.sh /dev/null`. | El runner reporta `sh scripts/check-dominio.sh docs/dominio.md` con código 0 y `! sh scripts/check-dominio.sh /dev/null` con código 0; el segundo muestra `check-dominio: missing or empty file: /dev/null`. El diff muestra comprobaciones para secciones y entidades en `scripts/check-dominio.sh:9-14`, roles en `scripts/check-dominio.sh:16-18` y campos en `scripts/check-dominio.sh:20-22`. Sin embargo, la comprobación de roles usa `grep -q "\`$r\`"`: en comillas dobles, las barras invertidas delante de acentos graves permiten que estos se interpreten como sustitución de comando; el contenido de `roles` se comprueba con una expresión que no es una búsqueda literal fiable. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; cubierto por el perfil completo, según el paquete. |
| `sh scripts/check-dominio.sh docs/dominio.md` | 0 | PASS; sin salida. |
| `! sh scripts/check-dominio.sh /dev/null` | 0 | PASS; salida: `check-dominio: missing or empty file: /dev/null`. |

### Hallazgos

- **Bloqueante, C1.** Evidencia: `scripts/check-dominio.sh:18`. La expresión de `grep` para comprobar los nombres de roles no realiza una búsqueda literal segura de `` `admin` `` y `` `user` ``: las comillas invertidas escapadas dentro de comillas dobles pueden activar sustitución de comando. Las pruebas adjuntas solo muestran el documento completo y el archivo vacío; no demuestran que el control de roles detecte su ausencia. Impacto: el script puede no validar el requisito de roles como afirma la aceptación. **Siguiente acción: el Constructor** debe corregir la búsqueda literal y aportar una comprobación que falle cuando falte cualquiera de los dos roles.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos durante esta revisión; se registran únicamente las salidas adjuntas por el runner.
- El plan no aporta pruebas separadas para ruta predeterminada ni documentos inválidos a los que se quite cada sección, entidad, rol o campo. Se propone el gate `V01-VERIFY` para comprobar esos casos de ausencia, incluida la ruta predeterminada.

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
      "evidencia": "scripts/check-dominio.sh:18: la búsqueda de roles con acentos graves escapados dentro de comillas dobles no verifica de forma literal y fiable que admin y user estén presentes; las salidas adjuntas solo prueban el documento completo y /dev/null.",
      "accion": "Corregir la búsqueda literal de ambos roles y aportar una comprobación que falle si falta cualquiera."
    }
  ],
  "hallazgos": [
    {
      "id": "H1",
      "criterio": "C1",
      "bloqueante": true,
      "responsable": "constructor",
      "detalle": "scripts/check-dominio.sh:18 no valida de forma literal y fiable la presencia de admin y user; corregir la búsqueda y comprobar casos donde falte cada rol."
    }
  ],
  "gates_pendientes": [
    {
      "id": "V01-VERIFY",
      "detalle": "Comprobar la ruta predeterminada y documentos a los que les falte cada sección, entidad, rol o campo requerido."
    }
  ],
  "comandos_no_ejecutados": [
    "python3 .dcl/dcl.py doc-check",
    "sh scripts/check-dominio.sh docs/dominio.md",
    "! sh scripts/check-dominio.sh /dev/null"
  ],
  "limites": "Esta revisión no ejecutó comandos. Los códigos y resultados de Suites proceden de las salidas adjuntas por el runner."
}
```
