* Graphs to accompany Chatterjee's xi (temperature_c -> energy_kwh).
* Native SPSS syntax (GGRAPH), no Python needed. IBM SPSS Statistics 31.
* HOW TO RUN: open the dataset, open this file in a NEW syntax window,
* press Ctrl+A and then Run > All. Your dataset is not modified.

* ------------------------------------------------------------------.
* GRAPH 1. Scatterplot with a Loess curve (red) and a straight line (dashed).
* The Loess curve shows the shape of the relationship that xi detects;
* the straight line is what Pearson's r would capture.
* ------------------------------------------------------------------.
GGRAPH
  /GRAPHDATASET NAME="g1" VARIABLES=temperature_c energy_kwh
    MISSING=LISTWISE REPORTMISSING=NO
  /GRAPHSPEC SOURCE=INLINE.
BEGIN GPL
  SOURCE: s=userSource(id("g1"))
  DATA: temperature_c=col(source(s), name("temperature_c"))
  DATA: energy_kwh=col(source(s), name("energy_kwh"))
  GUIDE: axis(dim(1), label("Temperatura (C)"))
  GUIDE: axis(dim(2), label("Energia (kWh)"))
  GUIDE: text.title(label("Energia frente a temperatura"))
  GUIDE: text.subtitle(label("Rojo: curva Loess. Discontinua: recta de regresion"))
  ELEMENT: point(position(temperature_c*energy_kwh), color.interior(color.grey))
  ELEMENT: line(position(smooth.loess(temperature_c*energy_kwh)), color(color.red))
  ELEMENT: line(position(smooth.linear(temperature_c*energy_kwh)), shape(shape.dash), color(color.black))
END GPL.

* ------------------------------------------------------------------.
* GRAPH 2. What xi measures: rank of energy, with cases ordered by temperature.
* A smooth path (few big jumps) means high xi; a zig-zag path means xi near 0.
* Same seed and tie-breaking as the xi syntax file.
* ------------------------------------------------------------------.
SET RNG=MT MTINDEX=2026.
DATASET NAME g_original WINDOW=ASIS.
DATASET COPY g_work.
DATASET ACTIVATE g_work WINDOW=ASIS.

SELECT IF NOT MISSING(temperature_c) AND NOT MISSING(energy_kwh).
RANK VARIABLES=energy_kwh (A) /RANK INTO g_rank /TIES=HIGH /PRINT=NO.
COMPUTE g_u = RV.UNIFORM(0,1).
EXECUTE.
SORT CASES BY temperature_c (A) g_u (A).
COMPUTE g_orden = $CASENUM.
EXECUTE.

GGRAPH
  /GRAPHDATASET NAME="g2" VARIABLES=g_orden g_rank
    MISSING=LISTWISE REPORTMISSING=NO
  /GRAPHSPEC SOURCE=INLINE.
BEGIN GPL
  SOURCE: s=userSource(id("g2"))
  DATA: g_orden=col(source(s), name("g_orden"))
  DATA: g_rank=col(source(s), name("g_rank"))
  GUIDE: axis(dim(1), label("Posicion del caso ordenado por temperatura"))
  GUIDE: axis(dim(2), label("Rango de energia (r_i)"))
  GUIDE: text.title(label("Recorrido de rangos usado por xi de Chatterjee"))
  GUIDE: text.subtitle(label("Recorrido suave = xi alto; zig-zag = xi cercano a 0"))
  ELEMENT: line(position(g_orden*g_rank), color(color.grey))
  ELEMENT: point(position(g_orden*g_rank), color.interior(color.red), size(size."4px"))
END GPL.

DATASET ACTIVATE g_original WINDOW=ASIS.
DATASET CLOSE g_work.
