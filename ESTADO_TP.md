# ESTADO DEL TRABAJO PRACTICO INTEGRADOR FINAL
## Sistema de Gestion de Biblioteca Universitaria - Grupo 4 (KC02814)

Revision estatica de la carpeta TP Grupo 4 realizada el 2026-06-22. No se ejecuto nada en mainframe.

Leyenda:
- [x] Completo a nivel codigo local
- [-] Parcial: existe base funcional, pero requiere ajuste o verificacion
- [ ] No implementado o no existe localmente

---

## Resumen general

La consigna pide:

- 4 programas batch COBOL: CARGINI, USUMANT, PRESTAM y REPORTES.
- 3 programas CICS: BIBMENU, BIBCONS y BIBPRES.
- Mapas BMS para las pantallas CICS.
- Tablas DB2 USUARIOS, LIBROS y PRESTAMOS.
- JCL de compilacion, ejecucion y SQL.
- Datos de prueba y evidencia de ejecucion.

Estado observado en TP Grupo 4:

- [x] Programas batch: existen CARGINI, USUMANT, PRESTAM y REPORTES con logica DB2 real.
- [-] CICS: existe solo BIBCONS. Faltan BIBMENU y BIBPRES.
- [-] BMS: existe solo el mapa BIBCONS y su copybook generado. Faltan mapas/copybooks de BIBMENU y BIBPRES.
- [-] DB2: existe DDL para tablas, indices, secuencia y grants, pero hay inconsistencias con BIBCONS y algunos indices documentados no existen.
- [-] JCL: existe base para batch, DB2 y CICS, pero varios miembros estan hardcodeados o no coinciden con la estructura local.
- [x] Datos de prueba: existen CSV para libros, usuarios y prestamos.
- [ ] Evidencia de testing: no se observaron capturas, spool, outputs finales ni bitacora de ejecucion.

---

## 1. Programas batch

### 1.1 CARGINI - Carga inicial de libros [x]

Archivo: KC02814.GRUPO4.COBOL.SOURCE/CARGINI.CBL

Implementado:

- Lectura secuencial de archivo ENTRADA.
- Parseo CSV con header.
- Validacion de campos obligatorios.
- Validacion de anio numerico y rango 1900-2100.
- Validacion de stock numerico y mayor a cero.
- Insercion en tabla KC03B1D.LIBROS.
- Control de SQLCODE.
- COMMIT ante exito y ROLLBACK ante error.
- Reporte paginado con cabecera, detalle y totales.

Falta ajustar o verificar:

- El comentario inicial todavia dice KC03XXX y describe entrada separada por espacios; el codigo real trabaja CSV. Conviene corregir el comentario para evitar confusion en la entrega.
- Confirmar en mainframe que el dataset de entrada tenga LRECL compatible con el FD de 200 caracteres.
- Confirmar que el CSV cargado no exceda longitudes de columnas DB2, especialmente titulo, autor, editorial y categoria.
- Confirmar si se espera validar codigo unico con SELECT previo o si alcanza con capturar SQLCODE de duplicado.

Estado: aceptable como completo, sujeto a prueba real.

### 1.2 USUMANT - Mantenimiento de usuarios [x]

Archivo: KC02814.GRUPO4.COBOL.SOURCE/USUMANT.CBL

Implementado:

- Lectura secuencial de archivo de novedades.
- Parseo de transacciones de alta, baja y modificacion.
- Validacion de operacion.
- Validacion de tipo de usuario E, D o A.
- Validacion de campos obligatorios.
- Validacion simple de email.
- Validacion de email unico en alta.
- Validacion de email en modificacion.
- INSERT para altas.
- UPDATE para modificaciones.
- UPDATE de estado y fecha de baja para bajas.
- COMMIT y ROLLBACK.
- Reporte con detalle y totales.

Falta ajustar o verificar:

