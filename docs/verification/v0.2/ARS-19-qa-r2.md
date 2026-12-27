## Veredicto: PASS

**Tarea:** ARS-19  
**Revisión:** 2  
**Baseline revisado:** `5adaf3fc7425367ce511c26df379c6d45ffd9f58..cf4273ac09d4d481b380dd1fd0ec547a42315800`  
**Alcance:** Revisión correctiva del diff de ARS-19, sus cinco criterios de aceptación y las salidas adjuntas por el runner.

### Contexto recibido

- Plan y aceptación: `docs/plan/2026-12-27-v0.2-implementacion.md`; criterios C1–C5 del paquete.
- Diff y baseline: diff de ARS-19; baseline inicial `5adaf3fc7425367ce511c26df379c6d45ffd9f58`; SHA revisado `cf4273ac09d4d481b380dd1fd0ec547a42315800`.
- Contexto adicional del entorno QA: informe de revisión 1. H1/C4 quedó pendiente porque no se podía inspeccionar la aserción de `auth.hurl`. En esta revisión, el diff añade comprobaciones por bloque en la aceptación para verificar las aserciones de ambos escenarios.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | The domain doc and openapi say only names are trimmed, not description or sku; a hurl scenario checks it. | `conformance/acceptance/ars-19.sh:10` exige los casos de descripción y SKU; `conformance/hurl/catalogo.hurl:541-572` envía y compara la descripción con espacios, comprueba que el nombre queda recortado y que el SKU con espacios da `invalid_format`. El diff documenta estas reglas en `docs/dominio.md` y `openapi/catalog.yaml`. Salida adjunta: aceptación, código 0, `acceptance: ok`. | PASS | no |
| C2 | Body category_id: non-UUID is invalid_format, unknown is unknown_reference; on create absent, null or empty is required; hurl checks each. | `conformance/acceptance/ars-19.sh:10` exige los casos; `conformance/hurl/catalogo.hurl:609-660` comprueba no UUID, null, vacío y UUID desconocido con sus códigos. El diff documenta las reglas en `docs/dominio.md` y `openapi/catalog.yaml`. Salida adjunta: aceptación, código 0, `acceptance: ok`. | PASS | no |
| C3 | q takes at most 200 characters, else 422 too_long; docs, openapi and hurl scenarios at 200 and 201 agree. | `conformance/acceptance/ars-19.sh:10-11` exige entradas de 200 y 201 caracteres y al menos tres aserciones `too_long`; `conformance/hurl/catalogo.hurl:687-741` prueba ambas longitudes en categorías, productos y usuarios. La documentación correspondiente está en `docs/dominio.md` y `openapi/common.yaml`. Salida adjunta: aceptación, código 0, `acceptance: ok`. | PASS | no |
| C4 | Unknown refresh is 401, malformed login email is invalid_format, WWW-Authenticate is exactly Bearer: written and checked. | `conformance/acceptance/ars-19.sh:13` exige los escenarios y la comparación exacta de `WWW-Authenticate`; `conformance/acceptance/ars-19.sh:17-18` verifica que el bloque de refresh desconocido contiene `HTTP 401` y `header "WWW-Authenticate" == "Bearer"`, y que el bloque de login con email mal formado contiene `HTTP 422` y la aserción `email`/`invalid_format`. El diff de `openapi/auth.yaml` documenta el formato de email y el 401 de refresh. Salida adjunta: aceptación, código 0, `acceptance: ok`. | PASS | no |
| C5 | The CHANGELOG records the new rules. | `conformance/acceptance/ars-19.sh:7` exige las reglas en `CHANGELOG.md`; `CHANGELOG.md:8-11` las registra. Salida adjunta: aceptación, código 0, `acceptance: ok`. | PASS | no |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && sh conformance/acceptance/ars-19.sh` | 0 | PASS; `acceptance: ok` |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS; cubierto por el perfil completo, admitido antes de QA |

### Hallazgos

- **H1 — resuelto; C4.** El informe de revisión 1 señaló que no había evidencia inspeccionable para las aserciones de refresh desconocido y email mal formado. El diff actual añade comprobaciones específicas por bloque en `conformance/acceptance/ars-19.sh:17-18`, que exigen el estado HTTP y la aserción correspondiente. La aceptación adjunta pasó. No se requiere cambio adicional.

## Observaciones no bloqueantes

- Ninguna.

## Límites y gates pendientes

- No se ejecutaron comandos en esta revisión. Se registran las salidas proporcionadas por el runner.
- No quedan puntos de aceptación sin verificar; no se propone gate `Vxx-VERIFY`.

C1: PASS  
C2: PASS  
C3: PASS  
C4: PASS  
C5: PASS

```json
{"dcl":"qa/1","veredicto":"PASS","criterios":[{"id":"C1","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-19.sh:10 y conformance/hurl/catalogo.hurl:541-572 comprueban nombre recortado, descripción conservada con espacios y SKU con espacios inválido; aceptación adjunta: código 0, acceptance: ok.","accion":"ninguna"},{"id":"C2","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-19.sh:10 y conformance/hurl/catalogo.hurl:609-660 comprueban no UUID, null, vacío y UUID desconocido con los códigos esperados; aceptación adjunta: código 0, acceptance: ok.","accion":"ninguna"},{"id":"C3","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-19.sh:10-11 y conformance/hurl/catalogo.hurl:687-741 comprueban 200 y 201 caracteres en las tres listas y too_long para 201; aceptación adjunta: código 0, acceptance: ok.","accion":"ninguna"},{"id":"C4","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-19.sh:17-18 exige en los bloques de refresh desconocido y login con email mal formado los estados HTTP y las aserciones de WWW-Authenticate Bearer e invalid_format; aceptación adjunta: código 0, acceptance: ok.","accion":"ninguna"},{"id":"C5","resultado":"PASS","responsable":"ninguno","evidencia":"conformance/acceptance/ars-19.sh:7 comprueba las reglas registradas en CHANGELOG.md:8-11; aceptación adjunta: código 0, acceptance: ok.","accion":"ninguna"}],"hallazgos":[{"id":"H1","criterio":"C4","bloqueante":true,"responsable":"constructor","detalle":"Resuelto: conformance/acceptance/ars-19.sh:17-18 comprueba por bloque HTTP 401 y WWW-Authenticate exactamente Bearer para refresh desconocido, y HTTP 422 con email invalid_format para login mal formado.","estado":"resuelto"}]}
```
