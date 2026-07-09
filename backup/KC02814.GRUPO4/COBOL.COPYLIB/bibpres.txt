       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIBPRES.
       AUTHOR. GRUPO 4.
       DATE-WRITTEN. 22/06/2026.
      *****************************************************************
      * PROGRAMA: BIBPRES - PRESTAMOS Y DEVOLUCIONES CICS             *
      * DESCRIPCION: PANTALLA PSEUDOCONVERSACIONAL PARA OPERAR        *
      *              PRESTAMOS Y DEVOLUCIONES EN DB2.                 *
      *                                                               *
      * TRANSACCION ESPERADA: PRES                                    *
      * MAPSET: BIBPRES                                               *
      * MAPA: PRES                                                    *
      *****************************************************************

       DATA DIVISION.

       WORKING-STORAGE SECTION.
       COPY DFHAID.
       COPY BIBPRES.

       01  WS-VARIABLES.
           05 WS-RESP                 PIC S9(8) COMP VALUE 0.
           05 WS-SQLCODE              PIC S9(9) COMP VALUE 0.
              88 SQL-OK               VALUE 0.
              88 SQL-NOT-FOUND        VALUE 100.
           05 WS-DB2-RESULTADO        PIC X VALUE 'N'.
              88 WS-DB2-OK            VALUE 'S'.
           05 WS-ACCION               PIC X VALUE SPACE.
           05 WS-FECHA-DB2            PIC X(10) VALUE SPACES.
           05 WS-FECHA-RAW            PIC X(8) VALUE SPACES.
           05 WS-HORA-CICS            PIC S9(15) COMP-3 VALUE ZERO.
           05 WS-MSG-SALIDA           PIC X(60)
              VALUE 'SALIENDO DE PRESTAMOS Y DEVOLUCIONES'.

       01  WS-COMMAREA.
           05 CA-ESTADO               PIC X VALUE 'P'.
           05 CA-ULTIMA-OPERACION     PIC X VALUE SPACE.
           05 CA-ULTIMO-USUARIO       PIC X(10) VALUE SPACES.
           05 CA-ULTIMO-LIBRO         PIC X(10) VALUE SPACES.
           05 FILLER                  PIC X(58) VALUE SPACES.

      *
      * AREA DE COMUNICACION SQL
      *
           EXEC SQL INCLUDE SQLCA END-EXEC.

           EXEC SQL BEGIN DECLARE SECTION END-EXEC.

       01  HV-PRESTAMO.
           05 HV-NUM-PRESTAMO         PIC S9(9) COMP VALUE ZERO.
           05 HV-COD-LIBRO            PIC X(10).
           05 HV-COD-USUARIO          PIC X(10).
           05 HV-FECHA-HOY            PIC X(10).
           05 HV-FECHA-LIMITE         PIC X(10).
           05 HV-ESTADO-PRESTAMO      PIC X(1).
           05 HV-MULTA                PIC S9(5)V99 COMP-3 VALUE ZERO.
           05 HV-OBSERVACIONES        PIC X(100).

       01  HV-USUARIO.
           05 HV-USU-NOMBRE           PIC X(30).
           05 HV-USU-APELLIDO         PIC X(30).
           05 HV-USU-TIPO             PIC X(1).
           05 HV-USU-ESTADO           PIC X(1).

       01  HV-LIBRO.
           05 HV-LIB-TITULO           PIC X(60).
           05 HV-LIB-ESTADO           PIC X(1).
           05 HV-LIB-STOCK-DISP       PIC S9(9) COMP VALUE ZERO.

       01  HV-REGLAS.
           05 HV-CANT-PRESTAMOS       PIC S9(9) COMP VALUE ZERO.
           05 HV-CANT-VENCIDOS        PIC S9(9) COMP VALUE ZERO.
           05 HV-DIAS-PRESTAMO        PIC S9(9) COMP VALUE ZERO.
           05 HV-MAX-PRESTAMOS        PIC S9(9) COMP VALUE ZERO.
           05 HV-MULTA-DIA            PIC S9(3)V99 COMP-3 VALUE ZERO.

           EXEC SQL END DECLARE SECTION END-EXEC.

       COPY CONSTANT.

       LINKAGE SECTION.
       01  DFHCOMMAREA                PIC X(80).

       PROCEDURE DIVISION.

       MAIN-LOGIC.
           IF EIBCALEN > ZERO
               MOVE DFHCOMMAREA TO WS-COMMAREA
           ELSE
               MOVE 'P' TO CA-ESTADO
               MOVE SPACE TO CA-ULTIMA-OPERACION
               MOVE SPACES TO CA-ULTIMO-USUARIO
               MOVE SPACES TO CA-ULTIMO-LIBRO
           END-IF

           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                    PERFORM MOSTRAR-PRIMERA-VEZ
               WHEN EIBAID = DFHCLEAR
                    PERFORM MOSTRAR-PRIMERA-VEZ
               WHEN EIBAID = DFHPF3
                    PERFORM VOLVER-AL-MENU
               WHEN EIBAID = DFHPF12
                    PERFORM SALIR-SISTEMA
               WHEN EIBAID = DFHENTER
                    PERFORM PROCESAR-ENTRADA
               WHEN OTHER
                    MOVE LOW-VALUES TO PRESO
                    MOVE 'TECLA NO VALIDA - USE ENTER, PF3 O PF12'
                         TO MSGO
                    PERFORM ENVIAR-PANTALLA
           END-EVALUATE

           PERFORM RETORNAR-PRES.

      *--------------------------------------------------------------
      *   PRIMERA ENTRADA / CLEAR
      *--------------------------------------------------------------
       MOSTRAR-PRIMERA-VEZ.
           MOVE LOW-VALUES TO PRESO
           MOVE 'INGRESE P=PRESTAMO O D=DEVOLUCION Y PRESIONE ENTER'
                TO MSGO
           PERFORM ENVIAR-PANTALLA.

      *--------------------------------------------------------------
      *   LEER MAPA Y DISPARAR OPERACION
      *--------------------------------------------------------------
       PROCESAR-ENTRADA.
           EXEC CICS RECEIVE MAP('PRES')
                MAPSET('BIBPRES')
                INTO(PRESI)
                RESP(WS-RESP)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE LOW-VALUES TO PRESO
               MOVE 'NO SE RECIBIERON DATOS DE LA PANTALLA' TO MSGO
               PERFORM ENVIAR-PANTALLA
               EXIT PARAGRAPH
           END-IF

           MOVE TRATIPOI TO WS-ACCION
           MOVE USUCODI  TO HV-COD-USUARIO
           MOVE LIBCODI  TO HV-COD-LIBRO
           MOVE WS-ACCION TO CA-ULTIMA-OPERACION
           MOVE HV-COD-USUARIO TO CA-ULTIMO-USUARIO
           MOVE HV-COD-LIBRO TO CA-ULTIMO-LIBRO

           PERFORM VALIDAR-ENTRADA-PANTALLA

           IF WS-DB2-OK
               PERFORM OBTENER-FECHA-ACTUAL
           END-IF

           IF WS-DB2-OK
               EVALUATE WS-ACCION
                   WHEN 'P'
                        PERFORM PROCESAR-PRESTAMO
                   WHEN 'p'
                        MOVE 'P' TO WS-ACCION
                        PERFORM PROCESAR-PRESTAMO
                   WHEN 'D'
                        PERFORM PROCESAR-DEVOLUCION
                   WHEN 'd'
                        MOVE 'D' TO WS-ACCION
                        PERFORM PROCESAR-DEVOLUCION
                   WHEN OTHER
                        MOVE 'N' TO WS-DB2-RESULTADO
                        MOVE 'OPERACION INVALIDA. USE P O D' TO MSGO
               END-EVALUATE
           END-IF

           PERFORM ENVIAR-PANTALLA.

      *--------------------------------------------------------------
      *   VALIDACIONES BASICAS DE PANTALLA
      *--------------------------------------------------------------
       VALIDAR-ENTRADA-PANTALLA.
           MOVE 'S' TO WS-DB2-RESULTADO
           MOVE LOW-VALUES TO PRESO
           MOVE WS-ACCION TO TRATIPOO
           MOVE HV-COD-USUARIO TO USUCODO
           MOVE HV-COD-LIBRO TO LIBCODO

           IF NOT (WS-ACCION = 'P' OR WS-ACCION = 'p'
                OR WS-ACCION = 'D' OR WS-ACCION = 'd')
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'OPERACION INVALIDA. USE P O D' TO MSGO
           END-IF

           IF HV-COD-USUARIO = SPACES
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'INGRESE CODIGO DE USUARIO' TO MSGO
           END-IF

           IF HV-COD-LIBRO = SPACES
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'INGRESE CODIGO DE LIBRO' TO MSGO
           END-IF.

      *--------------------------------------------------------------
      *   FECHA ACTUAL CICS -> YYYY-MM-DD
      *--------------------------------------------------------------
       OBTENER-FECHA-ACTUAL.
           EXEC CICS ASKTIME
                ABSTIME(WS-HORA-CICS)
           END-EXEC

           EXEC CICS FORMATTIME
                ABSTIME(WS-HORA-CICS)
                YYYYMMDD(WS-FECHA-RAW)
           END-EXEC

           MOVE WS-FECHA-RAW(1:4) TO WS-FECHA-DB2(1:4)
           MOVE '-'               TO WS-FECHA-DB2(5:1)
           MOVE WS-FECHA-RAW(5:2) TO WS-FECHA-DB2(6:2)
           MOVE '-'               TO WS-FECHA-DB2(8:1)
           MOVE WS-FECHA-RAW(7:2) TO WS-FECHA-DB2(9:2)
           MOVE WS-FECHA-DB2      TO HV-FECHA-HOY.

      *--------------------------------------------------------------
      *   PRESTAMO
      *--------------------------------------------------------------
       PROCESAR-PRESTAMO.
           PERFORM OBTENER-USUARIO
           IF WS-DB2-OK
               PERFORM OBTENER-LIBRO
           END-IF
           IF WS-DB2-OK
               PERFORM OBTENER-REGLAS-USUARIO
           END-IF
           IF WS-DB2-OK
               PERFORM CONTAR-PRESTAMOS-ACTIVOS
           END-IF
           IF WS-DB2-OK
               PERFORM CONTAR-PRESTAMOS-VENCIDOS
           END-IF
           IF WS-DB2-OK
               PERFORM OBTENER-NUMERO-PRESTAMO
           END-IF
           IF WS-DB2-OK
               PERFORM INSERTAR-PRESTAMO
           END-IF
           IF WS-DB2-OK
               PERFORM DESCONTAR-STOCK
           END-IF

           IF WS-DB2-OK
               EXEC CICS SYNCPOINT END-EXEC
               MOVE 'PRESTAMO REGISTRADO CORRECTAMENTE' TO MSGO
               MOVE HV-NUM-PRESTAMO TO NUMPREO
               MOVE HV-FECHA-HOY TO FECPREO
               MOVE HV-FECHA-LIMITE TO FECLIMO
           ELSE
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF

           PERFORM MOVER-DATOS-SALIDA.

      *--------------------------------------------------------------
      *   DEVOLUCION
      *--------------------------------------------------------------
       PROCESAR-DEVOLUCION.
           PERFORM OBTENER-USUARIO
           IF WS-DB2-OK
               PERFORM OBTENER-LIBRO-SIN-STOCK
           END-IF
           IF WS-DB2-OK
               PERFORM OBTENER-PRESTAMO-PENDIENTE
           END-IF
           IF WS-DB2-OK
               PERFORM ACTUALIZAR-DEVOLUCION
           END-IF
           IF WS-DB2-OK
               PERFORM OBTENER-MULTA-ACTUALIZADA
           END-IF
           IF WS-DB2-OK
               PERFORM SUMAR-STOCK
           END-IF

           IF WS-DB2-OK
               EXEC CICS SYNCPOINT END-EXEC
               MOVE 'DEVOLUCION PROCESADA CORRECTAMENTE' TO MSGO
               MOVE HV-NUM-PRESTAMO TO NUMPREO
               MOVE HV-FECHA-HOY TO FECPREO
               MOVE HV-MULTA TO MULTAO
           ELSE
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF

           PERFORM MOVER-DATOS-SALIDA.

      *--------------------------------------------------------------
      *   CONSULTAS Y VALIDACIONES DB2
      *--------------------------------------------------------------
       OBTENER-USUARIO.
           EXEC SQL
               SELECT NOMBRE, APELLIDO, TIPO_USUARIO, ESTADO
                 INTO :HV-USU-NOMBRE, :HV-USU-APELLIDO,
                      :HV-USU-TIPO, :HV-USU-ESTADO
                 FROM KC03B1D.USUARIOS
                WHERE COD_USUARIO = :HV-COD-USUARIO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                    IF HV-USU-ESTADO NOT = 'A'
                        MOVE 'N' TO WS-DB2-RESULTADO
                        MOVE 'USUARIO INACTIVO' TO MSGO
                    END-IF
               WHEN SQL-NOT-FOUND
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'USUARIO NO EXISTE' TO MSGO
               WHEN OTHER
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'ERROR DB2 AL BUSCAR USUARIO' TO MSGO
           END-EVALUATE.

       OBTENER-LIBRO.
           EXEC SQL
               SELECT TITULO, ESTADO, STOCK_DISPONIBLE
                 INTO :HV-LIB-TITULO, :HV-LIB-ESTADO,
                      :HV-LIB-STOCK-DISP
                 FROM KC03B1D.LIBROS
                WHERE COD_LIBRO = :HV-COD-LIBRO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                    IF HV-LIB-ESTADO NOT = 'A'
                        MOVE 'N' TO WS-DB2-RESULTADO
                        MOVE 'LIBRO INACTIVO' TO MSGO
                    ELSE
                        IF HV-LIB-STOCK-DISP <= ZERO
                            MOVE 'N' TO WS-DB2-RESULTADO
                            MOVE 'LIBRO SIN STOCK DISPONIBLE' TO MSGO
                        END-IF
                    END-IF
               WHEN SQL-NOT-FOUND
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'LIBRO NO EXISTE' TO MSGO
               WHEN OTHER
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'ERROR DB2 AL BUSCAR LIBRO' TO MSGO
           END-EVALUATE.

       OBTENER-LIBRO-SIN-STOCK.
           EXEC SQL
               SELECT TITULO, ESTADO, STOCK_DISPONIBLE
                 INTO :HV-LIB-TITULO, :HV-LIB-ESTADO,
                      :HV-LIB-STOCK-DISP
                 FROM KC03B1D.LIBROS
                WHERE COD_LIBRO = :HV-COD-LIBRO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                    IF HV-LIB-ESTADO NOT = 'A'
                        MOVE 'N' TO WS-DB2-RESULTADO
                        MOVE 'LIBRO INACTIVO' TO MSGO
                    END-IF
               WHEN SQL-NOT-FOUND
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'LIBRO NO EXISTE' TO MSGO
               WHEN OTHER
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'ERROR DB2 AL BUSCAR LIBRO' TO MSGO
           END-EVALUATE.

       OBTENER-REGLAS-USUARIO.
           EVALUATE HV-USU-TIPO
               WHEN 'E'
                    MOVE CONST-DIAS-PRESTAMO-EST TO HV-DIAS-PRESTAMO
                    MOVE CONST-MAX-LIBROS-EST    TO HV-MAX-PRESTAMOS
               WHEN 'D'
                    MOVE CONST-DIAS-PRESTAMO-DOC TO HV-DIAS-PRESTAMO
                    MOVE CONST-MAX-LIBROS-DOC    TO HV-MAX-PRESTAMOS
               WHEN 'A'
                    MOVE CONST-DIAS-PRESTAMO-ADM TO HV-DIAS-PRESTAMO
                    MOVE CONST-MAX-LIBROS-ADM    TO HV-MAX-PRESTAMOS
               WHEN OTHER
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'TIPO DE USUARIO INVALIDO' TO MSGO
           END-EVALUATE
           MOVE CONST-MULTA-DIA TO HV-MULTA-DIA.

       CONTAR-PRESTAMOS-ACTIVOS.
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-CANT-PRESTAMOS
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_USUARIO = :HV-COD-USUARIO
                  AND ESTADO = 'P'
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL CONTAR PRESTAMOS' TO MSGO
           END-IF
           IF WS-DB2-OK
              AND HV-CANT-PRESTAMOS >= HV-MAX-PRESTAMOS
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'USUARIO SUPERA MAXIMO DE PRESTAMOS' TO MSGO
           END-IF.

       CONTAR-PRESTAMOS-VENCIDOS.
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-CANT-VENCIDOS
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_USUARIO = :HV-COD-USUARIO
                  AND ESTADO = 'P'
                  AND FECHA_LIMITE < DATE(:HV-FECHA-HOY)
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL CONTAR VENCIDOS' TO MSGO
           END-IF
           IF WS-DB2-OK
              AND HV-CANT-VENCIDOS > ZERO
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'USUARIO CON PRESTAMOS VENCIDOS' TO MSGO
           END-IF.

       OBTENER-NUMERO-PRESTAMO.
           EXEC SQL
               SELECT NEXT VALUE FOR KC03B1D.SEQ_PRESTAMOS
                 INTO :HV-NUM-PRESTAMO
                 FROM SYSIBM.SYSDUMMY1
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL OBTENER NUMERO' TO MSGO
           END-IF.

       INSERTAR-PRESTAMO.
           MOVE ZERO TO HV-MULTA
           MOVE 'P' TO HV-ESTADO-PRESTAMO
           MOVE SPACES TO HV-OBSERVACIONES
           EXEC SQL
               INSERT INTO KC03B1D.PRESTAMOS
                   (NUM_PRESTAMO, COD_LIBRO, COD_USUARIO,
                    FECHA_PRESTAMO, FECHA_LIMITE, ESTADO,
                    MULTA, OBSERVACIONES)
               VALUES
                   (:HV-NUM-PRESTAMO, :HV-COD-LIBRO,
                    :HV-COD-USUARIO, DATE(:HV-FECHA-HOY),
                    DATE(:HV-FECHA-HOY) + :HV-DIAS-PRESTAMO DAYS,
                    :HV-ESTADO-PRESTAMO, :HV-MULTA,
                    :HV-OBSERVACIONES)
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               PERFORM OBTENER-FECHA-LIMITE
           ELSE
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL INSERTAR PRESTAMO' TO MSGO
           END-IF.

       OBTENER-FECHA-LIMITE.
           EXEC SQL
               SELECT CHAR(FECHA_LIMITE, ISO)
                 INTO :HV-FECHA-LIMITE
                 FROM KC03B1D.PRESTAMOS
                WHERE NUM_PRESTAMO = :HV-NUM-PRESTAMO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL OBTENER FECHA LIMITE' TO MSGO
           END-IF.

       DESCONTAR-STOCK.
           EXEC SQL
               UPDATE KC03B1D.LIBROS
                  SET STOCK_DISPONIBLE = STOCK_DISPONIBLE - 1
                WHERE COD_LIBRO = :HV-COD-LIBRO
                  AND ESTADO = 'A'
                  AND STOCK_DISPONIBLE > 0
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               IF SQLERRD(3) = ZERO
                   MOVE 'N' TO WS-DB2-RESULTADO
                   MOVE 'NO SE PUDO DESCONTAR STOCK' TO MSGO
               END-IF
           ELSE
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL DESCONTAR STOCK' TO MSGO
           END-IF.

       OBTENER-PRESTAMO-PENDIENTE.
           EXEC SQL
               SELECT NUM_PRESTAMO, CHAR(FECHA_LIMITE, ISO)
                 INTO :HV-NUM-PRESTAMO, :HV-FECHA-LIMITE
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_LIBRO = :HV-COD-LIBRO
                  AND COD_USUARIO = :HV-COD-USUARIO
                  AND ESTADO = 'P'
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                    CONTINUE
               WHEN SQL-NOT-FOUND
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'NO HAY PRESTAMO PENDIENTE' TO MSGO
               WHEN OTHER
                    MOVE 'N' TO WS-DB2-RESULTADO
                    MOVE 'ERROR DB2 AL BUSCAR PRESTAMO' TO MSGO
           END-EVALUATE.

       ACTUALIZAR-DEVOLUCION.
           MOVE 'D' TO HV-ESTADO-PRESTAMO
           EXEC SQL
               UPDATE KC03B1D.PRESTAMOS
                  SET FECHA_DEVOL = DATE(:HV-FECHA-HOY),
                      ESTADO = :HV-ESTADO-PRESTAMO,
                      MULTA =
                        CASE
                          WHEN DATE(:HV-FECHA-HOY) > FECHA_LIMITE
                          THEN DECIMAL(
                            (DAYS(DATE(:HV-FECHA-HOY))
                             - DAYS(FECHA_LIMITE))
                            * :HV-MULTA-DIA, 7, 2)
                          ELSE 0.00
                        END
                WHERE NUM_PRESTAMO = :HV-NUM-PRESTAMO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               IF SQLERRD(3) = ZERO
                   MOVE 'N' TO WS-DB2-RESULTADO
                   MOVE 'NO SE ACTUALIZO DEVOLUCION' TO MSGO
               END-IF
           ELSE
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL DEVOLVER' TO MSGO
           END-IF.

       OBTENER-MULTA-ACTUALIZADA.
           EXEC SQL
               SELECT MULTA
                 INTO :HV-MULTA
                 FROM KC03B1D.PRESTAMOS
                WHERE NUM_PRESTAMO = :HV-NUM-PRESTAMO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL OBTENER MULTA' TO MSGO
           END-IF.

       SUMAR-STOCK.
           EXEC SQL
               UPDATE KC03B1D.LIBROS
                  SET STOCK_DISPONIBLE = STOCK_DISPONIBLE + 1
                WHERE COD_LIBRO = :HV-COD-LIBRO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF SQL-OK
               IF SQLERRD(3) = ZERO
                   MOVE 'N' TO WS-DB2-RESULTADO
                   MOVE 'NO SE PUDO SUMAR STOCK' TO MSGO
               END-IF
           ELSE
               MOVE 'N' TO WS-DB2-RESULTADO
               MOVE 'ERROR DB2 AL SUMAR STOCK' TO MSGO
           END-IF.

      *--------------------------------------------------------------
      *   MOVER DATOS A PANTALLA
      *--------------------------------------------------------------
       MOVER-DATOS-SALIDA.
           MOVE WS-ACCION TO TRATIPOO
           MOVE HV-COD-USUARIO TO USUCODO
           MOVE HV-COD-LIBRO TO LIBCODO
           STRING HV-USU-NOMBRE DELIMITED BY SIZE
                  ' ' DELIMITED BY SIZE
                  HV-USU-APELLIDO DELIMITED BY SIZE
                  INTO USUNOMO
           END-STRING
           MOVE HV-USU-TIPO TO TIPUSUO
           MOVE HV-LIB-TITULO TO LIBTITO
           MOVE HV-LIB-STOCK-DISP TO STOCKO
           MOVE HV-NUM-PRESTAMO TO NUMPREO
           MOVE HV-FECHA-HOY TO FECPREO
           MOVE HV-FECHA-LIMITE TO FECLIMO
           MOVE HV-MULTA TO MULTAO.

      *--------------------------------------------------------------
      *   ENVIOS Y NAVEGACION
      *--------------------------------------------------------------
       ENVIAR-PANTALLA.
           EXEC CICS SEND MAP('PRES')
                MAPSET('BIBPRES')
                FROM(PRESO)
                ERASE
                CURSOR
                RESP(WS-RESP)
           END-EXEC.

       RETORNAR-PRES.
           EXEC CICS RETURN
                TRANSID('PRES')
                COMMAREA(WS-COMMAREA)
                LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC.

       VOLVER-AL-MENU.
           EXEC CICS XCTL
                PROGRAM('BIBMENU')
                COMMAREA(WS-COMMAREA)
                LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC.

       SALIR-SISTEMA.
           EXEC CICS SEND TEXT
                FROM(WS-MSG-SALIDA)
                LENGTH(60)
                ERASE
                FREEKB
                RESP(WS-RESP)
           END-EXEC

           EXEC CICS RETURN
           END-EXEC.