- En modificacion, la validacion de email usa una cuenta mayor a 1. Conviene reemplazarla por una validacion explicita: buscar EMAIL igual al nuevo y COD_USUARIO distinto del usuario modificado.
- Confirmar que las bajas no deberian validar prestamos pendientes antes de desactivar usuario. La consigna pide control de usuarios con prestamos vencidos; no aclara si impide baja, pero seria una regla esperable.
- Confirmar formato real de fechas en DB2 y salida del reporte.
- Corregir comentario inicial con placeholders KC03XXX.

Estado: aceptable como completo, con mejora recomendada en validacion de email/modificacion.

### 1.3 PRESTAM - Procesamiento de prestamos [x]

Archivo: KC02814.GRUPO4.COBOL.SOURCE/PRESTAM.CBL

Implementado:

- Lectura secuencial de transacciones de prestamos y devoluciones.
- Validacion de tipo de transaccion P o D.
- Validacion de usuario existente y activo.
- Validacion de libro existente y activo.
- Validacion de stock disponible.
- Validacion de tope de prestamos por tipo de usuario.
- Validacion de prestamos vencidos del usuario.
- Busqueda de prestamo pendiente para devolucion.
- Alta de prestamo con NEXT VALUE FOR KC03B1D.SEQ_PRESTAMOS.
- Calculo de fecha limite segun tipo de usuario mediante SQL date arithmetic.
- Actualizacion de stock al prestar.
- Actualizacion de prestamo al devolver.
- Calculo de multa por dias de atraso.
- Actualizacion de stock al devolver.
- COMMIT y ROLLBACK.
- Reporte de proceso.

Falta ajustar o verificar:

- Confirmar que DATE(host-variable) acepte exactamente el formato que viene en DATOS_PRESTAMOS.csv.
- Confirmar que el compilador/precompilador acepte las expresiones SQL usadas para sumar dias y calcular multa.
- Confirmar atomicidad: para prestamo y devolucion hay mas de una operacion DB2. Debe quedar claro que ante error en el segundo UPDATE se hace ROLLBACK de todo lo anterior.
- Revisar si se debe marcar automaticamente prestamos como vencidos o solo bloquear por FECHA_LIMITE menor a fecha actual/transaccion.
- Corregir comentario inicial con placeholders KC03XXX.

Estado: completo a nivel codigo local, requiere prueba real en DB2.

### 1.4 REPORTES - Generacion de reportes [x]

Archivo: KC02814.GRUPO4.COBOL.SOURCE/REPORTES.CBL

Implementado:

- Lee archivo de entrada con fecha desde y fecha hasta.
- Valida formato YYYY-MM-DD.
- Valida que fecha desde no sea mayor que fecha hasta.
- Genera 4 secciones de reporte:
  - Libros mas prestados.
  - Usuarios con prestamos vencidos.
  - Estadisticas mensuales.
  - Inventario por categoria.
- Usa cursores DB2 DECLARE, OPEN, FETCH y CLOSE.
- Escribe cabeceras, detalles y totales.

Falta ajustar o verificar:

- Agregar o documentar el archivo de entrada esperado para REPORTES, porque no se ve un CSV/parametro especifico de fechas en DATA.INPUT.
- Verificar layout final del reporte real en spool/dataset de salida.
- Confirmar que las consultas coinciden con los nombres exactos de columnas del DDL. En REPORTES se ven nombres correctos como COD_LIBRO, TITULO, AUTOR, FECHA_PRESTAMO y CATEGORIA.
- Confirmar rendimiento/volumen: no parece critico para TP, pero los reportes dependen de indices utiles.

Estado: completo a nivel codigo local, falta dato de entrada y prueba real.

---

## 2. Programas CICS

### 2.1 BIBMENU - Menu principal [ ]

No existe localmente en KC02814.GRUPO4.COBOL.SOURCE.

Falta implementar:

- Fuente COBOL BIBMENU.CBL.
- Programa pseudoconversacional con EIBCALEN, EIBAID y COMMAREA.
- Primera entrada: limpiar mapa, mostrar menu y retornar con TRANSID del menu.
- ENTER: RECEIVE MAP, leer opcion y navegar.
- PF3/PF12 o salida: RETURN final.
- CLEAR: limpiar/redibujar pantalla.
- Navegacion a BIBCONS para consulta de libros.
- Navegacion a BIBPRES para prestamos/devoluciones.
- Mensajes para opciones no validas.
- Definir convencion real de transaccion: MENU u otra asignada por la catedra.

