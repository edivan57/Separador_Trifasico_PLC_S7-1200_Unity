# Códigos de MATLAB del artículo (versión 3.4.0)

De qué script y de qué registros sale cada resultado del artículo, y el orden para reproducirlos. Las carpetas son las
del repositorio. Desde la versión 3.0.0, la planta de todas las campañas es el modelo corregido `tpsep_v12.m`; el
modelo de referencia (`tpsep_v11.m`) se conserva para la comparación entre modelos. Desde la versión 3.2.0, los tres
controladores están resintonizados para el modelo corregido.

## 0. Archivos nuevos o cambiados en la versión 3.4.0

| Carpeta | Archivo | Qué hace | Requiere |
|---|---|---|---|
| `PLC/` | `Simulacion_Trifasico_MPC_v12_M6_reducido_S71200.scl` | MPC reducido con las constantes de la resintonía: mismo código que `Simulacion_Trifasico_MPC_v8_M6_reducido_S71200_b.scl` | TIA Portal V16 |
| `Datos/MPC_reducido_v12/` | `Datos_MPC_rep0*.txt`, `Diag_Com_Ninguna_*.csv`, `Diag_HIL_MPC_reducido.csv` | Cinco repeticiones del MPC reducido en la CPU 1212C y sus diagnósticos | — |
| `Analisis/` | `calcular_resultados_articulo.m` | Escribe también `tabla_mpc_reducido_1212C.csv` desde `Datos/MPC_reducido_v12/` | Nada |

## 0.1. Archivos nuevos o cambiados en la versión 3.3.0

| Carpeta | Archivo | Qué hace | Requiere |
|---|---|---|---|
| `PLC/` | `Simulacion_Trifasico_MPC_v12_M6_completo_it10_S71200.scl` | MPC completo con las constantes de la resintonía: mismo código que `Simulacion_Trifasico_MPC_v8_M6_it10_opt_S71200_v2b.scl` | TIA Portal V16 |
| `Datos/MPC_completo_v12/` | `Datos_MPC_*.txt`, `Diag_Com_Ninguna_*.csv`, `Diag_HIL_MPC_completo.csv` | Cinco repeticiones del MPC completo en la CPU 1212C, sus diagnósticos y tres corridas individuales (`corridas_individuales/`) | — |
| `Analisis/` | `calcular_resultados_articulo.m` | `tabla_mpc_1212C.csv` sale de `Datos/MPC_completo_v12/` y añade la media de las repeticiones | Nada |

## 0.2. Archivos nuevos o cambiados en la versión 3.2.0

