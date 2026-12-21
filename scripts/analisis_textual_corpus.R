#ANÁLISIS TEXTUAL ESTADÍSTICO: PRACTICAS FUNERARIAS CONMEMORATIVAS

#Trabajo Integrador del Módulo

#Paso 1
#preparo lo necesario cargando las librerías
library(readtext)
library(tidyverse)
library(tidytext)
library(ggplot2)

#Defino rutas de corpus del proyecto
ruta_corpus<- "data/raw/corpus_textual"
ruta_media<- "media"

#Corroboro que sean visibles para R los archivos
archivos<- list.files(ruta_corpus, pattern = "\\.txt$", full.names = TRUE)

#Muestro los archivos encontrados
archivos
#Voy a trabajar con 3 archivos:
#[1] "data/raw/corpus_textual/digesto_instruccion_primaria.txt"  
#[2] "data/raw/corpus_textual/discursos_avellaneda.txt"          
#[3] "data/raw/corpus_textual/ramos_mejia_escuela_centenaria.txt"

#Paso 2
#Cargar el corpus en un data frame
#Preparo un tibble vacío con la estructura que voy a llenar
corpus_df <- tibble(
  archivo = character(),
  parrafo = numeric(),
  texto = character()
)

#Reviso cada archivo y lo agrego al tibble
for (i in 1:length(archivos)) {
  lineas <- read_lines(archivos[i])
  temporal <- tibble(
    archivo = archivos[i],
    parrafo =seq_along(lineas),
    texto = lineas
  )
  corpus_df <-bind_rows(corpus_df, temporal)
}

#Corroboro
corpus_df

#Paso 3
#Tokenizo: divido el texto en unidades
corpus_palabras <- corpus_df %>%
  unnest_tokens(palabra, texto)

#Corroboro
corpus_palabras

#Paso 4
#Realizo la lista de las palabras vacías
stopwords_es <- get_stopwords("es")

#Corroboro
stopwords_es

#Renombro columna para uqe coincida con la de mi corpus
stopwords_es <- stopwords_es %>%
  rename(palabra = word)

#Corroboro
stopwords_es

#Elimino las palaras vacías del corpus
corpus_sin_vacias <- corpus_palabras %>%
  anti_join(stopwords_es)

#Corroboro
corpus_sin_vacias

#Paso 5
#limpio el corpus (saco números, palabras cortas y residuos)
corpus_limpio <- corpus_sin_vacias %>%
  mutate(palabra = str_remove_all(palabra, "\\d+")) %>%
  filter(nchar(palabra) > 3) %>%
  filter(palabra != "") %>%
  filter(palabra != ".")

#Corroboro
corpus_limpio

#Paso 6
#analisis de frencuencias: absoluta, relativa y TF-IDF
corpus_frecuencias <- corpus_limpio %>%
  count(palabra, sort = TRUE) %>%
  mutate(
    relativa = n / sum(n),
    tf_idf   = relativa * log(nrow(corpus_limpio) / n)
  )
#Corroboro
corpus_frecuencias

#Paso 7
#Visualizacion de los datos
#Gráficos de palabras más frecuentes
corpus_frecuencias %>%
  slice_max(n, n = 20) %>%
  mutate(palabra = reorder(palabra, n)) %>%
  ggplot(aes(x = palabra, y = n, fill = palabra)) +
  geom_bar(stat = "identity", width = 0.7) +
  theme_minimal() +
  theme(legend.position = "none") +
  ylab("número de veces que aparecen") +
  xlab(NULL) +
  ggtitle("Palabras más frecuentes del corpus") +
  coord_flip()

# Guardo el gráfico en media/
ggsave(file.path(ruta_media, "grafico_frecuentes.png"), width = 8, height = 6)

#Paso 8
#Trabajo con la ley de Zipf
#A la tabla que ya tenía, le agrego el rango "clasificación" a las frecuencias
corpus_zipf <- corpus_frecuencias %>%
  mutate(clasificacion=row_number())

#Corroboro
corpus_zipf

#Gráfico de Zipf
corpus_zipf %>%
  ggplot(aes(clasificacion, relativa, color = n)) +
  geom_line(linewidth = 1.5, alpha = 0.8, show.legend = FALSE) +
  scale_x_log10() +
  scale_y_log10() +
  scale_color_gradient(low = "lightblue", high = "lightpink") +
  labs(
    title = "Comprobación Ley de Zipf",
    x = "Clasificación",
    y = "Frecuencia Relativa"
  ) +
  theme_minimal()

#Guardo el gráfico en media
ggsave(file.path(ruta_media, "grafico_zipf.png"), width = 8, height = 6)

#Paso 9
#Trabajo con la ley de Heaps: calculo el crecimiento del vocabulario
crecimiento_vocabulario <- corpus_palabras %>%
  group_by(archivo = basename(archivo)) %>%
  mutate(total_palabras = row_number()) %>%
  mutate(vocabulario = cumsum(!duplicated(palabra))) %>%
  ungroup()

#Corroboro
crecimiento_vocabulario

#Realizo el gráfico 
grafico_heaps <- crecimiento_vocabulario %>%
  ggplot(aes(x = total_palabras, y = vocabulario, color = archivo)) +
  geom_line(aes(group = archivo), linewidth = 0.1) +
  geom_point(size = 1.5) +
  labs(
    title = "Comprobación de la ley de Heaps",
    x = "Total de palabras",
    y = "Vocabulario o palabras únicas"
  ) +
  theme_minimal() +
  scale_color_discrete(name = "Textos")

#Muestro el gráfico
grafico_heaps

#Guardo el gráfico en media
ggsave(file.path(ruta_media, "grafico_heaps.png"), width = 8, height = 6)
