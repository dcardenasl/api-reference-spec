## Veredicto: PASS

**Tarea:** ARS-15  
**Revisión:** 1  
**Baseline revisado:** `f1b1d817a300928dcad0c5d91d2fbb642c307e21..3a47bf9be76d9c0d69175453431f538f0464af8b`  
**Alcance:** Cambios de `conformance/hurl/` y `CHANGELOG.md` incluidos en el paquete.

### Contexto recibido

- Plan y aceptación: ARS-15; corregir aserciones sobre rutas `errors` filtradas y documentar el cambio en Unreleased.
- Diff y baseline: diff entregado por el runner, desde `f1b1d817a300928dcad0c5d91d2fbb642c307e21` hasta `3a47bf9be76d9c0d69175453431f538f0464af8b`.
- Contexto adicional del entorno QA: ninguno.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | Hurl devuelve un único match filtrado como escalar: cada aserción `.code` en rutas `errors` filtradas usa `==` en lugar de `includes`, conservando el campo y el código. | `sh conformance/acceptance/ars-15.sh c1` — código 0, PASS según el runner. El diff cambia las aserciones `.code` filtradas a `==` y conserva los campos y códigos; por ejemplo, `conformance/hurl/catalogo.hurl` cambia `$.errors[?(@.field=='name')].code` a `== "required"`. | PASS | no |
| C2 | Ninguna ruta filtrada usa `count`: `count == 1` pasa a `exists` y `count == 0` a `not exists`. | `sh conformance/acceptance/ars-15.sh c2` — código 0, PASS según el runner. El diff reemplaza las comprobaciones de conteo filtradas por `exists` en `conformance/hurl/auth.hurl` y por `not exists` en `conformance/hurl/auditoria.hurl`. | PASS | no |
| C3 | No se elimina ninguna aserción, los archivos siguen parseando y `CHANGELOG.md` registra la corrección bajo Unreleased. | `sh conformance/acceptance/ars-15.sh c3` — código 0, PASS según el runner. El diff muestra sustituciones de operadores que conservan las aserciones y añade la nota bajo `## [Unreleased]` en `CHANGELOG.md`. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS, según la salida adjunta del runner; cubierto por el perfil completo. |
| `sh conformance/acceptance/ars-15.sh c1` | 0 | PASS, sin salida. |
| `sh conformance/acceptance/ars-15.sh c2` | 0 | PASS, sin salida. |
| `sh conformance/acceptance/ars-15.sh c3` | 0 | PASS, sin salida. |

### Hallazgos

- Ninguno.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos durante esta revisión. Las suites y sus códigos de salida se registran según las salidas adjuntas del runner.
- No quedan puntos de aceptación sin verificar; no se propone ningún gate `Vxx-VERIFY`.

C1: PASS  
C2: PASS  
C3: PASS

```json
{"dcl":"qa/1","veredicto":"PASS","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"sh conformance/acceptance/ars-15.sh c1 — código 0, PASS según el runner; conformance/hurl/catalogo.hurl conserva el campo y código y compara el valor escalar con ==.","accion":"ninguna"},{"id":"C2","resultado":"PASS","responsable":"ninguno","evidencia":"sh conformance/acceptance/ars-15.sh c2 — código 0, PASS según el runner; el diff cambia count == 1 a exists y count == 0 a not exists en rutas filtradas.","accion":"ninguna"},{"id":"C3","resultado":"PASS","responsable":"ninguno","evidencia":"sh conformance/acceptance/ars-15.sh c3 — código 0, PASS según el runner; el diff conserva las aserciones y añade la nota bajo Unreleased en CHANGELOG.md.","accion":"ninguna"}],"hallazgos":[]}
```
