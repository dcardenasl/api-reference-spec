## Veredicto: FAIL

**Tarea:** ARS-1  
**Revisión:** 1  
**Baseline revisado:** `0f98b228cffe25fdd76cfe87c4b9fd4942711e79..aa6b3302f60ed68924ae8d5736b071c2aa984503`  
**Alcance:** revisión del documento de dominio `docs/dominio.md` frente al criterio C1.

### Contexto recibido

- Plan y aceptación: [plan v0.1](docs/plan/2026-12-21-v0.1-implementacion.md); C1 exige definir entidades, campos, reglas y roles `admin` y `user`.
- Diff y baseline: archivo nuevo `docs/dominio.md`; baseline inicial `0f98b228cffe25fdd76cfe87c4b9fd4942711e79`, SHA revisado `aa6b3302f60ed68924ae8d5736b071c2aa984503`.
- Contexto adicional del entorno QA: ninguno.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | El documento define entidades, campos, reglas y los roles admin y user. Pruebas: `grep -q 'admin' docs/dominio.md && grep -q 'audit' docs/dominio.md`. | `grep -q 'admin' docs/dominio.md` y `grep -q 'audit' docs/dominio.md`: el runner informa código 0 para ambas; comprueban la presencia de esas palabras, pero no que el documento defina las entidades, sus campos y reglas, ni los permisos de ambos roles. El diff sí contiene esas secciones, pero la prueba citada no verifica su contenido. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; el runner informa que está cubierto por el perfil completo. |
| `grep -q 'admin' docs/dominio.md` | 0 | PASS; sin salida. |
| `grep -q 'audit' docs/dominio.md` | 0 | PASS; sin salida. |
| `grep -q 'admin' docs/dominio.md && grep -q 'audit' docs/dominio.md` | 0 | PASS; el runner muestra ambas comprobaciones. |

### Hallazgos

- Bloqueante, C1. Evidencia: `docs/dominio.md:1` — las pruebas de aceptación solo comprueban que aparecen `admin` y `audit`; no comprueban las entidades, los campos, las reglas ni la definición de permisos para los roles. Impacto: la aceptación puede pasar aunque falte parte del contenido exigido. Siguiente acción: el Constructor debe añadir comprobaciones que verifiquen esos requisitos del documento.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No ejecuté comandos. Las suites y sus resultados se recibieron del runner.
- Gate propuesto: `V01-VERIFY`, para verificar que las comprobaciones de aceptación cubren las entidades, campos, reglas y permisos de ambos roles.

C1: FAIL

```json
{"dcl": "qa/1", "veredicto": "FAIL", "criterios": [{"id": "C1", "resultado": "FAIL", "responsable": "constructor", "evidencia": "docs/dominio.md:1 — las pruebas reportadas solo buscan las palabras 'admin' y 'audit'; no comprueban la definición de entidades, campos, reglas ni permisos de ambos roles.", "accion": "Añadir comprobaciones de aceptación que verifiquen explícitamente los requisitos de entidades, campos, reglas y roles admin y user."}], "hallazgos": [{"id": "H1", "criterio": "C1", "bloqueante": true, "responsable": "constructor", "detalle": "La prueba de C1 solo comprueba presencia de dos palabras y no acredita que se definan entidades, campos, reglas y permisos de admin y user; ampliar las comprobaciones de aceptación."}]}
```
