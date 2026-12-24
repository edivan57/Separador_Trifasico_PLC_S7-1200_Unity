# Gestión de tiempos de respuesta en un separador trifásico mediante automatización basada en Hardware in the Loop para la evaluación de controladores PID, MPC y Fuzzy
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25584804.svg)](https://doi.org/10.5281/zenodo.25584804)

Código, modelos, registros de pruebas y scripts de análisis del artículo **«Hardware-in-the-Loop Evaluation of PID, Fuzzy, and Model Predictive Controllers for a Three-Phase Separator Using an S7-1200 PLC»** (MDPI *Processes*, en preparación). El trabajo compara controladores **PID** (estructura incremental ejecutada con $T_d=0$), **Fuzzy (Mamdani)** y **MPC** sobre un separador trifásico horizontal simulado en Unity, con los controladores ejecutándose en un **PLC Siemens S7-1200 (CPU 1212C)**.

Desde la versión 3.2.0, los tres controladores están **resintonizados para el modelo corregido** (`tpsep_v12.m`) y todas las campañas en la CPU se repitieron con ellos. Las campañas de la versión 3.1.2, con la sintonía original, se conservan en `Datos/_sintonia_original/`. La versión 3.3.0 añade cinco repeticiones y tres corridas individuales del **MPC completo** en la CPU 1212C con el modelo corregido y la resintonía (`Datos/MPC_completo_v12/`), y la 3.4.0, cinco repeticiones del **MPC reducido** (`Datos/MPC_reducido_v12/`), la prueba con TIA Portal en línea y desconectado (`Datos/TIA_v12/`) y el periodo de los OB medido en el PLC (`Datos/OB_PLC_v12/`) en las mismas condiciones.

| Carpeta | Contenido |
|---|---|
| `Modelo/Matlab/` | Modelo corregido del separador (`tpsep_v12.m` y `tpsep_v12_bloque.m`, su versión para el bloque *MATLAB Function* de Simulink), modelo de referencia (`tpsep_v11.m`), geometría (`hemivols.m`, `hemivolt.m`, `hemihead.m`), escenario de 1000 s (`Escenario_Trifasico.m`), segundo escenario (`Escenario_Trifasico_2.m`), punto de operación (`TPSEP_OperatingPoint.mat`) y sesión de MPC Toolbox (`TPSEP_MPC_v8_.mat`) |
| `Modelo/Simulink/` | Modelos de Simulink del PID, el Fuzzy y el MPC con la resintonía; copias `*_sintref.slx` con la sintonía original (Sección 3.14 del artículo); inicialización del Fuzzy (`Fuzzy_init.m`); `ver_constantes.m` y `aplicar_cambios_opcionA.m` |
| `Modelo/Unity/` | Scripts de C# de Unity: modelo de la planta (`Separador_Trifasico.cs`), comunicación S7 sincronizada (`Comunicacion_Sync.cs`: inyección de fallas y reconexión tras un corte real del cable), mapa de DB1 (`DB1Mapa.cs`) y `Comunicacion.cs` |
| `Controladores/PID/` | Código del bloque del PID resintonizado (`PID_Controller_v9.m`) |
| `Controladores/Fuzzy/` | Base de reglas del Fuzzy (`fis_tpsep_1block.fis`, 147 reglas) y bloques resintonizados (`Fuzzy_Preprocess_v11.m`, `Fuzzy_MV_v11.m`) |
| `Controladores/MPC/` | Parámetros del MPC (`Parametros_MPC_v8.m`), construcción (`MPC_linealizar_v6.m`), verificación del estimador (`verificar_estimador.m`). Con el modelo corregido: punto de operación (`punto_operacion_v12.m`), MPC con la linealización corregida (`MPC_linealizar_v12.m`, `TPSEP_MPC_v12*.mat`) y regeneración del SCL del MPC de cotas (`regenerar_mpc_caja_scl.m`) |
| `PLC/` | Código SCL de los controladores con la instrumentación de tiempo (`RUNTIME`): los de las campañas (desde la versión 3.2.0: `Simulacion_Trifasico_PID_v9_DIAG_S71200_OB100ms.scl`, `Simulacion_Trifasico_Fuzzy_v11_DIAG_S71200_v4.scl`, `Simulacion_Trifasico_MPC_v12_M6_caja_S71200.scl`), el MPC completo resintonizado (`Simulacion_Trifasico_MPC_v12_M6_completo_it10_S71200.scl`, versión 3.3.0), el MPC reducido resintonizado (`Simulacion_Trifasico_MPC_v12_M6_reducido_S71200.scl`, versión 3.4.0) y los anteriores; `HIL_Sync.scl`, `Diag_HIL.scl`, `Medir_OB.scl` y los proyectos de TIA Portal V16 (`Separador_Trifasico_v3.ap16` y `Separador_Trifasico_v4.ap16`, el de la versión 3.2.0) |
| `Datos/` | Registros de todas las pruebas. Cada carpeta corresponde a un modelo de planta y a una sintonía: ver [Datos por modelo de planta](#datos-por-modelo-de-planta) |
| `Analisis/` | Scripts que reproducen las tablas y figuras del artículo (`calcular_resultados_articulo.m`, `generar_figuras_articulo_n.m` y los que lista [`LISTADO_CODIGOS_MATLAB.md`](LISTADO_CODIGOS_MATLAB.md)); en `resultados_v12/`, las tablas que dan; en `resultados_escenario2_v12/`, los eventos del segundo escenario; en `resultados_v12_sintonia_original/`, las tablas de la versión 3.1.2 |


## Plataforma

```
 MATLAB / Simulink ── PLC Coder ──► SCL ──► TIA Portal ──► CPU 1212C (OB30 MPC · OB31 Fuzzy · OB32 PID, 100 ms)
        (diseño y simulación)                                      ▲ │
                                                       protocolo S7 │ │ (medición, ganancias, eco del contador)
                                                                    │ ▼
                                                  Unity: modelo del separador en C# + visualización
```

- El lazo se cierra entre el PLC y Unity por Ethernet (enlace punto a punto, Sharp7). La planta avanza **un paso de
  0.1 s por cada ciclo del PLC**; el eco del número de medición permite medir latencia, retención y retardo.
- Escenario de ajuste de **1000 s** (10 fases de 100 s): siete cambios de referencia y seis de caudal de entrada. Un segundo escenario de 1000 s (`Escenario_Trifasico_2.m`) se evalúa solo en simulación.
- Unidades: alturas en ft, presión en psi, temperatura en °F y aperturas en % (los registros guardan niveles en m).
- Las campañas en la CPU se hicieron con TIA Portal V16 desconectado durante las corridas. En la versión 3.2.0, TIA Portal se conectó un momento al inicio de cada campaña para reiniciar `Diag_HIL`; los diagnósticos se leyeron al terminar.

## Sintonía de los controladores

Los tres controladores se diseñaron con el modelo de referencia. En la versión 3.2.0 se resintonizaron para el modelo corregido con el mismo criterio:

| Lazo | $K_{ref}/K_{corr}$ | $K_p$ del PID [ft⁻¹ o psi⁻¹] | $K_{cv}$ del Fuzzy | $T_i$ del PID [s] |
|---|---|---|---|---|
| $H_w$ | 0.787 | 16.44 → 12.95 | 4.0 → 3.15 | 7.821 |
| $H_o$ | 0.782 | 4.388 → 3.431 | 2.5 → 1.955 | 2.702 |
| $P_g$ | 1.943 | 2.673 → 5.194 | 2.25 → 4.372 | 1.050 |

- **PID:** además, la memoria guarda la apertura aplicada después del limitador de movimiento (anti-windup frente a la saturación y al limitador).
- **Fuzzy:** las seis entradas escaladas se saturan a [−1, 1] antes de la inferencia.
- **MPC:** modelo interno linealizado del modelo corregido, con los mismos pesos y horizontes ($P = 200$, $M = 6$). Las aperturas nominales pasan de 65.61 / 23.80 / 47.44 % a 51.66 / 18.61 / 45.06 %.

## Datos por modelo de planta

Los nombres de los archivos no indican el modelo de la planta ni la sintonía; lo indica la carpeta. Hay dos modelos:

- **Modelo corregido** (`Modelo/Matlab/tpsep_v12.m` y `Separador_Trifasico.cs` con `modeloCorregidoV12 = true`): balance de gas en presión absoluta, caudal estándar convertido, una sola base de presión, límite de flujo crítico, capa de crudo por diferencia de volúmenes y colector siempre activo. Es la planta de todas las campañas HIL del artículo.
- **Modelo de referencia** (`Modelo/Matlab/tpsep_v11.m`): el de la tesis de partida, sin esas correcciones. Con él se hizo el diseño original de los tres controladores.

Las carpetas que empiezan con `_` no las lee ningún script del artículo.

### Modelo corregido y controladores resintonizados: respaldan las cifras del artículo

| Carpeta | Plataforma | Contenido | Dónde se usa en el artículo |
|---|---|---|---|
| `Datos/Nominal_v12/<Ctrl>/` | CPU 1212C y Unity | Cinco repeticiones del escenario de ajuste por controlador (`Datos_<CTRL>_rep01` a `rep05`) y un `Diag_Com_Ninguna_*.csv` | Respuestas, integrales del error, escalones, perturbaciones, esfuerzo de control, temporización, latencia y contraste del QP; Tablas S3, S10 y S11 |
| `Datos/Robustez_v12/<Ctrl>/` | CPU 1212C y Unity | Cinco realizaciones con variación de parámetros y ruido de medición, sus factores (`Robustez_s1_rep0*.csv`) y un `Diag_Com_Ninguna_*.csv` | Tabla del ruido; Tabla S4 |
| `Datos/Reconexion_v12/C1b_wd2/`, `C2b_wd2/` | CPU 1212C y Unity | Cortes emulados de 5 s (C1 a los 385 s, en régimen; C2 a los 400 s, en un transitorio), tres repeticiones por controlador, `Ciclos_Watchdog = 2` | Tabla del corte C2; Tabla S5 |
| `Datos/Reconexion_v12/Cable_wd2/` | CPU 1212C y Unity | Corte con retiro del cable, una corrida por controlador | Tabla S6 y Figura S2 |
| `Datos/Fallas_v12/<Ctrl>/` | CPU 1212C y Unity | Fallas C3 a C5 (pérdida de paquetes, retardo y sesgo del sensor), una corrida por caso | Tabla S5 |
| `Datos/MPC_completo_v12/` | CPU 1212C y Unity | MPC completo (19 variables, 72 restricciones, KWIK, máximo 10 iteraciones) en la CPU, con `Ciclos_Watchdog = 10`: cinco repeticiones seguidas del escenario de ajuste (23/12/2026), los diagnósticos leídos en TIA Portal (`Diag_HIL_MPC_completo.csv`) y, en `corridas_individuales/`, tres corridas con reinicio de la CPU antes de cada una (22/12/2026). Repeticiones: media 69.4 ms, máximo 1406 ms; el 24 % de las ejecuciones excede los 100 ms. En `tabla_mpc_1212C.csv`, la retención de la rep01 es la del registro de las cinco | Tabla de variantes del MPC y viabilidad en tiempo real |
| `Datos/TIA_v12/MPC/` | CPU 1212C y Unity | Cuatro repeticiones del MPC de cotas (23/12/2026): 1 y 3 con TIA Portal en línea, 2 y 4 desconectado, con 20 s de pausa, y las capturas de `Medir_OB` y `Diag_HIL` leídas al terminar | Tabla del efecto de TIA Portal; Sección S11 |
| `Datos/OB_PLC_v12/` | CPU 1212C (`Medir_OB.scl`) y Unity | Periodo de los OB medido en el PLC (23/12/2026): una corrida nominal por controlador, los acumuladores de `Medir_OB` del OB activo leídos en TIA Portal (`medir_ob_nominal_20261223.csv`) y sus capturas. Media 99.998 ms, desviación estándar 0.03 ms | Tabla S12 |
| `Datos/MPC_reducido_v12/` | CPU 1212C y Unity | MPC reducido (sin optimizador: solución sin restricciones recortada a los límites) en la CPU: cinco repeticiones seguidas del escenario de ajuste (23/12/2026) y los diagnósticos leídos en TIA Portal (`Diag_HIL_MPC_reducido.csv`). Media 3.15 ms, máximo 3.26 ms. En `tabla_mpc_reducido_1212C.csv`, la retención de la rep01 es la del registro de las cinco | Tabla de variantes del MPC |
| `Datos/Modelo_v12/` | Simulink (ode3, paso de 0.01 s) | Corridas con la resintonía: `esc1` es el escenario de ajuste y `esc2` el segundo escenario; `_arranque`, `_limites` y `_comun`, condiciones de implementación; `_P50` y `_P100`, horizonte de predicción | Tablas de condiciones comunes, segundo escenario, horizonte y variantes del MPC; Tablas S10 y S19 |
| `Datos/Modelo_v12_sintref/` | Simulink (ode3, paso de 0.01 s) | Sintonía original con el modelo de referencia (`*_esc1_v11_flat.mat`) y con el corregido (`*_esc1_v12A_flat.mat`) | Tabla del efecto del modelo y de la resintonía (configuraciones 1 y 2) |
| `Datos/Reconexion_v12/_C1_450s_extra/`, `_Cable_extra/` | CPU 1212C y Unity | Un C1 a los 450 s hecho por error y una segunda corrida del Fuzzy con cable | No se usan |

### Modelo de referencia: no respaldan las cifras del artículo

| Carpeta o archivo | Plataforma | Contenido | Dónde se usa en el artículo |
|---|---|---|---|
| `Datos/mpc_1212C/` | CPU 1212C y Unity | MPC completo con el diseño original (24/10/2026). La reemplaza `Datos/MPC_completo_v12/` | Ninguna; se conserva como referencia |
| `Datos/TIA Desconectado/MPC/` | CPU 1212C y Unity | Cuatro repeticiones del MPC con el diseño original (06/11/2026): 1 y 3 con TIA Portal en línea, 2 y 4 desconectado. La reemplaza `Datos/TIA_v12/MPC/` | Ninguna; se conserva como referencia |
| `Datos/OB_PLC/` | CPU 1212C (`Medir_OB.scl`) | Periodo de los OB (07/11/2026), incluidos los de los controladores inactivos: acumuladores leídos en TIA Portal (`medir_ob_nominal_20261107.csv`) y sus capturas. La reemplaza `Datos/OB_PLC_v12/` | Ninguna; se conserva como referencia |

Desde la versión 3.4.0, todas las mediciones en la CPU que da el artículo usan el modelo corregido y la resintonía.

### Versión 3.1.2: modelo corregido con la sintonía original

`Datos/_sintonia_original/` (carpetas `Nominal_v12`, `Robustez_v12`, `Fallas_v12`, `Reconexion_v12` y `Modelo_v12`) y `Analisis/resultados_v12_sintonia_original/` son las campañas y tablas de la versión 3.1.2: modelo corregido con los controladores sintonizados para el modelo de referencia, PID sin la memoria corregida y Fuzzy sin saturación de entradas. No respaldan las cifras del artículo actual.

### Versión 2.0.2: no respaldan las cifras del artículo

`Datos/Nominal/`, `Datos/Robustez/`, `Datos/Fallas/`, `Datos/Reconexion/`, `Datos/Corte real/` y `Datos/Simulink_diseño/` son las campañas anteriores a la corrección del modelo, hechas con el modelo de referencia. Se conservan como registro histórico. Sus cifras no coinciden con las del artículo: por ejemplo, el IAE de presión del PID nominal es de unos 345 psi·s con el modelo de referencia y de 754.1 psi·s con el corregido y la resintonía.

## Cómo reproducir las tablas

1. Clonar el repositorio o descargar la versión de Zenodo.
2. En MATLAB (R2016b o posterior) o GNU Octave, desde cualquier carpeta:
   ```matlab
   addpath('<ruta del repositorio>/Analisis')
   calcular_resultados_articulo
   ```
   El script encuentra `Datos/` por sí solo, avisa si falta algún registro y guarda las tablas en `Analisis/resultados_v12/`.
3. Desde la raíz del repositorio, `contrastar_qp_cotas_todas` reproduce el contraste del QP con el SCL del MPC de la versión 3.2.0 (en MATLAB necesita Optimization Toolbox) y `calcular_ob_plc`, el periodo del OB.

[`LISTADO_CODIGOS_MATLAB.md`](LISTADO_CODIGOS_MATLAB.md) relaciona cada resultado del artículo con su script y sus registros, y da el orden completo para reproducirlos, incluidas las corridas de Simulink. La Tabla S9 del material suplementario hace lo mismo para cada figura y tabla.

## Requisitos

| Componente | Versión |
|---|---|
| PLC | Siemens S7-1200, CPU 1212C AC/DC/Rly (6ES7212-1BE40-0XB0), firmware V4.5.2 (configurado como V4.4) |
| Ingeniería del PLC | TIA Portal V16 |
| Simulación de la planta | Unity 2020.3.48f1 (modo *No Throttling*) y la biblioteca Sharp7 (no se incluye; ver su licencia) |
| MATLAB | R2024a (la de Simulink PLC Coder 24.1) con Simulink, Simulink PLC Coder 24.1 y MPC Toolbox (solo para regenerar controladores y correr simulaciones). Los scripts de `Analisis/` funcionan desde R2016b (las figuras, desde R2018a) y no necesitan toolboxes, salvo `contrastar_qp_cotas*.m`, que en MATLAB usa `quadprog` (Optimization Toolbox). Las cifras del contraste del QP que da el artículo salen de MATLAB con `quadprog`; en GNU Octave el mismo script usa `qp` |


## Versiones

| Versión | Cambios |
|---|---|
| 3.4.0 | Versión que cita el artículo. MPC reducido en la CPU 1212C con el modelo corregido y la resintonía: SCL (`Simulacion_Trifasico_MPC_v12_M6_reducido_S71200.scl`), cinco repeticiones (`Datos/MPC_reducido_v12/`) y `calcular_resultados_articulo.m`, que las lee para `tabla_mpc_reducido_1212C.csv`. Prueba con TIA Portal en línea y desconectado (`Datos/TIA_v12/`) y periodo de los OB medido en el PLC (`Datos/OB_PLC_v12/`), repetidos con el modelo corregido y la resintonía (https://doi.org/10.5281/zenodo.25584804) |
| 3.3.0 | MPC completo en la CPU 1212C con el modelo corregido y la resintonía: SCL (`Simulacion_Trifasico_MPC_v12_M6_completo_it10_S71200.scl`), cinco repeticiones y tres corridas individuales (`Datos/MPC_completo_v12/`) y `calcular_resultados_articulo.m`, que las lee para `tabla_mpc_1212C.csv` (https://doi.org/10.5281/zenodo.25575202) |
| 3.2.0 | Resintonía de los tres controladores para el modelo corregido; memoria del PID después del limitador de movimiento y saturación de las entradas del Fuzzy; MPC con el modelo interno del modelo corregido. Campañas nominal, de robustez, de cortes (C1, C2 y cable) y de fallas C3 a C5 repetidas en la CPU 1212C; simulaciones de Simulink con la resintonía (`Datos/Modelo_v12/`) y con la sintonía original (`Datos/Modelo_v12_sintref/`). Las campañas de la 3.1.2 pasan a `Datos/_sintonia_original/` (https://doi.org/10.5281/zenodo.24697937) |
| 3.1.2 | El contraste del QP del MPC usa como referencia `quadprog` de MATLAB (*interior-point-convex*, holgura libre) e informa el código de salida, la optimalidad de primer orden y las iteraciones de la referencia; `Analisis/resultados_v12/salida_contrastar_qp_cotas_v12.txt` sale de MATLAB (https://doi.org/10.5281/zenodo.24301138) |
| 3.1.1 | Añade las corridas de Simulink del PID y del Fuzzy con la planta corregida y la configuración de la CPU, las tablas de sensibilidad que salen de ellas, `LISTADO_CODIGOS_MATLAB.md` (https://doi.org/10.5281/zenodo.24295183) |
| 3.1.0 | Script de las tablas (`calcular_resultados_articulo.m`, corridas de simulación de `Datos/Modelo_v12/`, MPC completo en la CPU (`Datos/MPC_1212C/`), SCL del MPC reducido, scripts de simulación, del segundo escenario y de verificación (https://doi.org/10.5281/zenodo.24290553) |
| 3.0.0 | Modelo de la planta corregido (`tpsep_v12.m`). Con ese modelo y los mismos controladores: campañas nominal, de robustez, de cortes (C1, C2 y cable) y de fallas C3 a C5 en la CPU 1212C, todas con `Ciclos_Watchdog = 2` y TIA Portal desconectado (`Datos/*_v12/`); simulaciones del efecto del modelo, de las condiciones comunes, del horizonte de predicción y del segundo escenario (`Datos/Modelo_v12/`). Scripts de simulación y de verificación del modelo corregido; scripts de Unity con la secuencia de fallas y la reconexión tras un corte real (https://doi.org/10.5281/zenodo.24284441) |
| 2.0.2 | Campañas nominal y de robustez con cinco repeticiones y pausa de 3 s entre repeticiones; sesión alternada con TIA Portal en línea y desconectado; cortes de comunicación con dos lógicas de reconexión (`Ciclos_Watchdog` de 10 y de 2) y cortes con cable; medición del periodo de los OB dentro del PLC (`Medir_OB.scl`); contraste del QP del MPC frente a `quadprog` (https://doi.org/10.5281/zenodo.24069678) |
| 1.0.1 | Versión archivada anteriormente en Zenodo (https://doi.org/10.5281/zenodo.23824492) |

## Licencia

- Código (MATLAB, Simulink, C#, SCL): MIT
- Datos y modelos: se pueden copiar, redistribuir y adaptar citando la fuente (ver `LICENSE.md`)

La biblioteca Sharp7 y los productos de MathWorks, Siemens y Unity tienen sus propias licencias y no se redistribuyen aquí.

## Cómo citar

Para el repositorio, ver `CITATION.cff` (botón «Cite this repository» de GitHub) y el registro en Zenodo. Para el artículo:

> De la Cruz Vaca, E.I.; Chasi Pesántez, P.A. Hardware-in-the-Loop Evaluation of PID, Fuzzy, and Model Predictive Controllers for a Three-Phase Separator Using an S7-1200 PLC. *Processes* **2026**, *[volumen]*, [artículo].

## Autores

- Edgar Iván De la Cruz Vaca (Universidad Politécnica Salesiana, ORCID [0009-0004-1218-8570](https://orcid.org/0009-0004-1218-8570)) — GitHub: [@edivan57](https://github.com/edivan57)
- Paúl Andrés Chasi Pesántez (GIHEA, Universidad Politécnica Salesiana, ORCID [0000-0002-4364-7483](https://orcid.org/0000-0002-4364-7483)) — autor de correspondencia del artículo
