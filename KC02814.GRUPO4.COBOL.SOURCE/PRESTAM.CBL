      ***************************************************************
      * PROGRAMA: PRESTAM - PROCESAMIENTO DE PRESTAMOS EN DB2     *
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
       PROGRAM-ID. PRESTAM.
       AUTHOR. ESTUDIANTE KC03B1D.
       DATE-WRITTEN. 10/06/2026.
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
           RECORD CONTAINS 35 CHARACTERS
           BLOCK CONTAINS 0 RECORDS
           DATA RECORD IS REG-ENTRADA.
       01 REG-ENTRADA                 PIC X(35).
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
       01 HV-PRESTAMO.
           05 HV-PRES-NUM-PRESTAMO   PIC S9(9) COMP.
           05 HV-PRES-COD-LIBRO       PIC X(10).
           05 HV-PRES-COD-USUARIO     PIC X(10).
           05 HV-PRES-FECHA-PRESTAMO  PIC X(10).
           05 HV-PRES-FECHA-DEVOL     PIC X(10).
           05 HV-PRES-ESTADO          PIC X(1).
           05 HV-PRES-MULTA           PIC S9(5)V99 COMP-3.
           05 HV-PRES-OBSERVACIONES   PIC X(100).
       01 HV-VALIDACIONES.
           05 HV-USU-TIPO             PIC X(1).
           05 HV-USU-ESTADO           PIC X(1).
           05 HV-LIB-ESTADO           PIC X(1).
           05 HV-LIB-STOCK-DISP       PIC S9(9) COMP.
           05 HV-CANT-PRESTAMOS       PIC S9(9) COMP.
           05 HV-CANT-VENCIDOS        PIC S9(9) COMP.
           05 HV-DIAS-PRESTAMO        PIC S9(9) COMP.
           05 HV-MAX-PRESTAMOS        PIC S9(9) COMP.
           05 HV-MULTA-DIA            PIC S9(3)V99 COMP-3.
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
           05 WS-ENT-COD-USUARIO      PIC X(10).
           05 FILLER                  PIC X(1).
           05 WS-ENT-COD-LIBRO        PIC X(10).
           05 FILLER                  PIC X(1).
           05 WS-ENT-FECHA            PIC X(10).
           05 FILLER                  PIC X(1).
      *
      * LINEAS DE REPORTE
      *
           COPY LINREP.
      *
       01 LINEA-TITULO-PRESTAMOS.
           05 FILLER                  PIC X(5)  VALUE 'TIPO'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'USUARIO'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'LIBRO'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'FECHA'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'ESTADO'.
           05 FILLER                  PIC X(80) VALUE SPACES.

       01 LINEA-DETALLE-PRESTAMO.
           05 LIN-PRE-TIPO            PIC X(1).
           05 FILLER                  PIC X(6)  VALUE SPACES.
           05 LIN-PRE-USUARIO         PIC X(10).
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 LIN-PRE-LIBRO           PIC X(10).
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 LIN-PRE-FECHA           PIC X(10).
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 LIN-PRE-ESTADO          PIC X(10).
           05 FILLER                  PIC X(80) VALUE SPACES.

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
           DISPLAY 'INICIANDO PROGRAMA PRESTAM'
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
           IF NOT ( WS-ENT-TIPO-TRANS = 'P'
                    OR WS-ENT-TIPO-TRANS = 'D')
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-COD-USUARIO = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-COD-LIBRO = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF
           IF WS-ENT-FECHA = SPACES
               MOVE 'N' TO WS-RESULTADO
           END-IF.
      *
       PROCESAR-REGISTRO.
           PERFORM MOVER-DATOS-HOST-VARIABLES
           MOVE 'S' TO WS-DB2-RESULTADO
           EVALUATE WS-ENT-TIPO-TRANS
               WHEN 'P'
                   PERFORM VALIDAR-PRESTAMO-DB2
                   IF WS-DB2-OK
                       PERFORM INSERTAR-EN-DB2
                   END-IF
                   IF WS-DB2-OK
                       PERFORM DESCONTAR-STOCK-DB2
                   END-IF
                   IF WS-DB2-OK
                       PERFORM COMMIT-TRANSACCION
                   ELSE
                       PERFORM ROLLBACK-TRANSACCION
                   END-IF
               WHEN 'D'
                   PERFORM VALIDAR-DEVOLUCION-DB2
                   IF WS-DB2-OK
                       PERFORM ACTUALIZAR-DEVOLUCION-DB2
                   END-IF
                   IF WS-DB2-OK
                       PERFORM SUMAR-STOCK-DB2
                   END-IF
                   IF WS-DB2-OK
                       PERFORM COMMIT-TRANSACCION
                   ELSE
                       PERFORM ROLLBACK-TRANSACCION
                   END-IF
           END-EVALUATE
           IF WS-DB2-OK
               PERFORM ESCRIBIR-DETALLE-REPORTE
               ADD 1 TO WS-CONT-PROCESADOS
           END-IF.
      *
       VALIDAR-PRESTAMO-DB2.
           PERFORM OBTENER-USUARIO-DB2
           IF WS-DB2-OK
               PERFORM OBTENER-LIBRO-DB2
           END-IF
           IF WS-DB2-OK
               PERFORM OBTENER-PARAMETROS-USUARIO
           END-IF
           IF WS-DB2-OK
               PERFORM CONTAR-PRESTAMOS-ACTIVOS
           END-IF
           IF WS-DB2-OK
              AND HV-CANT-PRESTAMOS >= HV-MAX-PRESTAMOS
               DISPLAY 'USUARIO SUPERA MAXIMO DE PRESTAMOS: '
                       HV-PRES-COD-USUARIO
               MOVE 'N' TO WS-DB2-RESULTADO
               ADD 1 TO WS-CONT-ERRORES
           END-IF
           IF WS-DB2-OK
               PERFORM CONTAR-PRESTAMOS-VENCIDOS
           END-IF
           IF WS-DB2-OK
              AND HV-CANT-VENCIDOS > ZERO
               DISPLAY 'USUARIO CON PRESTAMOS VENCIDOS: '
                       HV-PRES-COD-USUARIO
               MOVE 'N' TO WS-DB2-RESULTADO
               ADD 1 TO WS-CONT-ERRORES
           END-IF.
      *
       VALIDAR-DEVOLUCION-DB2.
           PERFORM OBTENER-PRESTAMO-PENDIENTE.
      *
       OBTENER-USUARIO-DB2.
           EXEC SQL
               SELECT TIPO_USUARIO, ESTADO
                 INTO :HV-USU-TIPO, :HV-USU-ESTADO
                 FROM KC03B1D.USUARIOS
                WHERE COD_USUARIO = :HV-PRES-COD-USUARIO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                   IF HV-USU-ESTADO NOT = 'A'
                       DISPLAY 'USUARIO INACTIVO: '
                               HV-PRES-COD-USUARIO
                       MOVE 'N' TO WS-DB2-RESULTADO
                       ADD 1 TO WS-CONT-ERRORES
                   END-IF
               WHEN SQL-NOT-FOUND
                   DISPLAY 'USUARIO NO EXISTE: '
                           HV-PRES-COD-USUARIO
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
               WHEN OTHER
                   DISPLAY 'ERROR SQL USUARIO: ' SQLCODE
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
           END-EVALUATE.
      *
       OBTENER-LIBRO-DB2.
           EXEC SQL
               SELECT ESTADO, STOCK_DISPONIBLE
                 INTO :HV-LIB-ESTADO, :HV-LIB-STOCK-DISP
                 FROM KC03B1D.LIBROS
                WHERE COD_LIBRO = :HV-PRES-COD-LIBRO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                   IF HV-LIB-ESTADO NOT = 'A'
                       DISPLAY 'LIBRO INACTIVO: '
                               HV-PRES-COD-LIBRO
                       MOVE 'N' TO WS-DB2-RESULTADO
                       ADD 1 TO WS-CONT-ERRORES
                   ELSE
                       IF HV-LIB-STOCK-DISP <= ZERO
                           DISPLAY 'LIBRO SIN STOCK: '
                                   HV-PRES-COD-LIBRO
                           MOVE 'N' TO WS-DB2-RESULTADO
                           ADD 1 TO WS-CONT-ERRORES
                       END-IF
                   END-IF
               WHEN SQL-NOT-FOUND
                   DISPLAY 'LIBRO NO EXISTE: '
                           HV-PRES-COD-LIBRO
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
               WHEN OTHER
                   DISPLAY 'ERROR SQL LIBRO: ' SQLCODE
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
           END-EVALUATE.
      *
       OBTENER-PARAMETROS-USUARIO.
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
                   DISPLAY 'TIPO DE USUARIO INVALIDO: ' HV-USU-TIPO
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
           END-EVALUATE.
      *
       CONTAR-PRESTAMOS-ACTIVOS.
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-CANT-PRESTAMOS
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_USUARIO = :HV-PRES-COD-USUARIO
                  AND ESTADO = 'P'
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               DISPLAY 'ERROR SQL CANT PRESTAMOS: ' SQLCODE
               MOVE 'N' TO WS-DB2-RESULTADO
               ADD 1 TO WS-CONT-ERRORES
           END-IF.
      *
       CONTAR-PRESTAMOS-VENCIDOS.
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-CANT-VENCIDOS
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_USUARIO = :HV-PRES-COD-USUARIO
                  AND ESTADO = 'P'
                  AND FECHA_LIMITE < DATE(:HV-PRES-FECHA-PRESTAMO)
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               DISPLAY 'ERROR SQL PRESTAMOS VENCIDOS: ' SQLCODE
               MOVE 'N' TO WS-DB2-RESULTADO
               ADD 1 TO WS-CONT-ERRORES
           END-IF.
      *
       OBTENER-PRESTAMO-PENDIENTE.
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-CANT-PRESTAMOS
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_LIBRO = :HV-PRES-COD-LIBRO
                  AND COD_USUARIO = :HV-PRES-COD-USUARIO
                  AND ESTADO = 'P'
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                   IF HV-CANT-PRESTAMOS = ZERO
                       DISPLAY 'PRESTAMO PENDIENTE NO EXISTE: '
                               HV-PRES-COD-USUARIO ' '
                               HV-PRES-COD-LIBRO
                       MOVE 'N' TO WS-DB2-RESULTADO
                       ADD 1 TO WS-CONT-ERRORES
                   ELSE
                       PERFORM OBTENER-NRO-PRESTAMO-DB2
                   END-IF
               WHEN OTHER
                   DISPLAY 'ERROR SQL PRESTAMO PENDIENTE: ' SQLCODE
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
           END-EVALUATE.
      *
       OBTENER-NRO-PRESTAMO-DB2.
           EXEC SQL
               SELECT MIN(NUM_PRESTAMO)
                 INTO :HV-PRES-NUM-PRESTAMO
                 FROM KC03B1D.PRESTAMOS
                WHERE COD_LIBRO = :HV-PRES-COD-LIBRO
                  AND COD_USUARIO = :HV-PRES-COD-USUARIO
                  AND ESTADO = 'P'
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           IF NOT SQL-OK
               DISPLAY 'ERROR SQL NRO PRESTAMO: ' SQLCODE
               MOVE 'N' TO WS-DB2-RESULTADO
               ADD 1 TO WS-CONT-ERRORES
           END-IF.
      *
      *
       MOVER-DATOS-HOST-VARIABLES.
           MOVE ZERO                  TO HV-PRES-NUM-PRESTAMO
           MOVE WS-ENT-COD-LIBRO      TO HV-PRES-COD-LIBRO
           MOVE WS-ENT-COD-USUARIO    TO HV-PRES-COD-USUARIO
           MOVE WS-ENT-FECHA          TO HV-PRES-FECHA-PRESTAMO
           MOVE WS-ENT-FECHA          TO HV-PRES-FECHA-DEVOL
           MOVE ZERO                  TO HV-PRES-MULTA
           MOVE CONST-MULTA-DIA       TO HV-MULTA-DIA
           MOVE SPACES                TO HV-PRES-OBSERVACIONES
           IF WS-ENT-TIPO-TRANS = 'P'
               MOVE 'P'               TO HV-PRES-ESTADO
           ELSE
               MOVE 'D'               TO HV-PRES-ESTADO
           END-IF.
      *
       INSERTAR-EN-DB2.
           EVALUATE HV-USU-TIPO
               WHEN 'E'
                   PERFORM INSERTAR-ESTUDIANTE-DB2
               WHEN 'D'
                   PERFORM INSERTAR-DOCENTE-DB2
               WHEN 'A'
                   PERFORM INSERTAR-ADMIN-DB2
           END-EVALUATE.
      *
       INSERTAR-ESTUDIANTE-DB2.
           EXEC SQL
               INSERT INTO KC03B1D.PRESTAMOS
                   (NUM_PRESTAMO, COD_LIBRO, COD_USUARIO,
                    FECHA_PRESTAMO, FECHA_LIMITE, ESTADO,
                    MULTA, OBSERVACIONES)
               VALUES
                   (NEXT VALUE FOR KC03B1D.SEQ_PRESTAMOS,
                    :HV-PRES-COD-LIBRO, :HV-PRES-COD-USUARIO,
                    DATE(:HV-PRES-FECHA-PRESTAMO),
                    DATE(:HV-PRES-FECHA-PRESTAMO) + 15 DAYS,
                    :HV-PRES-ESTADO, :HV-PRES-MULTA,
                    :HV-PRES-OBSERVACIONES)
           END-EXEC
           PERFORM CONTROLAR-INSERT-PRESTAMO.
      *
       INSERTAR-DOCENTE-DB2.
           EXEC SQL
               INSERT INTO KC03B1D.PRESTAMOS
                   (NUM_PRESTAMO, COD_LIBRO, COD_USUARIO,
                    FECHA_PRESTAMO, FECHA_LIMITE, ESTADO,
                    MULTA, OBSERVACIONES)
               VALUES
                   (NEXT VALUE FOR KC03B1D.SEQ_PRESTAMOS,
                    :HV-PRES-COD-LIBRO, :HV-PRES-COD-USUARIO,
                    DATE(:HV-PRES-FECHA-PRESTAMO),
                    DATE(:HV-PRES-FECHA-PRESTAMO) + 30 DAYS,
                    :HV-PRES-ESTADO, :HV-PRES-MULTA,
                    :HV-PRES-OBSERVACIONES)
           END-EXEC
           PERFORM CONTROLAR-INSERT-PRESTAMO.
      *
       INSERTAR-ADMIN-DB2.
           EXEC SQL
               INSERT INTO KC03B1D.PRESTAMOS
                   (NUM_PRESTAMO, COD_LIBRO, COD_USUARIO,
                    FECHA_PRESTAMO, FECHA_LIMITE, ESTADO,
                    MULTA, OBSERVACIONES)
               VALUES
                   (NEXT VALUE FOR KC03B1D.SEQ_PRESTAMOS,
                    :HV-PRES-COD-LIBRO, :HV-PRES-COD-USUARIO,
                    DATE(:HV-PRES-FECHA-PRESTAMO),
                    DATE(:HV-PRES-FECHA-PRESTAMO) + 20 DAYS,
                    :HV-PRES-ESTADO, :HV-PRES-MULTA,
                    :HV-PRES-OBSERVACIONES)
           END-EXEC
           PERFORM CONTROLAR-INSERT-PRESTAMO.
      *
       CONTROLAR-INSERT-PRESTAMO.
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                   MOVE 'S' TO WS-DB2-RESULTADO
               WHEN SQL-DUPLICATE
                   DISPLAY 'PRESTAMO YA EXISTE: ' HV-PRES-COD-LIBRO
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
               WHEN OTHER
                   DISPLAY 'ERROR SQL INSERT PRESTAMO: ' SQLCODE
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
           END-EVALUATE.
      *
       DESCONTAR-STOCK-DB2.
           EXEC SQL
               UPDATE KC03B1D.LIBROS
                  SET STOCK_DISPONIBLE = STOCK_DISPONIBLE - 1
                WHERE COD_LIBRO = :HV-PRES-COD-LIBRO
                  AND ESTADO = 'A'
                  AND STOCK_DISPONIBLE > 0
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                   IF SQLERRD(3) > ZERO
                       MOVE 'S' TO WS-DB2-RESULTADO
                   ELSE
                       DISPLAY 'NO SE PUDO DESCONTAR STOCK: '
                               HV-PRES-COD-LIBRO
                       MOVE 'N' TO WS-DB2-RESULTADO
                       ADD 1 TO WS-CONT-ERRORES
                   END-IF
               WHEN OTHER
                   DISPLAY 'ERROR SQL DESCONTAR STOCK: ' SQLCODE
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
           END-EVALUATE.
      *
       ACTUALIZAR-DEVOLUCION-DB2.
           EXEC SQL
               UPDATE KC03B1D.PRESTAMOS
                  SET FECHA_DEVOL = DATE(:HV-PRES-FECHA-DEVOL),
                      ESTADO = :HV-PRES-ESTADO,
                      MULTA =
                        CASE
                          WHEN DATE(:HV-PRES-FECHA-DEVOL) > FECHA_LIMITE
                          THEN DECIMAL(
                            (DAYS(DATE(:HV-PRES-FECHA-DEVOL))
                             - DAYS(FECHA_LIMITE))
                            * :HV-MULTA-DIA, 7, 2)
                          ELSE 0.00
                        END
                WHERE NUM_PRESTAMO = :HV-PRES-NUM-PRESTAMO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                   IF SQLERRD(3) > ZERO
                       MOVE 'S' TO WS-DB2-RESULTADO
                   ELSE
                       DISPLAY 'NO SE ACTUALIZO DEVOLUCION: '
                               HV-PRES-COD-USUARIO ' '
                               HV-PRES-COD-LIBRO
                       MOVE 'N' TO WS-DB2-RESULTADO
                       ADD 1 TO WS-CONT-ERRORES
                   END-IF
               WHEN OTHER
                   DISPLAY 'ERROR SQL DEVOLUCION: ' SQLCODE
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
           END-EVALUATE.
      *
       SUMAR-STOCK-DB2.
           EXEC SQL
               UPDATE KC03B1D.LIBROS
                  SET STOCK_DISPONIBLE = STOCK_DISPONIBLE + 1
                WHERE COD_LIBRO = :HV-PRES-COD-LIBRO
           END-EXEC
           MOVE SQLCODE TO WS-SQLCODE
           EVALUATE TRUE
               WHEN SQL-OK
                   IF SQLERRD(3) > ZERO
                       MOVE 'S' TO WS-DB2-RESULTADO
                   ELSE
                       DISPLAY 'NO SE PUDO SUMAR STOCK: '
                               HV-PRES-COD-LIBRO
                       MOVE 'N' TO WS-DB2-RESULTADO
                       ADD 1 TO WS-CONT-ERRORES
                   END-IF
               WHEN OTHER
                   DISPLAY 'ERROR SQL SUMAR STOCK: ' SQLCODE
                   MOVE 'N' TO WS-DB2-RESULTADO
                   ADD 1 TO WS-CONT-ERRORES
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
           DISPLAY 'USUARIO: ' WS-ENT-COD-USUARIO
           DISPLAY 'LIBRO:   ' WS-ENT-COD-LIBRO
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
           MOVE 'REPORTE DE PROCESO DE PRESTAMOS'
                                      TO LIN-TITULO-REPORTE
           MOVE WS-NUMERO-PAGINA      TO LIN-NUMERO-PAGINA
           WRITE REG-REPORTE FROM LINEA-CABECERA-3
               AFTER ADVANCING 2 LINES
           WRITE REG-REPORTE FROM LINEA-SEPARADOR
               AFTER ADVANCING 1 LINE
           WRITE REG-REPORTE FROM LINEA-TITULO-PRESTAMOS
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
           MOVE WS-ENT-TIPO-TRANS     TO LIN-PRE-TIPO
           MOVE HV-PRES-COD-USUARIO   TO LIN-PRE-USUARIO
           MOVE HV-PRES-COD-LIBRO     TO LIN-PRE-LIBRO
           MOVE HV-PRES-FECHA-PRESTAMO TO LIN-PRE-FECHA
           MOVE HV-PRES-ESTADO        TO LIN-PRE-ESTADO
           WRITE REG-REPORTE FROM LINEA-DETALLE-PRESTAMO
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