Falta integrar:

- Mapa BMS BIBMENU.
- Copybook generado BIBMENU en COBOL.COPYLIB.
- Compilacion CICS con COMPCICS adaptado.
- Instalacion/definicion CICS: PROGRAM, TRANSACTION y MAPSET.

Impacto:

- BIBCONS intenta volver a BIBMENU con XCTL. Sin BIBMENU, esa navegacion falla.
- La consigna exige BIBMENU como una de las 3 pantallas CICS.

### 2.2 BIBCONS - Consulta de libros [-]

Archivos:

- KC02814.GRUPO4.COBOL.SOURCE/BIBCONS.CBL
- KC02814.GRUPO4.COBOL.BMS.SORUCE/BIBCONS.CBL
- KC02814.GRUPO4.COBOL.COPYLIB/BIBCONS.CBL

Implementado:

- Programa CICS pseudoconversacional basico.
- COPY DFHAID.
- Copybook BIBCONS del mapa.
- COMMAREA para pagina actual.
- Manejo de ENTER, CLEAR, PF3, PF7 y PF8.
- RECEIVE MAP para leer criterios.
- SEND MAP para mostrar pantalla.
- RETURN TRANSID CONS con COMMAREA.
- Cursor DB2 para listar pagina de 10 libros.
- Filtros por codigo, titulo, autor y categoria.
- Mensaje de pagina y total.

Errores a corregir:

- El SQL usa FROM KC02814.LIBROS, pero el DDL crea KC03B1D.LIBROS. Hay que cambiar el owner o crear sinonimos/alias reales.
- El SQL usa columnas LIB_ESTADO, LIB_CODIGO, LIB_TITULO, LIB_AUTOR, LIB_CATEGORIA, LIB_ANIO_PUBLICACION, LIB_STOCK_DISPONIBLE y LIB_UBICACION. El DDL crea ESTADO, COD_LIBRO, TITULO, AUTOR, CATEGORIA, ANIO_PUBLICACION, STOCK_DISPONIBLE y UBICACION.
- Al volver con PF3 ejecuta XCTL PROGRAM BIBMENU, pero BIBMENU no existe localmente.
- El directorio BMS esta mal escrito como SORUCE. El JCL espera BMS.SOURCE.
- El mapa se llama MAPSET BIBCONS y MAP CONS. Eso puede estar bien, pero hay que confirmar que la definicion CICS y el JCL instalen ambos nombres correctamente.
- Revisar si las host variables DB2 deberian estar dentro de EXEC SQL BEGIN DECLARE SECTION y END DECLARE SECTION para el precompilador del entorno.
- Revisar el uso de SEND MAP sin FROM en ENVIAR-MAPA-CON-DATOS. Dependiendo del traductor CICS, puede tomar el area simbolica por nombre, pero es mas claro y portable indicar FROM(CONSO).
- Revisar que los campos de entrada no se pierdan al paginar. PREPARAR-SALIDA mueve LOW-VALUES a CONSO, lo que puede no preservar los criterios visualmente.
- Revisar que el skip de cursor no controle SQLCODE al saltear filas. Si por alguna inconsistencia la pagina queda fuera de rango, podria seguir haciendo FETCH sin cortar.

Falta ajustar en JCL/DB2:

- ASMBMS.jcl debe apuntar al dataset/carpeta real del BMS.
- COMPCICS.jcl debe compilar BIBCONS y linkear NAME segun el PROG real.
- BINDPKG.jcl debe bindear el package en la coleccion real usada por CICS DB2.
- Confirmar definicion CICS de transaccion CONS, programa BIBCONS y mapset BIBCONS.

Estado: parcialmente implementado. Es la unica pantalla CICS presente, pero requiere correcciones antes de considerarla funcional.

### 2.3 BIBPRES - Prestamos y devoluciones [ ]

No existe localmente en KC02814.GRUPO4.COBOL.SOURCE.

