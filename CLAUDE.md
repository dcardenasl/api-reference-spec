# api-reference-spec

(describe el proyecto en una línea)

## Arranque en frío

Lee en este orden y no empieces a trabajar antes:

1. `ROADMAP.md`: qué versión toca y cuál es la siguiente.
2. `TASKS.md`: la cola activa y los gates abiertos.
3. El plan de la versión en curso (`docs/plan/`), solo si hay una cola activa.

`ARCHIVES.md` no se carga completo: lee el índice y la sección que necesites.

## Proceso (kit DCL)

- Protocolos en `docs/protocols/`: roadmap, trabajo, release, presupuesto de GitHub Actions y reglas de commit.
- Carriles: S (arreglo), M (mejora acotada), L (versión). El Planificador propone, David confirma.
- Una tarea, un commit; el mensaje es la flecha `→` de la tarea. Una sola línea, en inglés.
- Todo el trabajo va a `dev`. `main` solo recibe el PR del flujo de release.
- David decide orden y alcance. Ante la duda, una pregunta con una recomendación.
- Verifica antes de afirmar: `dcl doc-check` y las suites del perfil deben estar en verde.

## Idioma

Documentos de trabajo en español neutro (tú). Documentos públicos, README, CHANGELOG, código y commits en inglés.

## Comandos



## Pruebas en el sandbox del runner

Las pruebas de aceptación corren con `sandbox-exec`: un proceso solo puede enviarse señales a sí mismo (`kill` a otro
proceso, incluso a un hijo, responde «Operation not permitted»), `ps` no está disponible y no hay Docker.

- Para limitar el tiempo de un comando, que se programe su propia alarma: `perl -e 'alarm shift; exec @ARGV' 3 CMD ARGS`
  sale con 142 al vencer. Comprobado dentro del sandbox. No sirve un vigilante que mate a otro proceso.
- Los procesos nietos siguen vivos tras la alarma: que no hereden la tubería que la prueba está leyendo.
