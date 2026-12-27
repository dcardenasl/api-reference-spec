# ARS-22: medición de las tres referencias

Fecha: 2026-12-27. Método: ADR 0003. Arnés en el commit `2c4d6b5`. Medición ejecutada en la sesión, porque el
sandbox del runner no accede a Docker; David pidió empezarla.

## Qué se midió

| App | Tag | SHA |
|---|---|---|
| Spring Boot | v0.2.0 | `33c994bc2ed7ec1b2006965e6f81995b7663880b` |
| NestJS | v0.2.0 | `8ecb8afbb7b1523866a0f535035fdc5f548c23ec` |
| Laravel | v0.2.0 | `16071bada4ff71a061c9c16ceaf0fcafea1df526` |

Imágenes construidas desde un clon limpio en cada tag. Las tres pasan la conformidad 5 de 5 dentro de su imagen
(`conformance-image-<app>.txt`). Máquina: Apple M1 Pro, Docker 20.10.24 con 4 CPU y 7,7 GB. Resultados crudos en
`benchmarks/results/`.

## Cambios al arnés durante ARS-22

- La imagen de Laravel arranca el worker como un rol aparte y el arnés no lo arrancaba. La exportación quedaba en
  `pending`. Ahora corre dentro del contenedor de la API y comparte sus límites.
- Las tasas fijas por defecto saturaban a Laravel (100 creaciones por segundo pedidas, unas 70 atendidas). Se midió
  primero la concurrencia fija y la tasa de cada escenario es la mitad de la mediana de la app más lenta, redondeada
  hacia abajo: salud 750, listado 40, creación 35 y login 4 peticiones por segundo.

## Rendimiento a concurrencia fija (20 usuarios, peticiones por segundo, mediana)

| Escenario | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Salud | 15014 | 14943 | 1512 |
| Listado | 2556 | 2156 | 80 |
| Creación | 2120 (inconcluso, CV 42 %) | 1001 (inconcluso, CV 22 %) | 74 (inconcluso, CV 23 %) |
| Login | 22 | 10 | 8 |

## Latencia a tasa fija (p95 en ms, mediana)

Entre paréntesis, el coeficiente de variación. Sobre 15 % el resultado es inconcluso y la mediana no se compara.

| Escenario | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Salud | inconcluso (61 %) | inconcluso (84 %) | inconcluso (133 %) |
| Listado | inconcluso (46 %) | inconcluso (73 %) | inconcluso (76 %) |
| Creación | inconcluso (79 %) | inconcluso (57 %) | inconcluso (78 %) |
| Login | 96 (7 %) | inconcluso (22 %) | inconcluso (16 %) |

## Otras cifras

| Cifra | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Tamaño de imagen (MB) | 419 | 861 | 655 |
| Arranque en frío, mediana (s) | 5,54 | 1,74 | 1,04 |
| Memoria en reposo (MiB) | 304 | 76 | 69 |
| Memoria bajo carga, máximo muestreado (MiB) | 366 | 124 | 106 |
| Exportar 1000 productos, mediana (s) | 0,79 | 0,78 | 3 |

## Límites de la medición

- Un portátil con Docker da valores relativos a esa máquina. Durante la campaña seguían encendidos dos contenedores
  ajenos (MySQL y phpMyAdmin), el equipo estaba en uso normal (David lo tiene siempre en uso) y no se registró la
  carga del sistema, así que no se sabe qué causó la dispersión. David decidió no repetir la medición.
- Lo probable, sin comprobar, es que con latencias de pocos milisegundos un ruido pequeño dispare el coeficiente de
  variación.
- En salud, Spring Boot y NestJS quedan casi iguales cerca de 15000 peticiones por segundo. Es probable que el límite
  sea el generador de carga (1 CPU); no se comprobó.
- En el listado, con Laravel, PostgreSQL usa el 100 % de su CPU y la API el 50 % (muestra puntual). Laravel abre una
  conexión por petición; que sea la causa no se comprobó.
- Las marcas de tiempo de los trabajos de Laravel tienen resolución de 1 s. La duración de su exportación incluye la
  espera del sondeo de la cola, que es distinto en cada app.
- Login depende sobre todo de los parámetros del hash de contraseñas de cada app.
