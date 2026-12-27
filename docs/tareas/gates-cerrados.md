# Gates cerrados

- [x] **V01-SUITE-REAL: Ejecutar la suite contra una implementación.** Motivo original: las tres referencias
  ejecutan la suite en sus repositorios, pero esta spec no tiene aún la salida adjunta.
  Se cierra cuando una referencia pase `sh conformance/run.sh <BASE_URL>` con código 0 y la salida se adjunte en `docs/verification/`.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1. Cerrado: 2026-12-27. Evidencia: `docs/verification/v0.2.md`.

- [x] **V01-ANEXO-ACLARAR: Puntos que el Anexo A no fija.** Motivo original: ruta de health, refresh
  desconocido, email mal formado en login, máximo de `q` y `WWW-Authenticate` comparado de forma exacta. Se cierra con
  la decisión de David antes de v0.2.
  Tipo: verificacion. Dueño: David. Abierto: v0.1. Cerrado: 2026-12-27. Evidencia: `docs/verification/v0.2.md`.
