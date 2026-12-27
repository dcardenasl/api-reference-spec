## Veredicto: PASS

**Tarea:** ARS-24  
**Revisión:** independiente  
**Baseline revisado:** `39b1558030fda336ed63cd8e203279e935f66259..38c2e6c15a99be619cadc9d157ab9f030399cc94`  
**Alcance:** Cambio del SKU con espacios en las pruebas de creación y actualización; comprobaciones ARS-24 y ARS-19.

### Contexto recibido

- Plan y aceptación: El SKU enviado en creación y actualización debe tener como máximo 40 caracteres, de modo que el error de SKU sea `invalid_format`; las comprobaciones ARS-19 deben seguir pasando.
- Diff y baseline: Diff recibido contra el baseline automático `39b1558030fda336ed63cd8e203279e935f66259`, revisado en el SHA `38c2e6c15a99be619cadc9d157ab9f030399cc94`.
- Contexto adicional del entorno QA: Paquete limpio del runner; no se ejecutaron comandos durante esta revisión.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | El SKU con espacios enviado en creación y actualización tiene como máximo 40 caracteres, por lo que `invalid_format` es el único error de SKU, y `ars-24.sh` comprueba esa longitud. | `sh conformance/acceptance/ars-24.sh`, código 0, `acceptance: ok` (salida del runner). La aserción `conformance/acceptance/ars-24.sh:5` exige dos apariciones de `" pad-{{token}} "`; `:7` verifica que `token` captura 8 caracteres hexadecimales; `:8-10` sustituye el token por ocho caracteres y comprueba que la longitud no supere 40. En `conformance/hurl/catalogo.hurl:576` y `:592` se usa ese SKU en creación y actualización; las respuestas esperan HTTP 422 e `invalid_format` en `:584-586` y `:595-597`. | PASS | no |
| C2 | Las comprobaciones ARS-19 siguen pasando con el nuevo valor. | `sh conformance/acceptance/ars-19.sh`, código 0, `acceptance: ok` (salida del runner). La aserción `conformance/acceptance/ars-19.sh:10` requiere `"sku": " pad-{{token}} "` en el Hurl; la salida del runner confirma que pasó el conjunto ARS-19. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; el runner indica que quedó cubierto por el perfil completo. |
| `sh conformance/acceptance/ars-24.sh` | 0 | PASS; `acceptance: ok`. |
| `sh conformance/acceptance/ars-19.sh` | 0 | PASS; `acceptance: ok`. |

### Hallazgos

- Ninguno.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos durante esta revisión. Se registran únicamente las salidas adjuntas por el runner; el perfil completo reportado contiene `python3 .dcl/dcl.py doc-check`, código 0.
- No quedan puntos de aceptación sin verificar; no se propone gate `Vxx-VERIFY`.

C1: PASS  
C2: PASS

```dcl.qa/1
{"dcl":"qa/1","veredicto":"PASS","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"sh conformance/acceptance/ars-24.sh, código 0, acceptance: ok (runner); conformance/acceptance/ars-24.sh:5,7-10 comprueba dos usos del SKU, token de 8 hexadecimales y longitud máxima de 40; conformance/hurl/catalogo.hurl:576,584-586,592,595-597 aplica el valor en creación y actualización y espera HTTP 422 con invalid_format.","accion":"Ninguna."},{"id":"C2","resultado":"PASS","responsable":"ninguno","evidencia":"sh conformance/acceptance/ars-19.sh, código 0, acceptance: ok (runner); conformance/acceptance/ars-19.sh:10 exige el nuevo valor en catalogo.hurl.","accion":"Ninguna."}],"hallazgos":[]}
```