| Carpeta | Archivo | Qué hace | Requiere |
|---|---|---|---|
| `Controladores/PID/` | `PID_Controller_v9.m` | Código del bloque *MATLAB Function* del PID: $K_p$ resintonizadas (42.47 / 11.257 / 5.194 en unidades del código) y memoria igual a la apertura aplicada después del limitador | Simulink |
| `Controladores/Fuzzy/` | `Fuzzy_Preprocess_v11.m`, `Fuzzy_MV_v11.m` | Bloques del Fuzzy: saturación de las seis entradas escaladas (`SAT_XIN = true`) y $K_{cv}$ = 3.15 / 1.955 / 4.372 | Simulink |
| `Controladores/MPC/` | `regenerar_mpc_caja_scl.m` | Cambia las constantes del SCL del MPC de cotas a las del MPC nuevo y comprueba que el código no cambie | MPC Toolbox |
| `Controladores/MPC/` | `TPSEP_MPC_v12.mat`, `TPSEP_MPC_v12_P100.mat`, `TPSEP_MPC_v12_P50.mat` | MPC con la linealización del modelo corregido ($P$ = 200, 100 y 50) | MPC Toolbox |
| `Modelo/Simulink/` | `*_sintref.slx` | PID y Fuzzy con la sintonía original (y con la memoria del PID y la saturación del Fuzzy corregidas), para la tabla del efecto del modelo y de la resintonía | Simulink |
| `Modelo/Simulink/` | `ver_constantes.m`, `aplicar_cambios_opcionA.m` | Muestran y aplican en los modelos los valores de la resintonía | Simulink |
| `PLC/` | `Simulacion_Trifasico_PID_v9_DIAG_S71200_OB100ms.scl`, `Simulacion_Trifasico_Fuzzy_v11_DIAG_S71200_v4.scl`, `Simulacion_Trifasico_MPC_v12_M6_caja_S71200.scl` | SCL de los tres controladores resintonizados, con la instrumentación `[DIAG]` | TIA Portal V16 |
| `PLC/` | `Separador_Trifasico_v4.ap16` | Proyecto de TIA Portal de las campañas de la versión 3.2.0 | TIA Portal V16 |
| `Analisis/` | `calcular_resultados_articulo.m` | Tiempos de cálculo nuevos (`C.t_medio_ms`, `C.t_max_ms`) y `PID_memoria` apuntando a `pid_esc1_v12A_flat.mat` | Nada |
| `Analisis/` | `generar_figuras_articulo_n.m` | Registros nuevos (repetición 1 y corte con cable del 29/11/2026), ventana de F11 de 12 s, escala Y común en F11 y opción de idioma `D.IDIOMA` (`'es'` → `figuras/`, `'en'` → `figuras_en/`) | MATLAB R2018a o posterior |
| `Analisis/` | `contrastar_qp_cotas_todas.m` | Usa por omisión el SCL del MPC de la versión 3.2.0 | `quadprog` u Octave |
| `Analisis/` | `revisar_corrida.m` | IAE, variación total y sobreimpulso de una corrida de Simulink | Nada |
| `Analisis/resultados_v12/` | 25 archivos | Tablas de la versión 3.2.0; las de la 3.1.2 pasan a `resultados_v12_sintonia_original/` | — |
| `Analisis/resultados_escenario2_v12/` | `eventos_escenario2.csv` y tablas `.tex` | Eventos del segundo escenario (Tablas S7 y S8) | — |

## 1. Archivos nuevos o cambiados en la versión 3.0.0