Falta implementar:

- Fuente COBOL BIBPRES.CBL.
- Mapa BMS BIBPRES.
- Copybook generado BIBPRES.
- Pantalla con operacion P/D, codigo usuario, codigo libro, datos de usuario, datos de libro, datos de prestamo y mensaje.
- Flujo pseudoconversacional con COMMAREA.
- ENTER para confirmar prestamo o devolucion.
- PF3 para volver a BIBMENU.
- CLEAR para limpiar pantalla.
- PF12 o salida si se adopta esa tecla.

Reglas DB2 que debe implementar BIBPRES para prestamo:

- Validar usuario existente y activo.
- Obtener tipo de usuario.
- Validar que el usuario no tenga prestamos vencidos.
- Contar prestamos pendientes del usuario.
- Comparar contra limite por tipo: estudiante 3, docente 10, administrativo 5.
- Validar libro existente y activo.
- Validar stock disponible mayor a 0.
- Calcular fecha limite segun tipo: estudiante 15 dias, docente 30 dias, administrativo 20 dias.
- Insertar prestamo con secuencia.
- Descontar stock disponible.
- COMMIT si todo salio bien; ROLLBACK ante cualquier error.
- Mostrar numero de prestamo, fecha y mensaje final.

Reglas DB2 que debe implementar BIBPRES para devolucion:

- Validar usuario existente.
- Validar libro existente.
- Buscar prestamo pendiente para usuario/libro.
- Calcular multa si fecha de devolucion supera fecha limite.
- Actualizar prestamo con fecha devolucion, estado D y multa.
- Incrementar stock disponible.
- COMMIT si todo salio bien; ROLLBACK ante cualquier error.
- Mostrar multa y mensaje final.

Puede reutilizar logica de PRESTAM.CBL como guia, adaptada a CICS.

Estado: no implementado.

---

## 3. Mapas BMS y copybooks de pantalla

### BIBCONS [-]

Existe:

- Mapa BMS en KC02814.GRUPO4.COBOL.BMS.SORUCE/BIBCONS.CBL.
- Copybook generado en KC02814.GRUPO4.COBOL.COPYLIB/BIBCONS.CBL.

Falta corregir/verificar:

- Renombrar o alinear el directorio SORUCE con BMS.SOURCE.
- Confirmar si el miembro BMS deberia llamarse BIBCONS o CONS segun convencion del mainframe.
- Confirmar que ASMBMS.jcl genere el copybook y el load del mapset en los datasets correctos.
- Confirmar que el copybook local no esta editado a mano y corresponde exactamente al mapa compilado.

### BIBMENU [ ]

Falta:

- Crear mapa BMS BIBMENU.
- Incluir campo de entrada OPCION.
- Incluir mensajes y ayudas de PF.
- Compilar mapa para generar copybook.

### BIBPRES [ ]

Falta:

- Crear mapa BMS BIBPRES.
- Campos minimos: tipo operacion, codigo usuario, codigo libro, nombre/tipo usuario, titulo/stock libro, numero prestamo, fechas, multa/mensaje.
- Compilar mapa para generar copybook.

---

## 4. Base de datos DB2 [-]

Archivo principal: KC02814.GRUPO4.JCL.SOURCE/RUNSQL.jcl

Implementado:

- Tablespaces G4USU, G4LIB y G4PRE.
- Tabla KC03B1D.USUARIOS.
- Tabla KC03B1D.LIBROS.
- Tabla KC03B1D.PRESTAMOS.
- Primary keys.
- Foreign keys de PRESTAMOS a LIBROS y USUARIOS.
- Check constraints para tipo usuario y estados.
- Secuencia KC03B1D.SEQ_PRESTAMOS.
- Indices ID4_USU_TIPO e ID4_LIB_CAT.
- Grants a KC03G23, KC03G1C y KC03B1E.

Falta ajustar o verificar:

