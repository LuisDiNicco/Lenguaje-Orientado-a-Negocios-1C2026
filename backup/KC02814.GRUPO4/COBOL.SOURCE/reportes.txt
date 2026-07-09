      ***************************************************************
      * PROGRAMA: REPORTES - GENERACION DE REPORTES ESTADISTICOS   *
      *                                                            *
      * ENTRADA: ARCHIVO CON FECHA DESDE Y HASTA                   *
      *          FORMATO: YYYY-MM-DD YYYY-MM-DD                    *
      * SALIDA : REPORTE FORMATEADO DE 133 POSICIONES              *
      *                                                            *
      * REPORTES:                                                  *
      * 1) LIBROS MAS PRESTADOS                                    *
      * 2) USUARIOS CON PRESTAMOS VENCIDOS                         *
      * 3) ESTADISTICAS MENSUALES                                  *
      * 4) INVENTARIO POR CATEGORIA                                *
      ***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPORTES.
       AUTHOR. GRUPO 4.
       DATE-WRITTEN. 14/06/2026.
       DATE-COMPILED.
      *
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-3090.
       OBJECT-COMPUTER. IBM-3090.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARCHIVO-ENTRADA ASSIGN TO ENTRADA
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STATUS-ENTRADA.
           SELECT ARCHIVO-REPORTE ASSIGN TO REPORTE
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STATUS-REPORTE.
      *
       DATA DIVISION.
       FILE SECTION.
       FD ARCHIVO-ENTRADA
           RECORD CONTAINS 21 CHARACTERS
           BLOCK CONTAINS 0 RECORDS
           DATA RECORD IS REG-ENTRADA.
       01 REG-ENTRADA                 PIC X(21).
      *
       FD ARCHIVO-REPORTE
           RECORDING MODE IS F
           RECORD CONTAINS 133 CHARACTERS
           BLOCK CONTAINS 0 RECORDS
           DATA RECORD IS REG-REPORTE.
       01 REG-REPORTE                 PIC X(133).
      *
       WORKING-STORAGE SECTION.
      *
      * AREA DE COMUNICACION SQL
      *
           EXEC SQL
               INCLUDE SQLCA
           END-EXEC.
      *
      * HOST VARIABLES
      *
           EXEC SQL BEGIN DECLARE SECTION END-EXEC.
      *
       01 HV-PARAMETROS.
           05 HV-FECHA-DESDE          PIC X(10).
           05 HV-FECHA-HASTA          PIC X(10).
      *
       01 HV-LIBROS-MAS-PRESTADOS.
           05 HV-LMP-COD-LIBRO        PIC X(10).
           05 HV-LMP-TITULO           PIC X(60).
           05 HV-LMP-AUTOR            PIC X(40).
           05 HV-LMP-CANTIDAD         PIC S9(9) COMP.
      *
       01 HV-USUARIOS-VENCIDOS.
           05 HV-UV-COD-USUARIO       PIC X(10).
           05 HV-UV-NOMBRE            PIC X(30).
           05 HV-UV-APELLIDO          PIC X(30).
           05 HV-UV-COD-LIBRO         PIC X(10).
           05 HV-UV-TITULO            PIC X(60).
           05 HV-UV-FECHA-LIMITE      PIC X(10).
           05 HV-UV-DIAS-ATRASO       PIC S9(9) COMP.
      *
       01 HV-ESTADISTICAS.
           05 HV-EST-ANIO             PIC S9(4) COMP.
           05 HV-EST-MES              PIC S9(2) COMP.
           05 HV-EST-PRESTAMOS        PIC S9(9) COMP.
           05 HV-EST-DEVOLUCIONES     PIC S9(9) COMP.
           05 HV-EST-MULTAS           PIC S9(7)V99 COMP-3.
      *
       01 HV-INVENTARIO.
           05 HV-INV-CATEGORIA        PIC X(20).
           05 HV-INV-TOTAL-LIBROS     PIC S9(9) COMP.
           05 HV-INV-STOCK-TOTAL      PIC S9(9) COMP.
           05 HV-INV-STOCK-DISP       PIC S9(9) COMP.
           05 HV-INV-PRESTADOS        PIC S9(9) COMP.

       01 HV-ESTADOS.
           05 HV-EST-PRESTAMO         PIC A(1) VALUE 'P'.
           05 HV-EST-VENCIDO          PIC A(1) VALUE 'V'.
           05 HV-EST-DEVOLUCION       PIC A(1) VALUE 'D' .
           05 HV-LIB-ACTIVO           PIC A(1) VALUE 'A'.
           05 HV-LIB-INACTIVO         PIC A(1) VALUE 'I'.
      *
           EXEC SQL END DECLARE SECTION END-EXEC.
      *
      * CONSTANTES Y MENSAJES
      *
           COPY CONSTANT.
           COPY MENSAJES.
      *
      * CONTADORES
      *
       01 WS-CONTADORES.
           05 WS-CONT-LEIDOS          PIC 9(7) VALUE ZERO.
           05 WS-CONT-PROCESADOS      PIC 9(7) VALUE ZERO.
           05 WS-CONT-ERRORES         PIC 9(7) VALUE ZERO.
           05 WS-CONT-REPORTES-GEN    PIC 9(2) VALUE ZERO.
           05 WS-CONT-FILAS-REPORTE   PIC 9(7) VALUE ZERO.
      *
      * VARIABLES DE CONTROL
      *
       01 WS-CONTROL.
           05 WS-FIN-ARCHIVO          PIC X(1) VALUE 'N'.
               88 WS-FIN-ARCHIVO-SI   VALUE 'S'.
           05 WS-RESULTADO            PIC X(1) VALUE 'N'.
               88 WS-RESULTADO-OK     VALUE 'S'.
           05 WS-NUEVA-PAGINA         PIC X(1) VALUE 'N'.
               88 WS-NUEVA-PAGINA-SI  VALUE 'S'.
      *
      * FILE STATUS
      *
       01 WS-FILE-STATUS.
           05 WS-STATUS-ENTRADA       PIC X(2) VALUE '00'.
               88 WS-ENTRADA-OK       VALUE '00'.
               88 WS-ENTRADA-EOF      VALUE '10'.
           05 WS-STATUS-REPORTE       PIC X(2) VALUE '00'.
               88 WS-REPORTE-OK       VALUE '00'.
      *
      * SQL STATUS
      *
       01 WS-SQL-STATUS.
           05 WS-SQLCODE              PIC S9(9) COMP.
               88 SQL-OK              VALUE 0.
               88 SQL-NOT-FOUND       VALUE 100.
      *
      * REGISTRO DE ENTRADA
      *
       01 WS-REGISTRO-ENTRADA.
           05 WS-ENT-FECHA-DESDE      PIC X(10).
           05 FILLER                  PIC X(1).
           05 WS-ENT-FECHA-HASTA      PIC X(10).
      *
      * LINEAS COMUNES
      *
           COPY LINREP.
      *
       01 WS-FECHA-PROCESO            PIC X(10).
       01 WS-FECHA-RAW                PIC X(8).
       01 WS-NUMERO-PAGINA            PIC 9(3) VALUE 1.
       01 WS-CONTADOR-LINEAS          PIC 9(2) VALUE 99.
       01 WS-TITULO-ACTUAL            PIC X(40).
      *
      * LINEAS PROPIAS DE REPORTES
      *
      *
       PROCEDURE DIVISION.
      *
       MAIN-PROGRAM.
           PERFORM INICIALIZAR
           PERFORM PROCESAR-ARCHIVO
           PERFORM FINALIZAR
           STOP RUN.
      *
       INICIALIZAR.
           DISPLAY 'INICIANDO PROGRAMA REPORTES'
           PERFORM OBTENER-FECHA-PROCESO
           PERFORM ABRIR-ARCHIVOS.
      *
       PROCESAR-ARCHIVO.
           PERFORM LEER-ENTRADA
           PERFORM UNTIL WS-FIN-ARCHIVO-SI
               PERFORM VALIDAR-REGISTRO
               IF WS-RESULTADO-OK
                   PERFORM PROCESAR-REGISTRO
               ELSE
                   PERFORM ESCRIBIR-ERROR
               END-IF
               PERFORM LEER-ENTRADA
           END-PERFORM.
      *
       FINALIZAR.
           PERFORM ESCRIBIR-TOTALES
           PERFORM CERRAR-ARCHIVOS
           DISPLAY 'REGISTROS LEIDOS:     ' WS-CONT-LEIDOS
           DISPLAY 'REGISTROS PROCESADOS: ' WS-CONT-PROCESADOS
           DISPLAY 'REGISTROS CON ERROR:  ' WS-CONT-ERRORES
           DISPLAY 'REPORTES GENERADOS:   ' WS-CONT-REPORTES-GEN
           DISPLAY 'PROGRAMA TERMINADO NORMALMENTE'.
      *
      * RUTINAS DE ARCHIVO
      *
       ABRIR-ARCHIVOS.
           OPEN INPUT ARCHIVO-ENTRADA
           IF NOT WS-ENTRADA-OK
               DISPLAY 'ERROR AL ABRIR ARCHIVO ENTRADA: '
                       WS-STATUS-ENTRADA
               STOP RUN
           END-IF
           OPEN OUTPUT ARCHIVO-REPORTE
           IF NOT WS-REPORTE-OK
               DISPLAY 'ERROR AL ABRIR ARCHIVO REPORTE: '
                       WS-STATUS-REPORTE
               STOP RUN
           END-IF.
      *
       LEER-ENTRADA.
           READ ARCHIVO-ENTRADA INTO WS-REGISTRO-ENTRADA
               AT END MOVE 'S' TO WS-FIN-ARCHIVO
               NOT AT END ADD 1 TO WS-CONT-LEIDOS
           END-READ.
      *
       CERRAR-ARCHIVOS.
           CLOSE ARCHIVO-ENTRADA
           CLOSE ARCHIVO-REPORTE.
      *
      * RUTINAS DE PROCESO
      *
       VALIDAR-REGISTRO.
           MOVE 'S' TO WS-RESULTADO
           IF WS-ENT-FECHA-DESDE = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-HASTA = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-DESDE (1:4) NOT NUMERIC
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-DESDE (6:2) NOT NUMERIC
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-DESDE (9:2) NOT NUMERIC
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-HASTA (1:4) NOT NUMERIC
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-HASTA (6:2) NOT NUMERIC
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-HASTA (9:2) NOT NUMERIC
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-DESDE (5:1) NOT = '-'
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-DESDE (8:1) NOT = '-'
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-HASTA (5:1) NOT = '-'
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-HASTA (8:1) NOT = '-'
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA-DESDE > WS-ENT-FECHA-HASTA
               MOVE 'N' TO WS-RESULTADO
           END-IF.
      *
       PROCESAR-REGISTRO.
           MOVE WS-ENT-FECHA-DESDE    TO HV-FECHA-DESDE
           MOVE WS-ENT-FECHA-HASTA    TO HV-FECHA-HASTA
           PERFORM GENERAR-REPORTES
           ADD 1 TO WS-CONT-PROCESADOS.
      *
       GENERAR-REPORTES.
           PERFORM REPORTE-LIBROS-MAS-PRESTADOS
           PERFORM REPORTE-USUARIOS-VENCIDOS
           PERFORM REPORTE-ESTADISTICAS-MENSUALES
           PERFORM REPORTE-INVENTARIO-CATEGORIA.
      *
      * REPORTE 1: TOP 10 LIBROS MAS PRESTADOS
      *
       REPORTE-LIBROS-MAS-PRESTADOS.
           DISPLAY 'GENERANDO REPORTE: LIBROS MAS PRESTADOS'
           MOVE 'LIBROS MAS PRESTADOS' TO WS-TITULO-ACTUAL
           PERFORM ESCRIBIR-CABECERA-SECCION
           WRITE REG-REPORTE FROM LINEA-TITULO-TOP
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           MOVE ZERO TO WS-CONT-FILAS-REPORTE
           EXEC SQL
               DECLARE C1 CURSOR FOR
               SELECT L.COD_LIBRO, L.TITULO, L.AUTOR, COUNT(*)
                 FROM KC03B1D.LIBROS L
                 JOIN KC03B1D.PRESTAMOS P
                   ON L.COD_LIBRO = P.COD_LIBRO
                WHERE P.FECHA_PRESTAMO
                      BETWEEN DATE(:HV-FECHA-DESDE)
                          AND DATE(:HV-FECHA-HASTA)
                GROUP BY L.COD_LIBRO, L.TITULO, L.AUTOR
                ORDER BY COUNT(*) DESC, L.TITULO
                FETCH FIRST 10 ROWS ONLY
           END-EXEC
           EXEC SQL
               OPEN C1
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               PERFORM FETCH-LIBROS-MAS-PRESTADOS
               PERFORM UNTIL SQL-NOT-FOUND
                   IF SQL-OK
                       PERFORM ESCRIBIR-DETALLE-TOP
                   ELSE
                       PERFORM INFORMAR-ERROR-SQL
                       MOVE 100 TO WS-SQLCODE
                   END-IF
                   IF NOT SQL-NOT-FOUND
                       PERFORM FETCH-LIBROS-MAS-PRESTADOS
                   END-IF
               END-PERFORM
               EXEC SQL
                   CLOSE C1
               END-EXEC
           ELSE
               PERFORM INFORMAR-ERROR-SQL
           END-IF
           PERFORM CERRAR-SECCION.
      *
       FETCH-LIBROS-MAS-PRESTADOS.
           EXEC SQL
               FETCH C1
                INTO :HV-LMP-COD-LIBRO,
                     :HV-LMP-TITULO,
                     :HV-LMP-AUTOR,
                     :HV-LMP-CANTIDAD
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE.
      *
       ESCRIBIR-DETALLE-TOP.
           IF WS-CONTADOR-LINEAS > 55
               PERFORM ESCRIBIR-CABECERA-SECCION
               WRITE REG-REPORTE FROM LINEA-TITULO-TOP
                   AFTER ADVANCING 1 LINE
               ADD 1 TO WS-CONTADOR-LINEAS
           END-IF
           MOVE HV-LMP-COD-LIBRO      TO LIN-TOP-CODIGO
           MOVE HV-LMP-TITULO         TO LIN-TOP-TITULO
           MOVE HV-LMP-AUTOR          TO LIN-TOP-AUTOR
           MOVE HV-LMP-CANTIDAD       TO LIN-TOP-CANTIDAD
           WRITE REG-REPORTE FROM LINEA-DETALLE-TOP
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           ADD 1 TO WS-CONT-FILAS-REPORTE.
      *
      * REPORTE 2: USUARIOS CON PRESTAMOS VENCIDOS
      *
       REPORTE-USUARIOS-VENCIDOS.
           DISPLAY 'GENERANDO REPORTE: USUARIOS CON PRESTAMOS VENCIDOS'
           MOVE 'USUARIOS CON PRESTAMOS VENCIDOS'
                                      TO WS-TITULO-ACTUAL
           PERFORM ESCRIBIR-CABECERA-SECCION
           WRITE REG-REPORTE FROM LINEA-TITULO-VENCIDOS
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           MOVE ZERO TO WS-CONT-FILAS-REPORTE
           EXEC SQL
               DECLARE C2 CURSOR FOR
               SELECT U.COD_USUARIO, U.NOMBRE, U.APELLIDO,
                      P.COD_LIBRO, L.TITULO,
                      CHAR(P.FECHA_LIMITE, ISO),
                      DAYS(CURRENT DATE) - DAYS(P.FECHA_LIMITE)
                 FROM KC03B1D.USUARIOS U
                 JOIN KC03B1D.PRESTAMOS P
                   ON U.COD_USUARIO = P.COD_USUARIO
                 JOIN KC03B1D.LIBROS L
                   ON P.COD_LIBRO = L.COD_LIBRO
                WHERE (P.ESTADO = :HV-EST-VENCIDO
                   OR (P.ESTADO = :HV-EST-PRESTAMO
                  AND P.FECHA_LIMITE < CURRENT DATE))
                  AND P.FECHA_LIMITE
                      BETWEEN DATE(:HV-FECHA-DESDE)
                          AND DATE(:HV-FECHA-HASTA)
                ORDER BY P.FECHA_LIMITE, U.APELLIDO, U.NOMBRE
           END-EXEC
           EXEC SQL
               OPEN C2
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               PERFORM FETCH-USUARIOS-VENCIDOS
               PERFORM UNTIL SQL-NOT-FOUND
                   IF SQL-OK
                       PERFORM ESCRIBIR-DETALLE-VENCIDOS
                   ELSE
                       PERFORM INFORMAR-ERROR-SQL
                       MOVE 100 TO WS-SQLCODE
                   END-IF
                   IF NOT SQL-NOT-FOUND
                       PERFORM FETCH-USUARIOS-VENCIDOS
                   END-IF
               END-PERFORM
               EXEC SQL
                   CLOSE C2
               END-EXEC
           ELSE
               PERFORM INFORMAR-ERROR-SQL
           END-IF
           PERFORM CERRAR-SECCION.
      *
       FETCH-USUARIOS-VENCIDOS.
           EXEC SQL
               FETCH C2
                INTO :HV-UV-COD-USUARIO,
                     :HV-UV-NOMBRE,
                     :HV-UV-APELLIDO,
                     :HV-UV-COD-LIBRO,
                     :HV-UV-TITULO,
                     :HV-UV-FECHA-LIMITE,
                     :HV-UV-DIAS-ATRASO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE.
      *
       ESCRIBIR-DETALLE-VENCIDOS.
           IF WS-CONTADOR-LINEAS > 55
               PERFORM ESCRIBIR-CABECERA-SECCION
               WRITE REG-REPORTE FROM LINEA-TITULO-VENCIDOS
                   AFTER ADVANCING 1 LINE
               ADD 1 TO WS-CONTADOR-LINEAS
           END-IF
           MOVE HV-UV-COD-USUARIO     TO LIN-VEN-USUARIO
           MOVE HV-UV-NOMBRE          TO LIN-VEN-NOMBRE
           MOVE HV-UV-COD-LIBRO       TO LIN-VEN-LIBRO
           MOVE HV-UV-TITULO          TO LIN-VEN-TITULO
           MOVE HV-UV-FECHA-LIMITE    TO LIN-VEN-FECHA
           MOVE HV-UV-DIAS-ATRASO     TO LIN-VEN-DIAS
           WRITE REG-REPORTE FROM LINEA-DETALLE-VENCIDOS
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           ADD 1 TO WS-CONT-FILAS-REPORTE.
      *
      * REPORTE 3: ESTADISTICAS MENSUALES
      *
       REPORTE-ESTADISTICAS-MENSUALES.
           DISPLAY 'GENERANDO REPORTE: ESTADISTICAS MENSUALES'
           MOVE 'ESTADISTICAS MENSUALES' TO WS-TITULO-ACTUAL
           PERFORM ESCRIBIR-CABECERA-SECCION
           WRITE REG-REPORTE FROM LINEA-TITULO-ESTAD
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           MOVE ZERO TO WS-CONT-FILAS-REPORTE
           EXEC SQL
               DECLARE C3 CURSOR FOR
               SELECT YEAR(FECHA_PRESTAMO),
                      MONTH(FECHA_PRESTAMO),
                      COUNT(*),
                      SUM(CASE WHEN ESTADO = :HV-EST-DEVOLUCION
                      THEN 1 ELSE 0 END),
                      COALESCE(SUM(MULTA), 0)
                 FROM KC03B1D.PRESTAMOS
                WHERE FECHA_PRESTAMO
                      BETWEEN DATE(:HV-FECHA-DESDE)
                          AND DATE(:HV-FECHA-HASTA)
                GROUP BY YEAR(FECHA_PRESTAMO),
                         MONTH(FECHA_PRESTAMO)
                ORDER BY YEAR(FECHA_PRESTAMO),
                         MONTH(FECHA_PRESTAMO)
           END-EXEC
           EXEC SQL
               OPEN C3
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               PERFORM FETCH-ESTADISTICAS
               PERFORM UNTIL SQL-NOT-FOUND
                   IF SQL-OK
                       PERFORM ESCRIBIR-DETALLE-ESTAD
                   ELSE
                       PERFORM INFORMAR-ERROR-SQL
                       MOVE 100 TO WS-SQLCODE
                   END-IF
                   IF NOT SQL-NOT-FOUND
                       PERFORM FETCH-ESTADISTICAS
                   END-IF
               END-PERFORM
               EXEC SQL
                   CLOSE C3
               END-EXEC
           ELSE
               PERFORM INFORMAR-ERROR-SQL
           END-IF
           PERFORM CERRAR-SECCION.
      *
       FETCH-ESTADISTICAS.
           EXEC SQL
               FETCH C3
                INTO :HV-EST-ANIO,
                     :HV-EST-MES,
                     :HV-EST-PRESTAMOS,
                     :HV-EST-DEVOLUCIONES,
                     :HV-EST-MULTAS
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE.
      *
       ESCRIBIR-DETALLE-ESTAD.
           IF WS-CONTADOR-LINEAS > 55
               PERFORM ESCRIBIR-CABECERA-SECCION
               WRITE REG-REPORTE FROM LINEA-TITULO-ESTAD
                   AFTER ADVANCING 1 LINE
               ADD 1 TO WS-CONTADOR-LINEAS
           END-IF
           MOVE HV-EST-ANIO           TO LIN-EST-ANIO
           MOVE HV-EST-MES            TO LIN-EST-MES
           MOVE HV-EST-PRESTAMOS      TO LIN-EST-PRESTAMOS
           MOVE HV-EST-DEVOLUCIONES   TO LIN-EST-DEVOLUCIONES
           MOVE HV-EST-MULTAS         TO LIN-EST-MULTAS
           WRITE REG-REPORTE FROM LINEA-DETALLE-ESTAD
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           ADD 1 TO WS-CONT-FILAS-REPORTE.
      *
      * REPORTE 4: INVENTARIO POR CATEGORIA
      *
       REPORTE-INVENTARIO-CATEGORIA.
           DISPLAY 'GENERANDO REPORTE: INVENTARIO POR CATEGORIA'
           MOVE 'INVENTARIO POR CATEGORIA' TO WS-TITULO-ACTUAL
           PERFORM ESCRIBIR-CABECERA-SECCION
           WRITE REG-REPORTE FROM LINEA-TITULO-INVENTARIO
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           MOVE ZERO TO WS-CONT-FILAS-REPORTE
           EXEC SQL
               DECLARE C4 CURSOR FOR
               SELECT CATEGORIA,
                      COUNT(*),
                      COALESCE(SUM(STOCK_TOTAL), 0),
                      COALESCE(SUM(STOCK_DISPONIBLE), 0),
                      COALESCE(SUM(STOCK_TOTAL - STOCK_DISPONIBLE), 0)
                 FROM KC03B1D.LIBROS
                WHERE ESTADO = :HV-LIB-ACTIVO
                GROUP BY CATEGORIA
                ORDER BY CATEGORIA
           END-EXEC
           EXEC SQL
               OPEN C4
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               PERFORM FETCH-INVENTARIO
               PERFORM UNTIL SQL-NOT-FOUND
                   IF SQL-OK
                       PERFORM ESCRIBIR-DETALLE-INVENTARIO
                   ELSE
                       PERFORM INFORMAR-ERROR-SQL
                       MOVE 100 TO WS-SQLCODE
                   END-IF
                   IF NOT SQL-NOT-FOUND
                       PERFORM FETCH-INVENTARIO
                   END-IF
               END-PERFORM
               EXEC SQL
                   CLOSE C4
               END-EXEC
           ELSE
               PERFORM INFORMAR-ERROR-SQL
           END-IF
           PERFORM CERRAR-SECCION.
      *
       FETCH-INVENTARIO.
           EXEC SQL
               FETCH C4
                INTO :HV-INV-CATEGORIA,
                     :HV-INV-TOTAL-LIBROS,
                     :HV-INV-STOCK-TOTAL,
                     :HV-INV-STOCK-DISP,
                     :HV-INV-PRESTADOS
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE.
      *
       ESCRIBIR-DETALLE-INVENTARIO.
           IF WS-CONTADOR-LINEAS > 55
               PERFORM ESCRIBIR-CABECERA-SECCION
               WRITE REG-REPORTE FROM LINEA-TITULO-INVENTARIO
                   AFTER ADVANCING 1 LINE
               ADD 1 TO WS-CONTADOR-LINEAS
           END-IF
           MOVE HV-INV-CATEGORIA      TO LIN-INV-CATEGORIA
           MOVE HV-INV-TOTAL-LIBROS   TO LIN-INV-TOTAL-LIBROS
           MOVE HV-INV-STOCK-TOTAL    TO LIN-INV-STOCK-TOTAL
           MOVE HV-INV-STOCK-DISP     TO LIN-INV-STOCK-DISP
           MOVE HV-INV-PRESTADOS      TO LIN-INV-PRESTADOS
           WRITE REG-REPORTE FROM LINEA-DETALLE-INVENTARIO
               AFTER ADVANCING 1 LINE
           ADD 1 TO WS-CONTADOR-LINEAS
           ADD 1 TO WS-CONT-FILAS-REPORTE.
      *
      * RUTINAS DE REPORTE
      *
       ESCRIBIR-CABECERA-SECCION.
           MOVE 'N' TO WS-NUEVA-PAGINA
           IF WS-CONTADOR-LINEAS > 55
               MOVE 'S' TO WS-NUEVA-PAGINA
               PERFORM SALTO-PAGINA
           ELSE
               WRITE REG-REPORTE FROM LINEA-SEPARADOR
                   AFTER ADVANCING 2 LINES
               ADD 2 TO WS-CONTADOR-LINEAS
           END-IF
           MOVE WS-FECHA-PROCESO      TO LIN-FECHA
           MOVE WS-TITULO-ACTUAL      TO LIN-TITULO-REPORTE
           MOVE WS-NUMERO-PAGINA      TO LIN-NUMERO-PAGINA
           WRITE REG-REPORTE FROM LINEA-CABECERA-3
               AFTER ADVANCING 1 LINE
           WRITE REG-REPORTE FROM LINEA-SEPARADOR
               AFTER ADVANCING 1 LINE
           MOVE HV-FECHA-DESDE        TO LIN-PER-DESDE
           MOVE HV-FECHA-HASTA        TO LIN-PER-HASTA
           WRITE REG-REPORTE FROM LINEA-PERIODO
               AFTER ADVANCING 1 LINE
           ADD 4 TO WS-CONTADOR-LINEAS
           IF WS-NUEVA-PAGINA-SI
               ADD 1 TO WS-NUMERO-PAGINA
           END-IF.
      *
       SALTO-PAGINA.
           WRITE REG-REPORTE FROM LINEA-CABECERA-1
               AFTER ADVANCING PAGE
           WRITE REG-REPORTE FROM LINEA-CABECERA-2
               AFTER ADVANCING 1 LINE
           MOVE 2 TO WS-CONTADOR-LINEAS.
      *
       CERRAR-SECCION.
           IF WS-CONT-FILAS-REPORTE = ZERO
               MOVE WS-TITULO-ACTUAL  TO LIN-SIN-DATOS-REPORTE
               WRITE REG-REPORTE FROM LINEA-SIN-DATOS
                   AFTER ADVANCING 1 LINE
               ADD 1 TO WS-CONTADOR-LINEAS
           END-IF
           MOVE WS-CONT-FILAS-REPORTE TO LIN-TOTAL-FILAS
           WRITE REG-REPORTE FROM LINEA-TOTAL-FILAS
               AFTER ADVANCING 2 LINES
           ADD 2 TO WS-CONTADOR-LINEAS
           ADD 1 TO WS-CONT-REPORTES-GEN.
      *
       ESCRIBIR-ERROR.
           DISPLAY 'REGISTRO CON ERROR - LINEA: ' WS-CONT-LEIDOS
           DISPLAY 'FECHA DESDE: ' WS-ENT-FECHA-DESDE
           DISPLAY 'FECHA HASTA: ' WS-ENT-FECHA-HASTA
           ADD 1 TO WS-CONT-ERRORES.
      *
       ESCRIBIR-TOTALES.
           MOVE WS-CONT-LEIDOS        TO LIN-TOTAL-REGISTROS
           WRITE REG-REPORTE FROM LINEA-TOTAL-REGISTROS
               AFTER ADVANCING 3 LINES
           MOVE WS-CONT-ERRORES       TO LIN-TOTAL-ERRORES
           WRITE REG-REPORTE FROM LINEA-TOTAL-ERRORES
               AFTER ADVANCING 1 LINE.
      *
       INFORMAR-ERROR-SQL.
           DISPLAY 'ERROR SQL REPORTES: ' SQLCODE
           DISPLAY 'ESTADO ERROR SQL: ' SQLSTATE
           ADD 1 TO WS-CONT-ERRORES.
      *
       OBTENER-FECHA-PROCESO.
           ACCEPT WS-FECHA-RAW FROM DATE YYYYMMDD
           MOVE WS-FECHA-RAW (1:4)    TO WS-FECHA-PROCESO (1:4)
           MOVE '-'                   TO WS-FECHA-PROCESO (5:1)
           MOVE WS-FECHA-RAW (5:2)    TO WS-FECHA-PROCESO (6:2)
           MOVE '-'                   TO WS-FECHA-PROCESO (8:1)
           MOVE WS-FECHA-RAW (7:2)    TO WS-FECHA-PROCESO (9:2).