| Carpeta | Archivo | Qué hace | Requiere |
|---|---|---|---|
| `Modelo/Matlab/` | `tpsep_v12.m` | Modelo corregido: gas en presión absoluta, caudal estándar convertido, una base de presión, flujo crítico, capa de crudo por diferencia de volúmenes y colector siempre activo. Cada corrección se puede desactivar (con todas desactivadas reproduce `tpsep_v11.m`) | `hemivols.m`, `hemivolt.m`, `hemihead.m` |
| `Modelo/Matlab/` | `tpsep_v12_bloque.m` | El mismo modelo para el bloque *MATLAB Function* de Simulink | Nada |
| `PLC/` | `Simulacion_Trifasico_MPC_v8_M6_reducido_S71200_b.scl` | MPC reducido (fila de la tabla de variantes) | TIA Portal V16 |
| `Modelo/Matlab/` | `Escenario_Trifasico_2.m` | Segundo escenario (sin cambios; SHA-256 `188b1351c4cf315c138b17efb89e6e046ac1a30c38b9bd5e479d5fafc87506f5`, el que cita la sección S7 del suplemento) | Nada |
| `Modelo/Simulink/` | `crear_modelos_v12.m` | Copias `*_v12.slx` de los modelos con la planta corregida | Simulink |
| `Modelo/Simulink/` | `crear_modelos_comun_v12.m` | Variantes del PID y del Fuzzy con condiciones comunes (`arranque`, `limites`, `memoria`, `comun`) | Simulink |
| `Modelo/Simulink/` | `correr_comparacion_v12.m` y `guardar_flat.m` | Corren los escenarios y guardan cada corrida en `Datos/Modelo_v12/` | Simulink y MPC Toolbox |
| `Controladores/MPC/` | `MPC_linealizar_v6_1.m` | Igual que `MPC_linealizar_v6.m`, sin la definición del escenario (está en los `Escenario_*.m`) | MPC Toolbox |
| `Controladores/MPC/` | `punto_operacion_v12.m`, `MPC_linealizar_v12.m` | Punto de operación del modelo corregido y MPC con su linealización (desde la versión 3.2.0, es el MPC de todas las pruebas) | MPC Toolbox |
| `Controladores/MPC/` | `sintonia_v12.m` | Ganancias $K_w$, $K_o$, $K_g$ de ambos modelos y amortiguamiento y frecuencia natural del PID con la planta corregida | Nada |
| `Controladores/MPC/` | `crear_mpc_horizontes.m` | Copias del MPC de diseño con $P$ = 100 y 50 (`TPSEP_MPC_diseno_P100.mat`, `_P50.mat`) | MPC Toolbox |
| `Modelo/Unity/` | `Separador_Trifasico.cs`, `Comunicacion_Sync.cs` | Planta corregida en Unity, secuencia de fallas C3 a C5, inyección de fallas y reconexión tras un corte real | Unity 2020.3 y Sharp7 |
| `Analisis/` | `calcular_resultados_articulo.m` | Todas las tablas de Resultados. Con `C.modelo_planta = 'v12'` (por omisión) lee `Datos/*_v12` y `Datos/Modelo_v12`; con `'v11'`, las campañas de la versión 2.0.2 | Nada (MATLAB R2016b o posterior, u Octave) |
| `Analisis/` | `reproducir_replicas_v12.m` | Verificación del modelo: réplica en lazo abierto de las corridas HIL (Euler, diez subpasos) y de Simulink (ode3), carga mínima sobre el vertedero y balance de volumen | `tpsep_v12.m`, `hemivols.m` |
| `Analisis/` | `verificar_modelo_v12.m` | Pruebas del modelo corregido: regresión frente a `tpsep_v11.m`, equilibrio, ganancias, efecto de cada corrección y conservación | `tpsep_v11.m`, `tpsep_v12.m` y la geometría |
| `Analisis/` | `comparar_modelos_v12.m` | Modelo de referencia frente al corregido con las mismas sintonías (IAE, $M_p$, $t_s$, saturación y variación total) | Corridas `*_esc1_v11`, `_v12A` y `_v12B` |
| `Analisis/` | `comparar_hil_simulink.m` | Corrida de la CPU frente a la de Simulink con el mismo controlador | Una corrida de cada plataforma |
| `Analisis/` | `cronograma_escenario2.m`, `eventos_escenario2.m`, `probar_escenario2.m` | Cronograma, eventos y pruebas del segundo escenario (tercer argumento `'v12'`) | `Escenario_Trifasico_2.m` y las corridas `*_esc2_v12A*` |
| `Analisis/` | `contrastar_qp_cotas.m`, `contrastar_qp_cotas_todas.m` | QP del SCL de cotas frente a una solución numérica de referencia: `quadprog` de MATLAB (*interior-point-convex*, holgura libre), del que salen las cifras del artículo, o `qp` de GNU Octave (conjunto activo). Informan el código de salida de la referencia, el mayor incumplimiento de cotas, la optimalidad de primer orden (en Octave, el residuo de gradiente proyectado), las iteraciones, la holgura y, en el vector completo de 18 movimientos, la diferencia de solución y de costo. Por omisión usan `Datos/Nominal_v12/MPC` | `quadprog` (Optimization Toolbox) en MATLAB o `qp` en Octave |
| `Analisis/` | `generar_figuras_articulo_n.m` | Figuras con los registros de la versión 3.0.0 | MATLAB R2018a o posterior |
| `Analisis/resultados_v12/` | `*.csv`, `salida_calcular_resultados_v12.txt`, `salida_contrastar_qp_cotas_v12.txt` | Tablas y salidas que dan los scripts, tal como entran en el artículo. `tabla_un_solo_cambio.csv` y `tabla_condiciones_comunes.csv` son la tabla de sensibilidad, toda en Simulink | — |

## 2. Del artículo al código

