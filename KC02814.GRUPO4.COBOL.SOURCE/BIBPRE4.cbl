       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIBPRE4.
       AUTHOR. GRUPO 4.
      *****************************************************************
      * PROGRAMA: BIBPRE4 - PRESTAMOS Y DEVOLUCIONES (CICS + DB2)     *
      *   MISMA LOGICA DE NEGOCIO QUE EL BATCH PRESTAM:               *
      *   P: VALIDA USUARIO ACTIVO, LIBRO ACTIVO CON STOCK, MAXIMO    *
      *      DE PRESTAMOS POR TIPO Y SIN VENCIDOS -> INSERT + STOCK-1 *
      *   D: BUSCA PRESTAMO PENDIENTE -> UPDATE (FECHA DEVOL, MULTA   *
      *      SI SE PASO DE LA FECHA LIMITE) + STOCK+1                 *
      *   TRANSID PRE4 / MAPSET PREMAP4 / MAPA PRES                   *
      *   TABLAS: KC03B1D.USUARIOS / LIBROS / PRESTAMOS (VER RUNSQL)  *
      *****************************************************************

       DATA DIVISION.

       WORKING-STORAGE SECTION.
       COPY DFHAID.
       COPY PREMAP4.

           EXEC SQL INCLUDE SQLCA END-EXEC.

       01  WS-VARIABLES.
           05 WS-RESP                PIC S9(8) COMP VALUE 0.
           05 WS-FLAG-OK             PIC X VALUE 'S'.
              88 PROCESO-OK          VALUE 'S'.

      *
      * CONSTANTES DE NEGOCIO (MISMOS VALORES QUE COPYLIB CONSTANT)
      *
       01  WS-CONSTANTES-NEGOCIO.
           05 CONST-DIAS-EST         PIC 9(2) VALUE 15.
           05 CONST-DIAS-DOC         PIC 9(2) VALUE 30.
           05 CONST-DIAS-ADM         PIC 9(2) VALUE 20.
           05 CONST-MAX-EST          PIC 9(2) VALUE 03.
           05 CONST-MAX-DOC          PIC 9(2) VALUE 10.
           05 CONST-MAX-ADM          PIC 9(2) VALUE 05.

       01  WS-MENSAJE                PIC X(79) VALUE SPACES.

       01  WS-MSG-ERROR.
           05 WS-MERR-TEXTO          PIC X(30) VALUE SPACES.
           05 FILLER                 PIC X(09) VALUE ' SQLCODE='.
           05 WS-MERR-SQLCODE        PIC -(8)9.

       01  WS-NOMBRE-COMPLETO        PIC X(40) VALUE SPACES.

       01  WS-EDITADOS.
           05 WS-STOCK-ED            PIC 999.
           05 WS-NUM-ED              PIC 9(9).
           05 WS-MULTA-ED            PIC 99999.99.

      *
      * COMMAREA PROPIA (DISTINTA DE LOS 80 BYTES DEL MENU)
      *
       01  WS-COMMAREA.
           05 CA-ULTIMA-OP           PIC X VALUE ' '.

      *
      * VARIABLES HOST DB2
      *
       01  HV-ENTRADA.
           05 HV-TIPO                PIC X(1).
           05 HV-COD-USUARIO         PIC X(10).
           05 HV-COD-LIBRO           PIC X(10).

       01  HV-USUARIO.
           05 HV-USU-NOMBRE          PIC X(30).
           05 HV-USU-APELLIDO        PIC X(30).
           05 HV-USU-TIPO            PIC X(1).
           05 HV-USU-ESTADO          PIC X(1).

       01  HV-LIBRO.
           05 HV-LIB-TITULO          PIC X(60).
           05 HV-LIB-ESTADO          PIC X(1).
           05 HV-LIB-STOCK           PIC S9(9) COMP.

       01  HV-PRESTAMO.
           05 HV-NUM-PRESTAMO        PIC S9(9) COMP.
           05 HV-FECHA-PRESTAMO      PIC X(10).
           05 HV-FECHA-LIMITE        PIC X(10).
           05 HV-MULTA               PIC S9(5)V99 COMP-3.

       01  HV-CONTROL.
           05 HV-DIAS-PRESTAMO       PIC S9(9) COMP.
           05 HV-MAX-PRESTAMOS       PIC S9(9) COMP.
           05 HV-CANT-PRESTAMOS      PIC S9(9) COMP.
           05 HV-CANT-VENCIDOS       PIC S9(9) COMP.

      *
      * LITERALES COMO HOST VARIABLES (EL DELIMITADOR SQL DE ESTA
      * INSTALACION NO ACEPTA COMILLAS SIMPLES EN LOS LITERALES:
      * EL BIND DABA SQLCODE -206 TRATANDO 'I'/'P' COMO COLUMNAS)
      *
       01  HV-LITERALES.
           05 HV-EST-ACTIVO          PIC X(1) VALUE 'A'.
           05 HV-EST-INACTIVO        PIC X(1) VALUE 'I'.
           05 HV-EST-PRESTADO        PIC X(1) VALUE 'P'.
           05 HV-EST-DEVUELTO        PIC X(1) VALUE 'D'.
           05 HV-MULTA-DIA           PIC S9(3)V99 COMP-3 VALUE 50.00.
           05 HV-OBS-VACIA           PIC X(100) VALUE SPACES.

       LINKAGE SECTION.
       01  DFHCOMMAREA               PIC X(1).

       PROCEDURE DIVISION.

       MAIN-LOGIC.
           EVALUATE TRUE
               WHEN EIBCALEN NOT = LENGTH OF WS-COMMAREA
                    PERFORM PRIMERA-VEZ
               WHEN EIBAID = DFHCLEAR
                    PERFORM PRIMERA-VEZ
               WHEN EIBAID = DFHPF3
                    PERFORM VOLVER-AL-MENU
               WHEN EIBAID = DFHPF12
                    PERFORM SALIR
               WHEN EIBAID = DFHENTER
                    PERFORM PROCESAR-OPERACION
               WHEN OTHER
                    MOVE LOW-VALUES TO PRESO
                    MOVE 'TECLA NO VALIDA' TO WS-MENSAJE
                    PERFORM ENVIAR-Y-RETORNAR
           END-EVALUATE.

      *--------------------------------------------------------------
      *   PRIMERA ENTRADA / CLEAR: FORMULARIO VACIO
      *--------------------------------------------------------------
       PRIMERA-VEZ.
           MOVE LOW-VALUES TO PRESO
           MOVE 'INGRESE OPERACION (P/D), USUARIO Y LIBRO. ENTER.'
             TO WS-MENSAJE
           MOVE WS-MENSAJE TO MSGO
           MOVE -1 TO TRATIPOL
           EXEC CICS SEND MAP('PRES')
                MAPSET('PREMAP4')
                FROM(PRESO)
                ERASE
                CURSOR
           END-EXEC
           PERFORM RETORNAR.

      *--------------------------------------------------------------
      *   ENTER: LEER MAPA, VALIDAR Y EJECUTAR LA OPERACION
      *--------------------------------------------------------------
       PROCESAR-OPERACION.
           MOVE 'S' TO WS-FLAG-OK
           MOVE SPACES TO WS-MENSAJE

           EXEC CICS RECEIVE MAP('PRES')
                MAPSET('PREMAP4')
                INTO(PRESI)
                RESP(WS-RESP)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE LOW-VALUES TO PRESO
               MOVE 'INGRESE LOS DATOS Y PRESIONE ENTER'
                 TO WS-MENSAJE
               PERFORM ENVIAR-Y-RETORNAR
           END-IF

      *    OJO: LEER LA ENTRADA *ANTES* DE LIMPIAR PRESO (PRESI Y
      *    PRESO COMPARTEN LA MISMA MEMORIA EN EL MAPA SIMBOLICO)
           MOVE FUNCTION UPPER-CASE(TRATIPOI) TO HV-TIPO
           MOVE USUCODI  TO HV-COD-USUARIO
           MOVE LIBCODI  TO HV-COD-LIBRO
           MOVE LOW-VALUES TO PRESO

      *    CAMPOS SIN TOCAR LLEGAN COMO LOW-VALUES: NORMALIZAR
           IF HV-TIPO = LOW-VALUE
               MOVE SPACE TO HV-TIPO
           END-IF
           IF HV-COD-USUARIO = LOW-VALUES
               MOVE SPACES TO HV-COD-USUARIO
           END-IF
           IF HV-COD-LIBRO = LOW-VALUES
               MOVE SPACES TO HV-COD-LIBRO
           END-IF

           EVALUATE TRUE
               WHEN HV-TIPO = 'P' OR HV-TIPO = 'D'
                   PERFORM OPERACION-COMPLETA
               WHEN HV-TIPO = SPACE
      *            SIN OPERACION: MODO CONSULTA PREVIA
                   PERFORM CONSULTAR-DATOS
               WHEN OTHER
                   MOVE 'OPERACION INVALIDA: INGRESE P O D'
                     TO WS-MENSAJE
           END-EVALUATE

           PERFORM ENVIAR-Y-RETORNAR.

      *--------------------------------------------------------------
      *   OPERACION P/D COMPLETA: VALIDA TODO Y EJECUTA
      *--------------------------------------------------------------
       OPERACION-COMPLETA.
           IF HV-COD-USUARIO = SPACES
               MOVE 'INGRESE EL CODIGO DE USUARIO' TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
           END-IF
           IF PROCESO-OK AND HV-COD-LIBRO = SPACES
               MOVE 'INGRESE EL CODIGO DE LIBRO' TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
           END-IF

           IF PROCESO-OK
               PERFORM BUSCAR-USUARIO
           END-IF
           IF PROCESO-OK
               PERFORM BUSCAR-LIBRO
           END-IF

           IF PROCESO-OK
               EVALUATE HV-TIPO
                   WHEN 'P'
                       PERFORM ALTA-PRESTAMO
                   WHEN 'D'
                       PERFORM REGISTRAR-DEVOLUCION
               END-EVALUATE
           END-IF.

      *--------------------------------------------------------------
      *   MODO CONSULTA: MUESTRA USUARIO Y/O LIBRO SIN OPERAR
      *--------------------------------------------------------------
       CONSULTAR-DATOS.
           IF HV-COD-USUARIO = SPACES AND HV-COD-LIBRO = SPACES
               MOVE 'INGRESE OPERACION (P/D), USUARIO Y LIBRO'
                 TO WS-MENSAJE
           ELSE
               IF HV-COD-USUARIO NOT = SPACES
                   PERFORM BUSCAR-USUARIO
               END-IF
               IF HV-COD-LIBRO NOT = SPACES
                   PERFORM BUSCAR-LIBRO
               END-IF
               IF WS-MENSAJE = SPACES
                   MOVE 'DATOS OK - INGRESE P O D PARA CONFIRMAR'
                     TO WS-MENSAJE
               END-IF
           END-IF.

      *--------------------------------------------------------------
      *   BUSCAR USUARIO Y MOSTRAR NOMBRE / TIPO
      *--------------------------------------------------------------
       BUSCAR-USUARIO.
           EXEC SQL
               SELECT NOMBRE, APELLIDO, TIPO_USUARIO,
                      COALESCE(ESTADO, :HV-EST-INACTIVO)
                 INTO :HV-USU-NOMBRE, :HV-USU-APELLIDO,
                      :HV-USU-TIPO, :HV-USU-ESTADO
                 FROM KC03B1D.USUARIOS
                WHERE COD_USUARIO = :HV-COD-USUARIO
           END-EXEC

           EVALUATE TRUE
               WHEN SQLCODE = 0
                   MOVE SPACES TO WS-NOMBRE-COMPLETO
                   STRING HV-USU-NOMBRE DELIMITED BY '  '
                          ' ' DELIMITED BY SIZE
                          HV-USU-APELLIDO DELIMITED BY '  '
                     INTO WS-NOMBRE-COMPLETO
                   END-STRING
                   MOVE WS-NOMBRE-COMPLETO TO USUNOMO
                   MOVE HV-USU-TIPO TO TIPUSUO
                   IF HV-USU-ESTADO NOT = 'A'
                       MOVE 'USUARIO INACTIVO' TO WS-MENSAJE
                       MOVE 'N' TO WS-FLAG-OK
                   END-IF
               WHEN SQLCODE = 100
                   MOVE 'USUARIO NO EXISTE' TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
               WHEN OTHER
                   MOVE 'ERROR DB2 LEYENDO USUARIO' TO WS-MERR-TEXTO
                   MOVE SQLCODE TO WS-MERR-SQLCODE
                   MOVE WS-MSG-ERROR TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
                   EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-EVALUATE.

      *--------------------------------------------------------------
      *   BUSCAR LIBRO Y MOSTRAR TITULO / STOCK
      *--------------------------------------------------------------
       BUSCAR-LIBRO.
           EXEC SQL
               SELECT TITULO, COALESCE(ESTADO, :HV-EST-INACTIVO),
                      COALESCE(STOCK_DISPONIBLE, 0)
                 INTO :HV-LIB-TITULO, :HV-LIB-ESTADO,
                      :HV-LIB-STOCK
                 FROM KC03B1D.LIBROS
                WHERE COD_LIBRO = :HV-COD-LIBRO
           END-EXEC

           EVALUATE TRUE
               WHEN SQLCODE = 0
                   MOVE HV-LIB-TITULO TO LIBTITO
                   MOVE HV-LIB-STOCK TO WS-STOCK-ED
                   MOVE WS-STOCK-ED TO STOCKO
                   IF HV-LIB-ESTADO NOT = 'A'
                       MOVE 'LIBRO INACTIVO' TO WS-MENSAJE
                       MOVE 'N' TO WS-FLAG-OK
                   END-IF
               WHEN SQLCODE = 100
                   MOVE 'LIBRO NO EXISTE' TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
               WHEN OTHER
                   MOVE 'ERROR DB2 LEYENDO LIBRO' TO WS-MERR-TEXTO
                   MOVE SQLCODE TO WS-MERR-SQLCODE
                   MOVE WS-MSG-ERROR TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
                   EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-EVALUATE.

      *--------------------------------------------------------------
      *   ALTA DE PRESTAMO (OPERACION P)
      *--------------------------------------------------------------
       ALTA-PRESTAMO.
           PERFORM OBTENER-PARAMETROS-USUARIO
           IF PROCESO-OK
               PERFORM VALIDAR-LIMITES-USUARIO
           END-IF
           IF PROCESO-OK AND HV-LIB-STOCK <= 0
               MOVE 'LIBRO SIN STOCK DISPONIBLE' TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
           END-IF
           IF PROCESO-OK
               PERFORM OBTENER-NUMERO-Y-FECHAS
           END-IF
           IF PROCESO-OK
               PERFORM INSERTAR-PRESTAMO
           END-IF
           IF PROCESO-OK
               PERFORM DESCONTAR-STOCK
           END-IF
           IF PROCESO-OK
               MOVE HV-NUM-PRESTAMO TO WS-NUM-ED
               MOVE WS-NUM-ED TO NUMPREO
               MOVE HV-FECHA-PRESTAMO TO FECPREO
               MOVE HV-FECHA-LIMITE TO FECLIMO
               MOVE 0 TO WS-MULTA-ED
               MOVE WS-MULTA-ED TO MULTAO
               COMPUTE WS-STOCK-ED = HV-LIB-STOCK - 1
               MOVE WS-STOCK-ED TO STOCKO
               MOVE 'PRESTAMO REGISTRADO CORRECTAMENTE' TO WS-MENSAJE
           END-IF.

      *--------------------------------------------------------------
      *   PARAMETROS SEGUN TIPO DE USUARIO (E/D/A)
      *--------------------------------------------------------------
       OBTENER-PARAMETROS-USUARIO.
           EVALUATE HV-USU-TIPO
               WHEN 'E'
                   MOVE CONST-DIAS-EST TO HV-DIAS-PRESTAMO
                   MOVE CONST-MAX-EST  TO HV-MAX-PRESTAMOS
               WHEN 'D'
                   MOVE CONST-DIAS-DOC TO HV-DIAS-PRESTAMO
                   MOVE CONST-MAX-DOC  TO HV-MAX-PRESTAMOS
               WHEN 'A'
                   MOVE CONST-DIAS-ADM TO HV-DIAS-PRESTAMO
                   MOVE CONST-MAX-ADM  TO HV-MAX-PRESTAMOS
               WHEN OTHER
                   MOVE 'TIPO DE USUARIO INVALIDO' TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
           END-EVALUATE.

      *--------------------------------------------------------------
      *   MAXIMO DE PRESTAMOS ACTIVOS Y SIN VENCIDOS
      *--------------------------------------------------------------
       VALIDAR-LIMITES-USUARIO.
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-CANT-PRESTAMOS
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_USUARIO = :HV-COD-USUARIO
                  AND ESTADO = :HV-EST-PRESTADO
           END-EXEC
           IF SQLCODE NOT = 0
               MOVE 'ERROR DB2 CONTANDO PRESTAMOS' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF

           IF PROCESO-OK
              AND HV-CANT-PRESTAMOS >= HV-MAX-PRESTAMOS
               MOVE 'EL USUARIO SUPERA EL MAXIMO DE PRESTAMOS'
                 TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
           END-IF

           IF PROCESO-OK
               EXEC SQL
                   SELECT COUNT(*)
                     INTO :HV-CANT-VENCIDOS
                     FROM KC03B1D.PRESTAMOS
                    WHERE COD_USUARIO = :HV-COD-USUARIO
                      AND ESTADO = :HV-EST-PRESTADO
                      AND FECHA_LIMITE < CURRENT DATE
               END-EXEC
               IF SQLCODE NOT = 0
                   MOVE 'ERROR DB2 CONTANDO VENCIDOS' TO WS-MERR-TEXTO
                   MOVE SQLCODE TO WS-MERR-SQLCODE
                   MOVE WS-MSG-ERROR TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
                   EXEC CICS SYNCPOINT ROLLBACK END-EXEC
               END-IF
               IF PROCESO-OK AND HV-CANT-VENCIDOS > 0
                   MOVE 'EL USUARIO TIENE PRESTAMOS VENCIDOS'
                     TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
               END-IF
           END-IF.

      *--------------------------------------------------------------
      *   NUMERO DE SECUENCIA Y FECHAS (PRESTAMO Y LIMITE)
      *--------------------------------------------------------------
       OBTENER-NUMERO-Y-FECHAS.
           EXEC SQL
               SELECT NEXT VALUE FOR KC03B1D.SEQ_PRESTAMOS,
                      CHAR(CURRENT DATE, ISO),
                      CHAR(CURRENT DATE + :HV-DIAS-PRESTAMO DAYS,
                           ISO)
                 INTO :HV-NUM-PRESTAMO,
                      :HV-FECHA-PRESTAMO,
                      :HV-FECHA-LIMITE
                 FROM SYSIBM.SYSDUMMY1
           END-EXEC
           IF SQLCODE NOT = 0
               MOVE 'ERROR DB2 EN SECUENCIA' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF.

      *--------------------------------------------------------------
      *   INSERT DEL PRESTAMO
      *--------------------------------------------------------------
       INSERTAR-PRESTAMO.
           EXEC SQL
               INSERT INTO KC03B1D.PRESTAMOS
                   (NUM_PRESTAMO, COD_LIBRO, COD_USUARIO,
                    FECHA_PRESTAMO, FECHA_LIMITE, ESTADO,
                    MULTA, OBSERVACIONES)
               VALUES
                   (:HV-NUM-PRESTAMO,
                    :HV-COD-LIBRO,
                    :HV-COD-USUARIO,
                    DATE(:HV-FECHA-PRESTAMO),
                    DATE(:HV-FECHA-LIMITE),
                    :HV-EST-PRESTADO, 0, :HV-OBS-VACIA)
           END-EXEC
           IF SQLCODE NOT = 0
               MOVE 'ERROR DB2 EN INSERT PRESTAMO' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF.

      *--------------------------------------------------------------
      *   STOCK - 1 (SOLO SI SIGUE HABIENDO STOCK)
      *--------------------------------------------------------------
       DESCONTAR-STOCK.
           EXEC SQL
               UPDATE KC03B1D.LIBROS
                  SET STOCK_DISPONIBLE = STOCK_DISPONIBLE - 1
                WHERE COD_LIBRO = :HV-COD-LIBRO
                  AND ESTADO = :HV-EST-ACTIVO
                  AND STOCK_DISPONIBLE > 0
           END-EXEC
           IF SQLCODE NOT = 0 OR SQLERRD(3) = 0
               MOVE 'NO SE PUDO DESCONTAR STOCK' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF.

      *--------------------------------------------------------------
      *   DEVOLUCION (OPERACION D)
      *--------------------------------------------------------------
       REGISTRAR-DEVOLUCION.
           PERFORM BUSCAR-PRESTAMO-PENDIENTE
           IF PROCESO-OK
               PERFORM ACTUALIZAR-DEVOLUCION
           END-IF
           IF PROCESO-OK
               PERFORM SUMAR-STOCK
           END-IF
           IF PROCESO-OK
               MOVE HV-NUM-PRESTAMO TO WS-NUM-ED
               MOVE WS-NUM-ED TO NUMPREO
               MOVE HV-FECHA-PRESTAMO TO FECPREO
               MOVE HV-FECHA-LIMITE TO FECLIMO
               MOVE HV-MULTA TO WS-MULTA-ED
               MOVE WS-MULTA-ED TO MULTAO
               COMPUTE WS-STOCK-ED = HV-LIB-STOCK + 1
               MOVE WS-STOCK-ED TO STOCKO
               IF HV-MULTA > 0
                   MOVE 'DEVOLUCION REGISTRADA - CON MULTA'
                     TO WS-MENSAJE
               ELSE
                   MOVE 'DEVOLUCION REGISTRADA CORRECTAMENTE'
                     TO WS-MENSAJE
               END-IF
           END-IF.

      *--------------------------------------------------------------
      *   BUSCAR EL PRESTAMO PENDIENTE DE ESE USUARIO Y LIBRO
      *--------------------------------------------------------------
       BUSCAR-PRESTAMO-PENDIENTE.
           EXEC SQL
               SELECT NUM_PRESTAMO,
                      CHAR(FECHA_PRESTAMO, ISO),
                      CHAR(FECHA_LIMITE, ISO)
                 INTO :HV-NUM-PRESTAMO,
                      :HV-FECHA-PRESTAMO,
                      :HV-FECHA-LIMITE
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_LIBRO = :HV-COD-LIBRO
                  AND COD_USUARIO = :HV-COD-USUARIO
                  AND ESTADO = :HV-EST-PRESTADO
                ORDER BY NUM_PRESTAMO
                FETCH FIRST 1 ROW ONLY
           END-EXEC

           EVALUATE TRUE
               WHEN SQLCODE = 0
                   CONTINUE
               WHEN SQLCODE = 100
                   MOVE 'NO HAY PRESTAMO PENDIENTE PARA ESE USUARIO'
                     TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
               WHEN OTHER
                   MOVE 'ERROR DB2 BUSCANDO PRESTAMO' TO WS-MERR-TEXTO
                   MOVE SQLCODE TO WS-MERR-SQLCODE
                   MOVE WS-MSG-ERROR TO WS-MENSAJE
                   MOVE 'N' TO WS-FLAG-OK
                   EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-EVALUATE.

      *--------------------------------------------------------------
      *   UPDATE DEL PRESTAMO: FECHA DEVOL, ESTADO D Y MULTA
      *--------------------------------------------------------------
       ACTUALIZAR-DEVOLUCION.
           EXEC SQL
               UPDATE KC03B1D.PRESTAMOS
                  SET FECHA_DEVOL = CURRENT DATE,
                      ESTADO = :HV-EST-DEVUELTO,
                      MULTA =
                        CASE
                          WHEN CURRENT DATE > FECHA_LIMITE
                          THEN DECIMAL(
                            (DAYS(CURRENT DATE)
                             - DAYS(FECHA_LIMITE))
                            * :HV-MULTA-DIA, 7, 2)
                          ELSE 0
                        END
                WHERE NUM_PRESTAMO = :HV-NUM-PRESTAMO
           END-EXEC
           IF SQLCODE NOT = 0 OR SQLERRD(3) = 0
               MOVE 'ERROR DB2 EN DEVOLUCION' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF

           IF PROCESO-OK
               EXEC SQL
                   SELECT MULTA
                     INTO :HV-MULTA
                     FROM KC03B1D.PRESTAMOS
                    WHERE NUM_PRESTAMO = :HV-NUM-PRESTAMO
               END-EXEC
               IF SQLCODE NOT = 0
                   MOVE 0 TO HV-MULTA
               END-IF
           END-IF.

      *--------------------------------------------------------------
      *   STOCK + 1
      *--------------------------------------------------------------
       SUMAR-STOCK.
           EXEC SQL
               UPDATE KC03B1D.LIBROS
                  SET STOCK_DISPONIBLE =
                      COALESCE(STOCK_DISPONIBLE, 0) + 1
                WHERE COD_LIBRO = :HV-COD-LIBRO
           END-EXEC
           IF SQLCODE NOT = 0 OR SQLERRD(3) = 0
               MOVE 'NO SE PUDO SUMAR STOCK' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO WS-MENSAJE
               MOVE 'N' TO WS-FLAG-OK
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF.

      *--------------------------------------------------------------
      *   ENVIAR EL MAPA CON EL RESULTADO Y RETORNAR
      *--------------------------------------------------------------
       ENVIAR-Y-RETORNAR.
           MOVE WS-MENSAJE TO MSGO
           MOVE -1 TO TRATIPOL
           EXEC CICS SEND MAP('PRES')
                MAPSET('PREMAP4')
                FROM(PRESO)
                CURSOR
           END-EXEC
           PERFORM RETORNAR.

       RETORNAR.
           MOVE HV-TIPO TO CA-ULTIMA-OP
           EXEC CICS RETURN
                TRANSID('PRE4')
                COMMAREA(WS-COMMAREA)
                LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC.

      *--------------------------------------------------------------
      *   VOLVER AL MENU / SALIR
      *--------------------------------------------------------------
       VOLVER-AL-MENU.
           EXEC CICS XCTL
                PROGRAM('BIBMEN4')
           END-EXEC.

       SALIR.
           MOVE 'SESION FINALIZADA - GRUPO 4 - UNLAM' TO WS-MENSAJE
           EXEC CICS SEND TEXT
                FROM(WS-MENSAJE)
                ERASE
                FREEKB
           END-EXEC
           EXEC CICS RETURN
           END-EXEC.
