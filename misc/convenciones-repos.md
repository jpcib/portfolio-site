# Convenciones de repos

Decisión (27/11/2026). Complementa `claude/arquitectura-sitio.md`, que cubre los repos de sección, subdominios y DNS.

## Nombre

Minúsculas, kebab-case, ASCII, sin acentos, sin años, sin `_`. Nada llamado `test`, `prueba`, `nuevo` o `final`.

| Tipo | Patrón | Ejemplos |
|---|---|---|
| Sección (vidriera) | una palabra igual al subdominio | `blog`, `cv`, `clases`, `graficos` |
| Análisis (laboratorio) | `<tema>-<pregunta>` | `subte-cierres`, `subte-orden`, `subte-tarifa`, `quiebras-eeuu` |

El prefijo por tema agrupa en el perfil de GitHub y sobrevive a que un repo alimente más de un post. **No** prefijar por formato (`caso-`, `taller-`): `subte-cierres` va a dar un Caso y un Taller del mismo pipeline.

Nombre del repo en castellano (el contenido lo es), `description` en inglés, más `topics`: `r`, `quarto`, `spatial-analysis`, `open-data`, `buenos-aires`.

## subte_estaciones

Renombrar a **`subte-orden`** y que siga siendo el repo del Taller (posts 2, 4 y 5 son continuación de ese trabajo). GitHub redirige la URL vieja y los remotes siguen funcionando, así que no se rompe el link del post 1 ni el tag `blog/2026-11-25-sobrepensar-el-subte`; el link en el post se actualiza cuando toque.

El Caso de los cierres nace en **`subte-cierres`**, limpio: es otro problema con otro pipeline.

`portfolio-site` queda como está por ahora. Es el nombre inconsistente de la lista, pero renombrar un repo con Pages y dominio propio recién estabilizado es riesgo gratis. Si se renombra a `portada`, hacerlo sin nada más en el aire y verificar `https_enforced` después.

## Tres capas, tres reglas

Decisión (27/11/2026): el repo no es "todo funciones". Son tres capas con lectores distintos, y la única donde importa la legibilidad del *proceso* es el post.

| Capa | Lector | Qué optimiza | Forma |
|---|---|---|---|
| `scripts/` | yo en tres meses | correrlo en orden sin pensar | guión lineal, numerado, sin funciones |
| `R/` | yo en otro post | no duplicar y no fallar en silencio | funciones con nombre y test |
| `posts/` | un desconocido | que se entienda el razonamiento | código inline, repetido si hace falta |

Un paquete existe para ser *llamado* por gente que nunca lo va a leer; un post existe para ser *leído* por gente que nunca lo va a llamar. La variable que decide es la **distancia al llamador**: el código de un post está a distancia cero, el lector lo tiene enfrente con el output al lado.

Los paquetes de R ya tienen las tres capas con nombres canónicos: `R/` es el contrato, `data-raw/` es el pipeline (scripts numerados que corre solo el mantenedor, fuera de `R CMD check`; `usethis::use_data_raw()` genera un script, no una función) y `vignettes/` es el post.

### Cuándo un borrador se vuelve función

El disparador no es que el script se ponga largo ni feo. Es **cuando lo pegás en un segundo lugar**.

- A la **tercera** repetición, no a la segunda. Dos copias se leen una al lado de la otra y la diferencia entre ellas suele ser el tema.
- Cuando **cruza el límite de un post**. `vecino_desde_cabecera_2` va a `R/` porque lo usan el post 1, el del TSP y el Caso: duplicado, los tres se desincronizan en silencio.
- Cuando **estar equivocado es silencioso**: un join que descarta estaciones por nombre, una fecha parseada con el formato del año que no era. Eso necesita nombre y test.
- Cuando el **lector no necesita verlo pasar**: bajar treinta y seis zips y unificar nombres de columna entre años.

### Cuándo no

