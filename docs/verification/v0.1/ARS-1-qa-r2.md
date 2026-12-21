# Informe de QA de tarea

## Veredicto: FAIL

**Tarea:** ARS-1  
**Revisión:** 2  
**Baseline revisado:** `0f98b228cffe25fdd76cfe87c4b9fd4942711e79..4f1b87f65ab6885e4ed8ea539f20f9a2bd7cdd9b`  
**Alcance:** Revisión de `docs/dominio.md` frente al criterio C1.

### Contexto recibido

- Plan y aceptación: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). C1 pide que el documento defina entidades, campos, reglas y los roles `admin` y `user`.
- Diff y baseline: archivo nuevo `docs/dominio.md`, según el diff recibido; baseline revisado según los SHA del paquete.
- Contexto adicional del entorno QA: revisión correctiva con informe previo. El informe previo registró H1: la comprobación de aceptación solo busca `admin` y `audit` y no comprueba el contenido exigido.

### Criterios de aceptación

| ID | Criterio | Evidencia directa | Resultado | Bloqueante |
|---|---|---|---|---|
| C1 | El documento define entidades, campos, reglas y los roles `admin` y `user`. Prueba indicada: `grep -q 'admin' docs/dominio.md && grep -q 'audit' docs/dominio.md`. | `grep -q 'admin' docs/dominio.md` y `grep -q 'audit' docs/dominio.md` — código 0 según el runner. Estas aserciones solo comprueban la presencia de dos palabras; no verifican que estén definidas las entidades, sus campos, las reglas ni los permisos de ambos roles. El contenido del diff sí incluye esas secciones, pero la prueba no demuestra el criterio completo. | FAIL | sí |

## Suites

| Comando | Código de salida | Resultado observado |
|---|---:|---|
| `python3 .dcl/dcl.py doc-check && grep -q 'admin' docs/dominio.md && grep -q 'audit' docs/dominio.md` | 0 | PASS según el runner. |
| `python3 .dcl/dcl.py doc-check` | 0 | PASS según el runner; cubierto por el perfil completo, admitido antes de QA. |
| `grep -q 'admin' docs/dominio.md` | 0 | PASS; sin salida. |
| `grep -q 'audit' docs/dominio.md` | 0 | PASS; sin salida. |
| `python3 .dcl/dcl.py doc-check` | 0 | Perfil completo: PASS según la cobertura adjunta. |

### Hallazgos

- **Bloqueante, C1.** Evidencia: `docs/dominio.md:1` — las comprobaciones de aceptación reportadas solo buscan `admin` y `audit`; no comprueban que se definan entidades, campos, reglas ni los permisos de ambos roles. Impacto: la aceptación puede pasar sin verificar todos los requisitos de C1. **Siguiente acción: el Constructor debe ampliar las comprobaciones de aceptación para verificar explícitamente esos requisitos.** Se conserva el ID H1 de la revisión anterior; el hallazgo sigue pendiente.

## Observaciones no bloqueantes

- El diff recibido contiene secciones para entidades y sus campos, roles y permisos, reglas de negocio, auditoría y exportaciones. Esto no corrige la brecha entre el criterio completo y las aserciones de aceptación.

## Límites y gates pendientes

- No ejecuté comandos; los códigos y resultados de Suites son los adjuntos por el runner.
- Gate propuesto: `V01-VERIFY`, para verificar que las comprobaciones cubren entidades, campos, reglas y permisos de ambos roles.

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
      "evidencia": "docs/dominio.md:1 — las aserciones reportadas solo buscan 'admin' y 'audit'; no comprueban entidades, campos, reglas ni permisos de ambos roles.",
      "accion": "Ampliar las comprobaciones de aceptación para verificar explícitamente las entidades, sus campos, las reglas y los permisos de admin y user."
    }
  ],
  "hallazgos": [
    {
      "id": "H1",
      "criterio": "C1",
      "bloqueante": true,
      "responsable": "constructor",
      "detalle": "La prueba de C1 solo comprueba la presencia de las palabras 'admin' y 'audit'; no acredita que el documento defina entidades, campos, reglas y permisos de ambos roles."
    }
  ]
}
```
