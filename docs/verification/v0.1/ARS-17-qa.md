## Veredicto: PASS

**Tarea:** ARS-17  
**Revisión:** 1  
**Baseline revisado:** `f5780eec9ea1570fcd9f2ce1df1e3ae6ca3fad27..5938d8dfd38b541ed4c7c3061b245ac6ff9691f3`  
**Alcance:** Documentación y contrato OpenAPI de nombres recortados, registro en CHANGELOG y pruebas Hurl de creación, actualización, nombres vacíos, longitud máxima y duplicados de categorías.

### Contexto recibido

- Plan y aceptación: ARS-17; los dos criterios de la matriz entregada.
- Diff y baseline: diff adjunto contra `f5780eec9ea1570fcd9f2ce1df1e3ae6ca3fad27`; SHA revisado `5938d8dfd38b541ed4c7c3061b245ac6ff9691f3`.
- Contexto adicional del entorno QA: ninguno.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | `docs/dominio.md` y `openapi/catalog.yaml` indican que los nombres de categorías y productos se miden y almacenan después de recortar espacios; CHANGELOG lo registra. | `conformance/acceptance/ars-17.sh:4-6`: `need_str` comprueba las afirmaciones en dominio, OpenAPI y CHANGELOG. El diff actualiza las reglas de nombre en `docs/dominio.md:40,53,119-120`, las descripciones de operaciones y esquemas en `openapi/catalog.yaml`, y la entrada de CHANGELOG. El runner adjunta `sh conformance/acceptance/ars-17.sh` con código 0 y `acceptance: ok`. | PASS | no |
| C2 | `catalogo.hurl` comprueba creación y actualización recortadas, nombre vacío 422, máximo con espacios aceptado y categoría duplicada con espacios 409. | `conformance/acceptance/ars-17.sh:8`: `need_str` exige los casos Hurl de creación recortada, duplicado, nombre vacío, respuestas de creación/actualización de producto recortadas y los patrones de longitud máxima. En `conformance/hurl/catalogo.hurl`, las aserciones verifican el nombre devuelto tras crear y actualizar categoría y producto, respuestas 422 para nombres vacíos, respuesta 409 para categoría duplicada y nombres máximos recortados (bloque añadido del diff, aproximadamente líneas 214-384). El runner adjunta `sh conformance/acceptance/ars-17.sh` con código 0 y `acceptance: ok`. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; cubierto por el perfil completo, admitido antes de QA. |
| `sh conformance/acceptance/ars-17.sh` | 0 | PASS; `acceptance: ok`. |

### Hallazgos

- Ninguno.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos durante esta revisión. Se registran únicamente las salidas adjuntas por el runner.
- Ningún punto de aceptación quedó sin verificar; no se propone gate `Vxx-VERIFY`.

C1: PASS  
C2: PASS

```dcl.qa/1
{"dcl":"qa/1","veredicto":"PASS","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-17.sh:4-6 comprueba las afirmaciones de docs/dominio.md, openapi/catalog.yaml y CHANGELOG.md; el runner adjunta el comando sh con código 0 y acceptance: ok.","accion":"ninguno"},{"id":"C2","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-17.sh:8 comprueba que catalogo.hurl contiene las solicitudes y aserciones de recorte, 422, longitud máxima y duplicado 409; el runner adjunta el comando sh con código 0 y acceptance: ok.","accion":"ninguno"}],"hallazgos":[]}
```
