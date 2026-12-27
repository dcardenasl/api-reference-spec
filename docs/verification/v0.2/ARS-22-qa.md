# QA de ARS-22

QA independiente de la sesión que implementó y midió: agente `qa` de Claude, modelo Opus, sesión nueva y contexto
limpio (ADR 0035 de dcl-os: mismo proveedor, modelo distinto). El runner no admite una QA de otro proveedor para
trabajo hecho en sesión, porque no hay registro de Constructor.

## Ronda 1: FAIL (commit `2133126`)

- C1 FAIL: la memoria no tenía dispersión (`benchmarks/extras.sh`) y `conformance/acceptance/ars-22.sh` no exigía tag,
  versiones, hardware ni dispersión en los extras.
- C2 PASS: cada informe de conformidad trae la imagen, el SHA del tag, 5 de 5 y `exit_code=0`.

## Ronda 2: PASS (commits `38f1df0` y `044dd9a`)

- C1 PASS: extras con muestras, mediana, mínimo y máximo; la prueba lo exige.

Salida aportada: `sh conformance/acceptance/ars-22.sh`, código 0, `acceptance: ok`. El QA no ejecutó pruebas.

## No verificado

- El QA no comprobó que las imágenes procedan de un clon limpio de los tags. La sesión las construyó así (`git clone
  --branch v0.2.0`), y los SHA coinciden con `git rev-list -n1 v0.2.0` de cada repositorio.
- La causa de la variación del arranque en frío y de la dispersión de la latencia.
- `benchmarks/extras.sh` no lee los errores HTTP de la carga que usa para muestrear memoria.
