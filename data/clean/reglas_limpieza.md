# Reglas de limpieza y normalización

## 1.Archivos y procedencia
- **Fuente cruda:** `data/raw/dataset_real_conmemoraciones_funerarias.xlsx`
- **Dataset normalizado:** `data/clean/dataset_real_conmemoraciones_funerarias_clean.csv`
- **Historial de operaciones:** `data/clean/openrefine_historial.json`

## 2. Criterios generales aplicados
- Se renombraron columnas a `snake_case` (minúsculas, sin espacios ni caracteres especiales).
- Se trabajó con la atomicidad: una celda = un valor. Se separó `tematica` (categoría única) de `descripcion` (texto libre).
- Se corrigieron errores de tipeo en títulos y descripciones.
- Se unificaron los años en formato `YYYY`.
- Se eliminaron los items con comentarios y puntos finales.
- Se limpiaron los enlaces: se mantuvieron solo los URL reales en `link`; cuando no había URL, la celda quedó vacía y el texto descriptivo se pasó a `descripcion` o se eliminó.
- Se unificaron categorías controladas a minúsculas en OpenRefine (`tipo_de_fuente`, `tipo_original`, `tematica`).
- Se realizó la limpieza de espacios al inicio y al final (`trim`) en columnas de texto.

## 3. Categorías controladas
- **`tipo_de_fuente`:** `ilustracion`, `texto_sin_ocr`, `texto_ocr`, `fotografia`
- **`tipo_original`:** `revista`, `libro_completo`, `acuarela`
- **`tematica`:** `repatriacion`, `revalorizacion`, `conmemoracion`


## 4. Operaciones realizadas en OpenRefine
Ver `openrefine_historial.json`. En resumen:
1. `toLowercase()` en `tipo_de_fuente`, `tipo_original`, `tematica`.
2. `trim()` en `titulo`, `autor`, `repositorio_institucion`, `descripcion`, `anio`.
3. `mass-edit` en `tematica`: unificación de `repatriación` / `repatriación ` → `repatriacion`.

**Aclaración metodológica:** dado el tamaño reducido del dataset (9 registros), la mayor parte de la normalización se realizó manualmente en la planilla; OpenRefine se utilizó para operaciones básicas de unificación y limpieza.

## 5. Gestión de datos
1. **Procedencia:** fuentes digitalizadas de acceso público relevadas en la Hemeroteca Digital de la BNMM, BNE Digital, Pinacoteca virtual Sanmartiniana, Archivo General de la Nación y Consejo Nacional de Educación (repositorios BNM/BNE).

2. **Incertidumbres y ambigüedades:** se registran en la columna `descripcion` y en este documento. Ejemplos: autor anónimo en la acuarela, fechas sin mes/día (se conserva solo el año), enlaces no disponibles para el id 1, variedad de tipos documentales.

3. **Decisiones de exclusión:** el obituario de 1832 (prueba de OCR) se excluyó del corpus principal por estar fuera del marco temporal (1862–1920); se conserva en `data/raw/pruebas_ocr/` como evidencia del ejercicio de preprocesamiento. Las 4 fuentes visuales se incluyen en el dataset como documentación complementaria, pero no en el corpus textual analizable.