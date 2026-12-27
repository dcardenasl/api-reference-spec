# api-reference-spec: Tareas

Contiene las colas activas y las colas preparadas para versiones planificadas. Lo completado vive en [ARCHIVES.md](ARCHIVES.md).
Reglas en el [protocolo de trabajo](docs/protocols/protocolo-trabajo.md).

## Siguiente paso

v0.2.0 aprobada para publicar. David decide la próxima entrega.

## Cola activa

Vacía. Las colas de v0.1 y v0.2 están archivadas en [ARCHIVES.md](ARCHIVES.md).

## Versiones planificadas

Las versiones aprobadas cuyo plan está listo pueden tener una cola preparada aquí. No es ejecutable hasta que David apruebe iniciar la versión y se cumplan sus dependencias.

<!-- Formato de una cola:

### v0.1: <entrega>

Plan: docs/plan/<fecha>-v0.1-implementacion.md · ADR: docs/adr/0001-<tema>.md · Roadmap: ROADMAP.md

- [ ] **ABC-1: Título corto.** Depende de: nada. Casos: C1, C2. Archivos: src/...
      → feat(scope): subject in english
-->

## Gates externos abiertos

Verificaciones que no se pudieron ejecutar. Se cierran solo con evidencia escrita.
Revisión en cada release con `dcl gate-report`.

- [ ] **V01-COBERTURA: Reglas del Anexo A sin escenario.** **Pendiente, sin evidencia:** observaciones O-5 y O-6 del
  informe de v0.1. Se cierra con escenarios ejecutados contra v0.2 o con su paso a la Reserva por decisión de David.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.
- [ ] **V01-SCRIPTS: Diferencias de los scripts con la guía del plan.** **Pendiente, sin evidencia:** espera de salud de
  `run.sh`, contraseña en la línea de comandos, `HURL_BIN` y `lint.sh --self-test` (O-7 a O-9 del informe). Se cierra con
  los cambios o con la enmienda del plan.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.

<!-- Formato de un gate:

- [ ] **V01-VERIFY: Qué falta verificar.** **Pendiente, sin evidencia:** motivo y cómo se cerrará.
-->