- BIBCONS debe alinearse con este DDL. Hoy no coincide en owner ni nombres de columnas.
- Si se quieren mejorar consultas de prestamos, faltan indices utiles por COD_USUARIO + ESTADO, COD_LIBRO + ESTADO y FECHA_PRESTAMO/FECHA_LIMITE.
- El estado anterior mencionaba indices que el DDL no crea. Si se quieren declarar como completados, hay que agregarlos al DDL.
- Triggers de auditoria no estan implementados. Son opcionales segun consigna.
- DROPALL.jcl debe mantenerse sincronizado con todos los indices que se agreguen.

Estado: base DB2 suficiente para batch; requiere alineacion con CICS.

---

## 5. JCL [-]

### 5.1 RUNSQL.jcl [-]

Implementado:

- Crea tablespaces, tablas, indices, secuencia y grants.

Falta ajustar:

- Comentarios siguen diciendo reemplazar KC03XXX/Z en algunas partes aunque el codigo ya usa grupo 4.
- Si se agregan indices para prestamos/reportes, incorporarlos aca.
- Si se cambia owner o se crean aliases/synonyms para CICS, documentarlo aca.

### 5.2 DROPALL.jcl [-]

Implementado:

- Dropea indices secundarios, tablas y secuencia.

Falta ajustar:

- Sincronizar con todos los indices reales del DDL.
- Si se agregan nuevos indices, aliases o triggers, tambien deben dropearse.
- Comentarios conservan placeholders KC03XXX.

### 5.3 COMPDB2.jcl [-]

Implementado:

- Compilacion COBOL + DB2 para un programa.

Falta ajustar:

- Esta hardcodeado a REPORTES. Para compilar CARGINI, USUMANT o PRESTAM hay que editar SYSIN, DBRMLIB y SYSLMOD.
- Conviene crear un JCL por programa o parametrizar de forma clara.
- Confirmar que el plan/bind posterior use el DBRM correcto.

### 5.4 BINDRUN.jcl [-]

Implementado:

- Bind y ejecucion batch para CARGINI.

Falta ajustar:

- Esta hardcodeado a CARGINI.
- Para USUMANT, PRESTAM y REPORTES hay que cambiar MEMBER, RUN PROGRAM y DD de entrada.
- REPORTES requiere archivo de parametros de fecha; no queda documentado en este JCL.
- LRECL del reporte en BINDRUN aparece 134, mientras los FD/reportes suelen usar 133. Confirmar en mainframe.

### 5.5 BIDRUN.jcl [-]

Observacion:

- Parece un JCL alternativo/especifico de REPORTES.

Falta ajustar:

- Revisa datasets como KC03B1D.GRUPO4.REPORTES.REPORTES.OUTPUT, que parecen duplicar REPORTES.
- Confirmar si se usa realmente o eliminarlo/documentarlo para no confundir.

### 5.6 ASMBMS.jcl [-]

Implementado:

- Ensamblado BMS por DFHMAPS para BIBCONS.

Falta ajustar:

- El JCL espera HLQ.BMS.SOURCE, pero el mapa local esta bajo KC02814.GRUPO4.COBOL.BMS.SORUCE.
- Falta soporte real para BIBMENU y BIBPRES cuando existan sus mapas.
- Confirmar CICSHLQ en el entorno Marista.

### 5.7 COMPCICS.jcl [-]

Implementado:

- Compilacion CICS + SQL de BIBCONS.
- Link con DFHELII.

Falta ajustar:

- SET PROG cambia el fuente, pero el link-edit usa NAME BIBCONS(R) fijo. Debe usar el nombre del programa que se compile o tener un JCL por programa.
- Falta compilar BIBMENU y BIBPRES cuando existan.
- Confirmar si el entorno soporta PARM CICS y SQL integrados en IGYCRCTL. Si no, hay que usar flujo clasico: DB2 precompile, traductor CICS, COBOL, link-edit.
- Confirmar librerias CICSHLQ, DB2HLQ y COBHLQ reales.

### 5.8 BINDPKG.jcl [-]

Implementado:

- Bind package para BIBCONS.

Falta ajustar:

- SET COLLID=CURSOG04 no se usa realmente porque el SYSTSIN hardcodea PACKAGE(KC03B1E).
- Confirmar coleccion real usada por la region CICS DB2.
- Agregar packages para BIBPRES si usa DB2.
- BIBMENU probablemente no necesita DB2 si solo navega.

