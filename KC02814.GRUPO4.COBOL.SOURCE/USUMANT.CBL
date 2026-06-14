      ***************************************************************
      * PROGRAMA: USUMANT - MANTENIMIENTO DE USUARIOS EN DB2      *
      *                                                            *
      * CONSIDERACIONES PARA ADAPTAR A OTROS PROGRAMAS:            *
      * I)   REEMPLAZAR KC03XXX EN EL INSERT POR EL USUARIO OWNER  *
      *      DEL GRUPO (EL MISMO QUE CREO LAS TABLAS)              *
      * II)  EL ARCHIVO DE ENTRADA DEBE TENER LRECL=200 Y LOS      *
      *      CAMPOS SEPARADOS POR UN ESPACIO ENTRE CADA UNO        *
      * III) PARA CARGAR USUARIOS O PRESTAMOS CAMBIAR:             *
      *      - LAS HOST VARIABLES HV- POR LAS DE LA TABLA          *
      *      - EL WS-REGISTRO-ENTRADA POR LOS CAMPOS DE ESA TABLA  *
      *      - EL INSERT EN INSERTAR-EN-DB2                        *
      *      - EL MOVER-DATOS-HOST-VARIABLES                       *
      *      - LAS VALIDACIONES EN VALIDAR-REGISTRO                *
      * IV)  NO MODIFICAR LA ESTRUCTURA DE ARCHIVOS NI EL SQLCA    *
      * V)   EL COMMIT SE HACE REGISTRO POR REGISTRO               *
      ***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USUMANT.
       AUTHOR. ESTUDIANTE KC03B1D.
       DATE-WRITTEN. 13/06/2026.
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
           RECORD CONTAINS 210 CHARACTERS
           BLOCK CONTAINS 0 RECORDS
           DATA RECORD IS REG-ENTRADA.
       01 REG-ENTRADA                 PIC X(210).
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

       01 HV-USUARIO.
           05 HV-USU-CODIGO           PIC X(10).
           05 HV-USU-NOMBRE           PIC X(30).
           05 HV-USU-APELLIDO         PIC X(30).
           05 HV-USU-TIPO-USUARIO     PIC X(1).
           05 HV-USU-EMAIL            PIC X(50).
           05 HV-USU-TELEFONO         PIC X(20).
           05 HV-USU-DIRECCION        PIC X(60).
           05 HV-USU-FECHA-ALTA       PIC X(10).
           05 HV-USU-FECHA-BAJA       PIC X(10).
           05 HV-USU-ESTADO           PIC X(1).
       01 HV-CONT-EMAIL               PIC S9(4) COMP.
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
      *
      * VARIABLES DE CONTROL
      *
       01 WS-CONTROL.
           05 WS-FIN-ARCHIVO          PIC X(1) VALUE 'N'.
               88 WS-FIN-ARCHIVO-SI   VALUE 'S'.
           05 WS-RESULTADO            PIC X(1) VALUE 'N'.
               88 WS-RESULTADO-OK     VALUE 'S'.
           05 WS-DB2-RESULTADO        PIC X(1) VALUE 'N'.
               88 WS-DB2-OK           VALUE 'S'.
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
               88 SQL-DUPLICATE       VALUE -803.
      *
      * REGISTRO DE ENTRADA
      *
       01 WS-REGISTRO-ENTRADA.
           05 WS-ENT-TIPO-TRANS       PIC X(1).
           05 FILLER                  PIC X(1).
           05 WS-ENT-CODIGO           PIC X(10).
           05 FILLER                  PIC X(1).
           05 WS-ENT-NOMBRE           PIC X(30).
           05 FILLER                  PIC X(1).
           05 WS-ENT-APELLIDO         PIC X(30).
           05 FILLER                  PIC X(1).
           05 WS-ENT-TIPO-USUARIO     PIC X(1).
           05 FILLER                  PIC X(1).
           05 WS-ENT-EMAIL            PIC X(50).
           05 FILLER                  PIC X(1).
           05 WS-ENT-TELEFONO         PIC X(20).
           05 FILLER                  PIC X(1).
           05 WS-ENT-DIRECCION        PIC X(60).
           05 FILLER                  PIC X(1).
      *
      * LINEAS DE REPORTE
      *
           COPY LINREP.
      *
       01 WS-FECHA-PROCESO            PIC X(10).
       01 WS-NUMERO-PAGINA            PIC 9(3) VALUE 1.
       01 WS-CONTADOR-LINEAS          PIC 9(2) VALUE 99.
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
           DISPLAY 'INICIANDO PROGRAMA USUMANT'
           PERFORM OBTENER-FECHA-PROCESO
           PERFORM ABRIR-ARCHIVOS
           PERFORM ESCRIBIR-CABECERA-REPORTE.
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
           IF NOT ( WS-ENT-TIPO-TRANS = 'A'
                    OR WS-ENT-TIPO-TRANS = 'M'
                    OR WS-ENT-TIPO-TRANS = 'B')
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-CODIGO = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-NOMBRE = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-APELLIDO = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-TIPO-USUARIO = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF NOT ( WS-ENT-TIPO-USUARIO = 'A'
                    OR WS-ENT-TIPO-USUARIO = 'E'
                    OR WS-ENT-TIPO-USUARIO = 'D')
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-EMAIL = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-TELEFONO = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-DIRECCION = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF.
      *
       VALIDAR-EMAIL-UNICO.
           EXEC SQL
               SELECT COUNT(*)
               INTO :HV-CONT-EMAIL
               FROM KC03B1D.USUARIOS
               WHERE EMAIL = :HV-USU-EMAIL
           END-EXEC.
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               DISPLAY 'ERROR SQL VALIDANDO EMAIL: ' SQLCODE
               DISPLAY 'ESTADO ERROR SQL: ' SQLSTATE
               MOVE 'N' TO WS-RESULTADO
           ELSE
               IF HV-CONT-EMAIL > ZERO
                   DISPLAY 'EMAIL YA EXISTE: ' WS-ENT-EMAIL
                   MOVE 'N' TO WS-RESULTADO
               END-IF
           END-IF.

       VALIDAR-EMAIL-MODIFICACION.
           EXEC SQL
               SELECT COUNT(*)
               INTO :HV-CONT-EMAIL
               FROM KC03B1D.USUARIOS
               WHERE EMAIL = :HV-USU-EMAIL
                 AND COD_USUARIO <> :HV-USU-CODIGO
           END-EXEC.
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               DISPLAY 'ERROR SQL VALIDANDO EMAIL: ' SQLCODE
               DISPLAY 'ESTADO ERROR SQL: ' SQLSTATE
               MOVE 'N' TO WS-RESULTADO
           ELSE
               IF HV-CONT-EMAIL > ZERO
                   DISPLAY 'EMAIL PERTENECE A OTRO USUARIO: '
                           WS-ENT-EMAIL
                   MOVE 'N' TO WS-RESULTADO
               END-IF
           END-IF.

       PROCESAR-REGISTRO.
           PERFORM MOVER-DATOS-HOST-VARIABLES
           MOVE 'N' TO WS-DB2-RESULTADO
           EVALUATE WS-ENT-TIPO-TRANS
               WHEN 'A'
                   PERFORM VALIDAR-EMAIL-UNICO
                   IF WS-RESULTADO-OK
                       PERFORM INSERTAR-EN-DB2
                   END-IF
               WHEN 'M'
                   PERFORM VALIDAR-EMAIL-MODIFICACION
                   IF WS-RESULTADO-OK
                       PERFORM MODIFICAR-EN-DB2
                   END-IF
               WHEN 'B'
                   PERFORM BAJAR-EN-DB2
           END-EVALUATE
           IF WS-DB2-OK
               PERFORM ESCRIBIR-DETALLE-REPORTE
               ADD 1 TO WS-CONT-PROCESADOS
           ELSE
               ADD 1 TO WS-CONT-ERRORES
           END-IF.
      *
       MOVER-DATOS-HOST-VARIABLES.
           MOVE WS-ENT-CODIGO         TO HV-USU-CODIGO
           MOVE WS-ENT-NOMBRE         TO HV-USU-NOMBRE
           MOVE WS-ENT-APELLIDO       TO HV-USU-APELLIDO
           MOVE WS-ENT-TIPO-USUARIO   TO HV-USU-TIPO-USUARIO
           MOVE WS-ENT-EMAIL          TO HV-USU-EMAIL
           MOVE WS-ENT-TELEFONO       TO HV-USU-TELEFONO
           MOVE WS-ENT-DIRECCION      TO HV-USU-DIRECCION
           MOVE WS-FECHA-PROCESO      TO HV-USU-FECHA-ALTA
           MOVE WS-FECHA-PROCESO      TO HV-USU-FECHA-BAJA
           IF WS-ENT-TIPO-TRANS = 'B'
               MOVE 'I'               TO HV-USU-ESTADO
           ELSE
               MOVE 'A'               TO HV-USU-ESTADO
           END-IF.
      *
       INSERTAR-EN-DB2.
           EXEC SQL
               INSERT INTO KC03B1D.USUARIOS
                   (COD_USUARIO, NOMBRE, APELLIDO, TIPO_USUARIO,
                    EMAIL, TELEFONO, DIRECCION, FECHA_ALTA, ESTADO)
               VALUES
                   (:HV-USU-CODIGO, :HV-USU-NOMBRE,
                    :HV-USU-APELLIDO, :HV-USU-TIPO-USUARIO,
                    :HV-USU-EMAIL, :HV-USU-TELEFONO,
                    :HV-USU-DIRECCION,
                    CURRENT DATE, :HV-USU-ESTADO)
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                    MOVE 'S' TO WS-DB2-RESULTADO
                    PERFORM COMMIT-TRANSACCION
               WHEN SQL-DUPLICATE
                   DISPLAY 'USUARIO YA EXISTE: ' HV-USU-CODIGO
               WHEN OTHER
                   DISPLAY 'ERROR SQL: ' SQLCODE
                   DISPLAY 'ESTADO ERROR SQL: ' SQLSTATE
                   PERFORM ROLLBACK-TRANSACCION
           END-EVALUATE.
      *
       MODIFICAR-EN-DB2.
           EXEC SQL
               UPDATE KC03B1D.USUARIOS
                  SET NOMBRE = :HV-USU-NOMBRE,
                      APELLIDO = :HV-USU-APELLIDO,
                      TIPO_USUARIO = :HV-USU-TIPO-USUARIO,
                      EMAIL = :HV-USU-EMAIL,
                      TELEFONO = :HV-USU-TELEFONO,
                      DIRECCION = :HV-USU-DIRECCION,
                      ESTADO = 'A'
                WHERE COD_USUARIO = :HV-USU-CODIGO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                    IF SQLERRD(3) > ZERO
                        MOVE 'S' TO WS-DB2-RESULTADO
                        PERFORM COMMIT-TRANSACCION
                    ELSE
                        DISPLAY 'USUARIO NO ENCONTRADO: '
                                HV-USU-CODIGO
                        PERFORM ROLLBACK-TRANSACCION
                    END-IF
               WHEN OTHER
                   DISPLAY 'ERROR SQL: ' SQLCODE
                   DISPLAY 'ESTADO ERROR SQL: ' SQLSTATE
                   PERFORM ROLLBACK-TRANSACCION
           END-EVALUATE.
      *
       BAJAR-EN-DB2.
           EXEC SQL
               UPDATE KC03B1D.USUARIOS
                  SET ESTADO = 'I',
                      FECHA_BAJA = CURRENT DATE
                WHERE COD_USUARIO = :HV-USU-CODIGO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                    IF SQLERRD(3) > ZERO
                        MOVE 'S' TO WS-DB2-RESULTADO
                        PERFORM COMMIT-TRANSACCION
                    ELSE
                        DISPLAY 'USUARIO NO ENCONTRADO: '
                                HV-USU-CODIGO
                        PERFORM ROLLBACK-TRANSACCION
                    END-IF
               WHEN OTHER
                   DISPLAY 'ERROR SQL: ' SQLCODE
                   DISPLAY 'ESTADO ERROR SQL: ' SQLSTATE
                   PERFORM ROLLBACK-TRANSACCION
           END-EVALUATE.
      *
       COMMIT-TRANSACCION.
           EXEC SQL COMMIT END-EXEC.
      *
       ROLLBACK-TRANSACCION.
           EXEC SQL ROLLBACK END-EXEC.
      *
       ESCRIBIR-ERROR.
           DISPLAY 'REGISTRO CON ERROR - LINEA: ' WS-CONT-LEIDOS
           DISPLAY 'CODIGO: ' WS-ENT-CODIGO
           ADD 1 TO WS-CONT-ERRORES.
      *
      * RUTINAS DE REPORTE
      *
       ESCRIBIR-CABECERA-REPORTE.
           IF WS-CONTADOR-LINEAS > 55
               PERFORM SALTO-PAGINA
           END-IF.
      *
       SALTO-PAGINA.
           WRITE REG-REPORTE FROM LINEA-CABECERA-1
               AFTER ADVANCING PAGE
           WRITE REG-REPORTE FROM LINEA-CABECERA-2
               AFTER ADVANCING 1 LINE
           MOVE WS-FECHA-PROCESO      TO LIN-FECHA
           MOVE 'REPORTE DE CARGA DE USUARIOS'
                                      TO LIN-TITULO-REPORTE
           MOVE WS-NUMERO-PAGINA      TO LIN-NUMERO-PAGINA
           WRITE REG-REPORTE FROM LINEA-CABECERA-3
               AFTER ADVANCING 2 LINES
           WRITE REG-REPORTE FROM LINEA-SEPARADOR
               AFTER ADVANCING 1 LINE
           WRITE REG-REPORTE FROM LINEA-TITULO-USUARIOS
               AFTER ADVANCING 2 LINES
           WRITE REG-REPORTE FROM LINEA-SEPARADOR
               AFTER ADVANCING 1 LINE
           MOVE 1                     TO WS-CONTADOR-LINEAS
           ADD 1                      TO WS-NUMERO-PAGINA.
      *
       ESCRIBIR-DETALLE-REPORTE.
           IF WS-CONTADOR-LINEAS > 55
               PERFORM SALTO-PAGINA
           END-IF
           MOVE HV-USU-CODIGO         TO LIN-USU-CODIGO
           MOVE HV-USU-NOMBRE         TO LIN-USU-NOMBRE
           MOVE HV-USU-APELLIDO       TO LIN-USU-APELLIDO
           MOVE HV-USU-TIPO-USUARIO   TO LIN-USU-TIPO-USUARIO
           MOVE HV-USU-EMAIL          TO LIN-USU-EMAIL
           MOVE HV-USU-TELEFONO       TO LIN-USU-TELEFONO
           MOVE HV-USU-DIRECCION      TO LIN-USU-DIRECCION
           MOVE HV-USU-FECHA-ALTA     TO LIN-USU-FECHA-ALTA
           MOVE HV-USU-ESTADO         TO LIN-USU-ESTADO
           WRITE REG-REPORTE FROM LINEA-DETALLE-USUARIO
               AFTER ADVANCING 1 LINE
           ADD 1                      TO WS-CONTADOR-LINEAS.
      *
       ESCRIBIR-TOTALES.
           MOVE WS-CONT-LEIDOS        TO LIN-TOTAL-REGISTROS
           WRITE REG-REPORTE FROM LINEA-TOTAL-REGISTROS
               AFTER ADVANCING 3 LINES
           MOVE WS-CONT-ERRORES       TO LIN-TOTAL-ERRORES
           WRITE REG-REPORTE FROM LINEA-TOTAL-ERRORES
               AFTER ADVANCING 1 LINE.
      *
       OBTENER-FECHA-PROCESO.
           ACCEPT WS-FECHA-PROCESO FROM DATE YYYYMMDD
           INSPECT WS-FECHA-PROCESO
               REPLACING ALL '/' BY '-'.