- **Cuando el paso *es* el argumento del post.** La prueba 4 del post 1 es un `for` de nueve líneas inline y está bien así: `ordenar_por_vecino(linea_h)` esconde exactamente lo que el post existe para mostrar.
- Cuando hay **un solo llamador** y siempre va a haber uno. Es un salto con nombre.
- **Mientras se explora.** Las funciones congelan la abstracción equivocada; `R/` prematuro es API prematura.
- Cuando el cuerpo es **más corto que el costo de la firma**.

### Firma de código generado, y cómo se disuelve

Lo que dispara la sospecha no es estar bien organizado, es: pulido uniforme sin rastro de recorrido; abstracción sin llamador (`...` que nadie usa, defaults para casos que no ocurren); comentarios que repiten el código en lugar de registrar una decisión; manejo de errores para errores imposibles y ninguno para el que sí pasa; ningún callejón sin salida en todo el repo; historial de un commit.

Lo que la disuelve es evidencia de juicio, que siempre es asimétrica: por qué se descartó la opción obvia, una función fea porque el dato es feo con una línea que lo dice, una nota con algo que no funcionó. El formato Taller es la mejor defensa que hay: el post 1 muestra cinco intentos incluyendo los que fallan.

## Esqueleto de un repo de análisis

`R/` **arranca vacío**. Poblarlo de entrada con stubs produce justo la firma de arriba; cada archivo aparece cuando algo se mueve ahí por una de las razones listadas.

```
subte-cierres/
├── README.md            # la pregunta, el estado, cómo reproducir, mapa de carpetas
├── _quarto.yml
├── .gitignore
├── renv.lock
├── R/                   # vacío al empezar. Funciones, cuando se justifiquen:
│                        #   limpiar.R  cuando aparezca el lío de columnas entre años
│                        #   panel.R    cuando lo necesite un segundo post
│                        #   graficos.R tema atlas, compartido con el blog
├── scripts/             # pipeline ejecutable, numerado, se corre en orden
│   └── 01-descargar.R   # el único que existe el día 1
├── data/
│   ├── raw/             # tal como vino, nunca se edita, NO versionado
│   ├── processed/       # panel y resultados, NO versionado
│   └── manual/          # SÍ versionado
│       └── cierres.csv  # estacion, linea, fecha_cierre, fecha_reapertura, fuente, url
├── notas/               # bitácora: decisiones, hallazgos, callejones
├── posts/               # borradores .qmd
└── publicar/            # carpeta lista para copiar al repo blog
```

**La detección de cierres (etapa 1) no va a `R/`.** Es el argumento del post: va inline en el `.qmd`, con el umbral eligiéndose y fallando a la vista.

**`data/manual/` va a git, `data/raw/` no.** Lo descargado se vuelve a bajar; la tabla de cierres armada a mano no, y además es el dato más discutible del análisis. Con `fuente` y `url` por fila, el ground truth de la etapa 1 es auditable.

**`notas/` es la bitácora.** El supuesto tomado y el callejón descartado, anotados el mismo día. Es la materia prima de la sección "qué no puedo afirmar" del post.

**`publicar/`** se mantiene como ya se usa en `subte_estaciones`: carpeta lista para copiar al repo `blog`, con tag en el commit de origen. Pasa a ser convención de todos los repos de análisis.

## Ramas y tags

`main` sola, sin ramas largas.

| Tag | Para qué |
|---|---|
| `blog/<AAAA-MM-DD>-<slug>` | El commit que alimentó un post publicado |
| `datos/<AAAA-MM-DD>` | Fecha del snapshot de descarga. BA Data corrige archivos hacia atrás: sin esto un render no es reproducible meses después |

## Higiene del perfil de GitHub

- [ ] Archivar `weave2`, `talesite`, `jpcib_blog`.
- [ ] Unificar `clases_laboratorio_2021`, `leaflet_intro`, `Rstudio-labgob`, `app_test_clase` y `botonera_shiny` en `clases`.
- [ ] Pinear `blog`, `subte-cierres`, `quiebras-eeuu`, `cv`. Despinear forks.
- [ ] `description` y `topics` en cada repo que quede visible.
- [ ] README de cada repo abriendo con la pregunta y el link al post publicado.