---

## 6. Copybooks [x]

Existen:

- CONSTANT.CBL.
- LIBROS.cbl.
- LINREP.CBL.
- MENSAJES.CBL.
- PRESTAMO.CBL.
- USUARIO.CBL.
- BIBCONS.CBL generado por BMS.

Falta ajustar o verificar:

- Faltan copybooks generados BIBMENU y BIBPRES.
- Confirmar que CONSTANT.CBL contiene limites de administrativos: maximo 5 y 20 dias. PRESTAM depende de esas reglas.
- Confirmar consistencia de nombres: la consigna menciona LIBRO; el repo usa LIBROS.cbl.

---

## 7. Datos de prueba [-]

Existen:

- DATOS_LIBROS.csv.
- DATOS_USUARIOS.csv.
- DATOS_PRESTAMOS.csv.

Falta:

- Archivo de entrada para REPORTES con fecha desde/hasta.
- Documentar el orden de ejecucion recomendado: RUNSQL, CARGINI, USUMANT, PRESTAM, REPORTES.
- Evidencia de resultados esperados por cada archivo.

---

## 8. Testing y evidencia [ ]

No se observaron evidencias locales de ejecucion.

Falta para entregar:

- Captura o spool de RUNSQL exitoso.
- Captura o spool de compilacion de cada programa batch.
- Captura o spool de ejecucion de CARGINI.
- Captura o spool de ejecucion de USUMANT.
- Captura o spool de ejecucion de PRESTAM.
- Captura o spool de ejecucion de REPORTES.
- Captura de CICS BIBMENU.
- Captura de CICS BIBCONS con busqueda exitosa y busqueda sin resultados.
- Captura de CICS BIBPRES para prestamo exitoso, devolucion exitosa y error de negocio.
- Casos de error documentados: duplicado, usuario inexistente, libro sin stock, usuario con vencidos, devolucion sin prestamo pendiente.

---

## 9. Pendientes priorizados

| Prioridad | Componente | Que falta hacer | Motivo |
|---|---|---|---|
| Alta | BIBCONS | Cambiar owner y columnas SQL para que coincidan con RUNSQL.jcl | Hoy puede fallar bind/ejecucion DB2 |
| Alta | BIBMENU | Implementar COBOL CICS, BMS y copybook | Requerido por consigna y por navegacion desde BIBCONS |
| Alta | BIBPRES | Implementar COBOL CICS, BMS y copybook | Requerido por consigna |
| Alta | BMS | Corregir estructura SORUCE/BMS.SOURCE y alinear ASMBMS.jcl | El JCL no apunta al mapa local actual |
| Alta | COMPCICS | Eliminar NAME BIBCONS(R) hardcodeado o crear JCL por programa | Si se compila otro CICS, generaria load incorrecto |
| Alta | BINDPKG | Confirmar coleccion package real y quitar hardcode contradictorio | CICS DB2 depende de esa configuracion |
| Media | REPORTES | Agregar archivo/documentacion de parametros fecha desde/hasta | Sin entrada clara no se puede ejecutar facil |
| Media | JCL batch | Crear JCL de compilacion/ejecucion por programa o parametrizar bien | Evita errores manuales al compilar/ejecutar |
| Media | DB2 | Agregar indices de prestamos si se quieren declarar como hechos | El estado anterior los mencionaba, pero no existen |
| Media | USUMANT | Mejorar validacion de email en modificacion con COD_USUARIO distinto | Evita falsos positivos/negativos |
| Media | Documentacion | Agregar orden de ejecucion y recursos CICS CEDA/CEMT | Necesario para demo y reproduccion |
| Media | Testing | Agregar evidencias de ejecucion y capturas | Entregable de consigna |
| Baja | Comentarios | Limpiar placeholders KC03XXX/GRUPOZ en comentarios | Reduce confusion |
| Baja | Auditoria | Agregar triggers si el grupo quiere sumar opcional | Opcional segun consigna |