| En el artículo | Código | Registros |
|---|---|---|
| Ecuaciones y parámetros del modelo | `tpsep_v12.m` | — |
| Ganancias $K_j$, factores de resintonía y $\zeta$, $\omega_n$ (tablas del PID y del Fuzzy) | `sintonia_v12.m` | — |
| Matrices del modelo de referencia (Tablas S14–S16) | `MPC_linealizar_v6_1.m` | — |
| Matrices del modelo corregido, modelo interno del MPC (Tablas S17 y S18) | `MPC_linealizar_v12.m` | — |
| Verificación del modelo (Sección 3.1) | `reproducir_replicas_v12.m` | `Nominal_v12`, `Modelo_v12` |
| Temporización, latencia y costo | `calcular_resultados_articulo.m`: `tabla_tiempo_real.csv`, `tabla_tiempo_variabilidad.csv`, `tabla_latencia.csv`; costo: constantes de `Diag_HIL` en `configuracion()` | `Nominal_v12` |
| Efecto del monitoreo de TIA Portal | `calcular_resultados_articulo.m`: `tabla_tia_desconectado.csv` | `TIA_v12` (versión 3.4.0) |
| Periodo del OB medido en el PLC | `calcular_ob_plc.m` | `OB_PLC_v12` (versión 3.4.0) |
| Variantes del MPC | `calcular_resultados_articulo.m` | `Modelo_v12`, `Nominal_v12`, `MPC_completo_v12`, `MPC_reducido_v12` |
| Contraste del solucionador del MPC | `contrastar_qp_cotas_todas.m` | `Nominal_v12/MPC` |
| Horizonte de predicción | `calcular_resultados_articulo.m`: `tabla_horizonte.csv` | `Modelo_v12/mpc_esc1_v12A*` |
| Integrales, escalones, esfuerzo, perturbaciones, comparación y resumen | `calcular_resultados_articulo.m` | `Nominal_v12` |
| Robustez | `calcular_resultados_articulo.m`: `tabla_robustez_ruido.csv` y peor caso por tramo | `Robustez_v12` |
| Fallas C3 a C5 | `calcular_resultados_articulo.m`: `tabla_fallas.csv` | `Fallas_v12` |
| Cortes C1, C2 y con cable | `calcular_resultados_articulo.m`: `tabla_reconexion.csv` | `Reconexion_v12` |
| Condiciones comunes (y Tabla S19) | `calcular_resultados_articulo.m`: `tabla_condiciones_comunes.csv`, `tabla_un_solo_cambio.csv` | `Modelo_v12/*_esc1_v12A_*` |
| Segundo escenario | `calcular_resultados_articulo.m`: `tabla_escenario2.csv`; `eventos_escenario2.m` (eventos) | `Modelo_v12/*_esc2_v12A*` |
| Efecto del modelo corregido y de la resintonía (tres configuraciones) | `comparar_modelos_v12.m` | Configuraciones 1 y 2: `Modelo_v12_sintref/*_esc1_v11` y `*_esc1_v12A`; configuración 3: `Modelo_v12/*_esc1_v12A` |
| Figuras F01 a F04, F06 a F11 y F21 | `generar_figuras_articulo_n.m` (`D.IDIOMA = 'en'` para las del artículo; `'es'` para la versión en español) | `Nominal_v12`, `Reconexion_v12/Cable_wd2`; F07 usa los tiempos de `Diag_HIL` de la configuración del script; F09 y F10, `fis_tpsep_1block.fis` |

La relación completa figura o tabla → registro → script → ventana está en la Tabla S9 del material suplementario.

## 3. Orden para reproducir

1. (Opcional, Simulink) `crear_modelos_v12`, `crear_modelos_comun_v12` y `correr_comparacion_v12` generan `Datos/Modelo_v12/`.
2. `reproducir_replicas_v12` y `verificar_modelo_v12`, con `Modelo/Matlab` en la ruta.
3. `calcular_resultados_articulo`, desde cualquier carpeta: busca `Datos/` en la raíz del repositorio (la carpeta padre de `Analisis/`) y antes de calcular lista los registros que falten. Escribe `Analisis/resultados_v12/*.csv` y `resultados.mat`.
4. `calcular_ob_plc`, con `Datos/OB_PLC_v12/medir_ob_nominal_20261223.csv` (valor por omisión), desde la raíz del repositorio.
5. `contrastar_qp_cotas_todas`, en MATLAB con Optimization Toolbox, con `Datos/Nominal_v12/MPC` y `PLC/Simulacion_Trifasico_MPC_v12_M6_caja_S71200.scl` (los dos son los valores por omisión). Su salida es `Analisis/resultados_v12/salida_contrastar_qp_cotas_v12.txt`.
6. `comparar_modelos_v12` para la tabla del efecto del modelo y de la resintonía.
7. `generar_figuras_articulo_n`, en MATLAB, con `D.IDIOMA = 'en'` (figuras en `figuras_en/`) o `'es'` (en `figuras/`).

