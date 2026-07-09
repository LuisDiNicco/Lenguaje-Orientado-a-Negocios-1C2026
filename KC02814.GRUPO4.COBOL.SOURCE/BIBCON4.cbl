       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIBCON4.
       AUTHOR. GRUPO 4.
      *****************************************************************
      * PROGRAMA: BIBCON4 - CONSULTA DE LIBROS (CICS + DB2)           *
      *   - TABLA REAL: KC03B1D.LIBROS (VER RUNSQL)                   *
      *   - BUSQUEDA POR CODIGO / TITULO / AUTOR / CATEGORIA          *
      *   - PAGINACION DE 10 LIBROS POR PANTALLA (PF7/PF8)            *
      *   - TRANSID CON4 / MAPSET CONMAP4 / MAPA CONS                 *
      *   - ENTRADA DESDE EL MENU (XCTL DE BIBMEN4, COMMAREA 80)      *
      *****************************************************************

       DATA DIVISION.

       WORKING-STORAGE SECTION.
       COPY DFHAID.
       COPY CONMAP4.

       01  WS-VARIABLES.
           05 WS-RESP                PIC S9(8) COMP VALUE 0.
           05 WS-I                   PIC S9(4) COMP VALUE 0.
           05 WS-LINEA               PIC S9(4) COMP VALUE 0.
           05 WS-SKIP                PIC S9(4) COMP VALUE 0.
           05 WS-FILAS-PAGINA        PIC S9(4) COMP VALUE 0.
           05 WS-MAX-PAGINAS         PIC S9(4) COMP VALUE 0.

      *
      * CRITERIOS DE BUSQUEDA LEIDOS DEL MAPA
      *
       01  WS-CRITERIOS.
           05 WS-BUS-CODIGO          PIC X(10) VALUE SPACES.
           05 WS-BUS-TITULO          PIC X(30) VALUE SPACES.
           05 WS-BUS-AUTOR           PIC X(20) VALUE SPACES.
           05 WS-BUS-CATEG           PIC X(20) VALUE SPACES.

      *
      * AREA AUXILIAR PARA ARMAR PATRONES LIKE
      *
       01  WS-AUX-PATRON.
           05 WS-VALOR-BUSQUEDA      PIC X(60).
           05 WS-PATRON-LIKE         PIC X(62).
           05 WS-PATRON-LEN          PIC S9(4) COMP VALUE 0.
           05 WS-LEN-VALOR           PIC S9(4) COMP VALUE 0.

      *
      * LINEA DE DETALLE QUE SE ENVIA A CADA RENGLON DEL MAPA
      *
       01  WS-LINEA-LIBRO.
           05 WL-CODIGO              PIC X(10).
           05 FILLER                 PIC X(02) VALUE SPACES.
           05 WL-TITULO              PIC X(25).
           05 FILLER                 PIC X(01) VALUE SPACES.
           05 WL-AUTOR               PIC X(20).
           05 FILLER                 PIC X(01) VALUE SPACES.
           05 WL-ANIO                PIC 9(4).
           05 FILLER                 PIC X(01) VALUE SPACES.
           05 WL-STOCK               PIC ZZ9.
           05 FILLER                 PIC X(01) VALUE SPACES.
           05 WL-UBIC                PIC X(10).

      *
      * MENSAJE DE ESTADO / PAGINACION
      *
       01  WS-MSG-ESTADO.
           05 FILLER                 PIC X(08) VALUE 'PAGINA: '.
           05 WS-ME-PAG              PIC ZZ9.
           05 FILLER                 PIC X(05) VALUE ' DE: '.
           05 WS-ME-MAX              PIC ZZ9.
           05 FILLER                 PIC X(09) VALUE '  TOTAL: '.
           05 WS-ME-TOT              PIC ZZZZ9.
           05 FILLER                 PIC X(07) VALUE ' LIBROS'.

      *
      * MENSAJE DE ERROR DB2 (CON SQLCODE PARA DIAGNOSTICO)
      *
       01  WS-MSG-ERROR.
           05 WS-MERR-TEXTO          PIC X(30) VALUE SPACES.
           05 FILLER                 PIC X(09) VALUE ' SQLCODE='.
           05 WS-MERR-SQLCODE        PIC -(8)9.

      *
      * AREA QUE VIAJA EN LA COMMAREA (PAGINA ACTUAL)
      *
       01  WS-COMMAREA.
           05 WS-CA-PAGINA           PIC S9(4) COMP VALUE 1.

      *
      * DECLARACIONES DB2
      *
           EXEC SQL INCLUDE SQLCA END-EXEC.
      *
      * VARIABLES HOST DB2 - FILA DEL CURSOR
      *
       01  DCL-LIBRO-CONS.
           05 DCL-CONS-CODIGO            PIC X(10).
           05 DCL-CONS-TITULO            PIC X(60).
           05 DCL-CONS-AUTOR             PIC X(40).
           05 DCL-CONS-ANIO              PIC S9(9) COMP.
           05 DCL-CONS-STOCK-DISPONIBLE  PIC S9(9) COMP.
           05 DCL-CONS-UBICACION         PIC X(10).

       01  DCL-PAGINA-ACTUAL             PIC S9(4) COMP VALUE 1.
       01  DCL-TOTAL-RESULTADOS          PIC S9(9) COMP VALUE 0.

      *
      * LITERALES COMO HOST VARIABLES (EL DELIMITADOR SQL DE ESTA
      * INSTALACION NO ACEPTA COMILLAS SIMPLES EN LOS LITERALES:
      * EL BIND DABA SQLCODE -206 TRATANDO 'A' COMO IDENTIFICADOR)
      *
       01  HV-EST-ACTIVO                 PIC X(1) VALUE 'A'.
       01  HV-UBIC-VACIA                 PIC X(10) VALUE SPACES.

      *
      * PATRONES LIKE COMO VARCHAR (LEN + TEXTO).
      * SI EL CRITERIO ESTA VACIO EL PATRON ES '%' (TRAE TODO).
      *
       01  DCL-LIKE-CODIGO.
           49 LK-COD-LEN  PIC S9(4) COMP.
           49 LK-COD-TXT  PIC X(62).
       01  DCL-LIKE-TITULO.
           49 LK-TIT-LEN  PIC S9(4) COMP.
           49 LK-TIT-TXT  PIC X(62).
       01  DCL-LIKE-AUTOR.
           49 LK-AUT-LEN  PIC S9(4) COMP.
           49 LK-AUT-TXT  PIC X(62).
       01  DCL-LIKE-CATEG.
           49 LK-CAT-LEN  PIC S9(4) COMP.
           49 LK-CAT-TXT  PIC X(62).

       LINKAGE SECTION.
       01  DFHCOMMAREA.
           05 LK-PAGINA              PIC S9(4) COMP.

       PROCEDURE DIVISION.

       MAIN-LOGIC.
      *    SI LA COMMAREA NO ES LA NUESTRA (VIENE DEL MENU CON 80
      *    BYTES O ES LA PRIMERA VEZ) => PANTALLA INICIAL
           IF EIBCALEN = LENGTH OF WS-COMMAREA
               MOVE LK-PAGINA TO DCL-PAGINA-ACTUAL
           ELSE
               MOVE 1 TO DCL-PAGINA-ACTUAL
           END-IF

           EVALUATE TRUE
               WHEN EIBCALEN NOT = LENGTH OF WS-COMMAREA
                    PERFORM MOSTRAR-PRIMERA-VEZ
               WHEN EIBAID = DFHCLEAR
                    PERFORM MOSTRAR-PRIMERA-VEZ
               WHEN EIBAID = DFHPF3
                    PERFORM VOLVER-AL-MENU
               WHEN EIBAID = DFHENTER
                    PERFORM LEER-CRITERIOS
                    MOVE 1 TO DCL-PAGINA-ACTUAL
                    PERFORM OBTENER-DATOS-DB2
                    PERFORM ENVIAR-MAPA-CON-DATOS
               WHEN EIBAID = DFHPF7
                    PERFORM LEER-CRITERIOS
                    SUBTRACT 1 FROM DCL-PAGINA-ACTUAL
                    PERFORM OBTENER-DATOS-DB2
                    PERFORM ENVIAR-MAPA-CON-DATOS
               WHEN EIBAID = DFHPF8
                    PERFORM LEER-CRITERIOS
                    ADD 1 TO DCL-PAGINA-ACTUAL
                    PERFORM OBTENER-DATOS-DB2
                    PERFORM ENVIAR-MAPA-CON-DATOS
               WHEN OTHER
                    MOVE LOW-VALUES TO CONSO
                    MOVE 'TECLA NO VALIDA' TO MSGSTATO
                    PERFORM ENVIAR-MAPA-CON-DATOS
           END-EVALUATE

      *    GUARDAR LA PAGINA ACTUAL PARA LA PROXIMA INTERACCION
           MOVE DCL-PAGINA-ACTUAL TO WS-CA-PAGINA

           EXEC CICS RETURN
                TRANSID('CON4')
                COMMAREA(WS-COMMAREA)
                LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC.

      *--------------------------------------------------------------
      *   PRIMERA ENTRADA / CLEAR: FORMULARIO VACIO, SIN TOCAR DB2
      *--------------------------------------------------------------
       MOSTRAR-PRIMERA-VEZ.
           MOVE LOW-VALUES TO CONSO
           MOVE SPACES TO WS-BUS-CODIGO
           MOVE SPACES TO WS-BUS-TITULO
           MOVE SPACES TO WS-BUS-AUTOR
           MOVE SPACES TO WS-BUS-CATEG
           MOVE 1 TO DCL-PAGINA-ACTUAL
           MOVE 'INGRESE CRITERIO(S) Y PRESIONE ENTER' TO MSGSTATO
           PERFORM ENVIAR-MAPA-INICIAL.

      *--------------------------------------------------------------
      *   LEER LOS CRITERIOS DE BUSQUEDA DEL MAPA
      *--------------------------------------------------------------
       LEER-CRITERIOS.
           EXEC CICS RECEIVE MAP('CONS')
                MAPSET('CONMAP4')
                INTO(CONSI)
                RESP(WS-RESP)
           END-EXEC

           IF WS-RESP = DFHRESP(NORMAL)
      *        TODO A MAYUSCULAS: LA BUSQUEDA ES CASE-INSENSITIVE
      *        (EL SQL COMPARA CONTRA UPPER(COLUMNA))
               MOVE FUNCTION UPPER-CASE(CODIGOI) TO WS-BUS-CODIGO
               MOVE FUNCTION UPPER-CASE(TITULOI) TO WS-BUS-TITULO
               MOVE FUNCTION UPPER-CASE(AUTORI)  TO WS-BUS-AUTOR
               MOVE FUNCTION UPPER-CASE(CATEGI)  TO WS-BUS-CATEG
           END-IF.

      *--------------------------------------------------------------
      *   OBTENER DATOS DE DB2 Y LLENAR EL MAPA
      *--------------------------------------------------------------
       OBTENER-DATOS-DB2.
           PERFORM PREPARAR-SALIDA
           PERFORM ARMAR-PATRONES-BUSQUEDA
           PERFORM CONTAR-RESULTADOS

           IF DCL-TOTAL-RESULTADOS = 0
               IF LIN01O = SPACES
                   MOVE 'NO SE ENCONTRARON LIBROS PARA LA BUSQUEDA'
                         TO LIN01O
               END-IF
               MOVE 0 TO WS-MAX-PAGINAS
               MOVE 1 TO DCL-PAGINA-ACTUAL
           ELSE
               COMPUTE WS-MAX-PAGINAS =
                   (DCL-TOTAL-RESULTADOS + 9) / 10
               PERFORM AJUSTAR-PAGINA
               PERFORM LISTAR-PAGINA
           END-IF

           PERFORM ARMAR-MSG-ESTADO.

      *--------------------------------------------------------------
      *   LIMPIAR EL AREA DE SALIDA DEL MAPA
      *--------------------------------------------------------------
       PREPARAR-SALIDA.
           MOVE LOW-VALUES TO CONSO
           MOVE SPACES TO LIN01O
           MOVE SPACES TO LIN02O
           MOVE SPACES TO LIN03O
           MOVE SPACES TO LIN04O
           MOVE SPACES TO LIN05O
           MOVE SPACES TO LIN06O
           MOVE SPACES TO LIN07O
           MOVE SPACES TO LIN08O
           MOVE SPACES TO LIN09O
           MOVE SPACES TO LIN10O.

      *--------------------------------------------------------------
      *   ARMAR LOS 4 PATRONES LIKE A PARTIR DE LOS CRITERIOS
      *--------------------------------------------------------------
       ARMAR-PATRONES-BUSQUEDA.
           MOVE SPACES TO WS-VALOR-BUSQUEDA
           MOVE WS-BUS-CODIGO TO WS-VALOR-BUSQUEDA
           PERFORM ARMAR-UN-PATRON
           MOVE WS-PATRON-LEN  TO LK-COD-LEN
           MOVE WS-PATRON-LIKE TO LK-COD-TXT

           MOVE SPACES TO WS-VALOR-BUSQUEDA
           MOVE WS-BUS-TITULO TO WS-VALOR-BUSQUEDA
           PERFORM ARMAR-UN-PATRON
           MOVE WS-PATRON-LEN  TO LK-TIT-LEN
           MOVE WS-PATRON-LIKE TO LK-TIT-TXT

           MOVE SPACES TO WS-VALOR-BUSQUEDA
           MOVE WS-BUS-AUTOR  TO WS-VALOR-BUSQUEDA
           PERFORM ARMAR-UN-PATRON
           MOVE WS-PATRON-LEN  TO LK-AUT-LEN
           MOVE WS-PATRON-LIKE TO LK-AUT-TXT

           MOVE SPACES TO WS-VALOR-BUSQUEDA
           MOVE WS-BUS-CATEG  TO WS-VALOR-BUSQUEDA
           PERFORM ARMAR-UN-PATRON
           MOVE WS-PATRON-LEN  TO LK-CAT-LEN
           MOVE WS-PATRON-LIKE TO LK-CAT-TXT.

      *--------------------------------------------------------------
      *   ARMAR UN PATRON '%VALOR%' (O '%' SI VIENE VACIO)
      *--------------------------------------------------------------
       ARMAR-UN-PATRON.
           MOVE SPACES TO WS-PATRON-LIKE
           MOVE 0 TO WS-LEN-VALOR
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 60
               IF WS-VALOR-BUSQUEDA(WS-I:1) NOT = SPACE
                  AND WS-VALOR-BUSQUEDA(WS-I:1) NOT = LOW-VALUE
                   MOVE WS-I TO WS-LEN-VALOR
               END-IF
           END-PERFORM

           IF WS-LEN-VALOR = 0
               MOVE '%' TO WS-PATRON-LIKE
               MOVE 1 TO WS-PATRON-LEN
           ELSE
               STRING '%' DELIMITED BY SIZE
                      WS-VALOR-BUSQUEDA(1:WS-LEN-VALOR)
                          DELIMITED BY SIZE
                      '%' DELIMITED BY SIZE
                   INTO WS-PATRON-LIKE
               END-STRING
               COMPUTE WS-PATRON-LEN = WS-LEN-VALOR + 2
           END-IF.

      *--------------------------------------------------------------
      *   CONTAR TOTAL DE RESULTADOS (PARA CALCULAR PAGINAS)
      *--------------------------------------------------------------
       CONTAR-RESULTADOS.
           MOVE 0 TO DCL-TOTAL-RESULTADOS
           EXEC SQL
               SELECT COUNT(*)
                 INTO :DCL-TOTAL-RESULTADOS
                 FROM KC03B1D.LIBROS
                WHERE ESTADO = :HV-EST-ACTIVO
                  AND UPPER(COD_LIBRO) LIKE :DCL-LIKE-CODIGO
                  AND UPPER(TITULO)    LIKE :DCL-LIKE-TITULO
                  AND UPPER(AUTOR)     LIKE :DCL-LIKE-AUTOR
                  AND UPPER(CATEGORIA) LIKE :DCL-LIKE-CATEG
           END-EXEC

           IF SQLCODE NOT = 0
               MOVE 0 TO DCL-TOTAL-RESULTADOS
               MOVE 'ERROR DB2 AL CONTAR' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO LIN01O
      *        ROLLBACK EXPLICITO: SIN ESTO, SI DB2 MARCO LA UOW
      *        PARA BACKOUT (EJ -911), EL RETURN ABENDA CON ASP3
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           END-IF.

      *--------------------------------------------------------------
      *   AJUSTAR LA PAGINA ACTUAL A UN RANGO VALIDO
      *--------------------------------------------------------------
       AJUSTAR-PAGINA.
           IF DCL-PAGINA-ACTUAL < 1
               MOVE 1 TO DCL-PAGINA-ACTUAL
           END-IF
           IF DCL-PAGINA-ACTUAL > WS-MAX-PAGINAS
               MOVE WS-MAX-PAGINAS TO DCL-PAGINA-ACTUAL
           END-IF.

      *--------------------------------------------------------------
      *   ABRIR CURSOR, SALTAR HASTA LA PAGINA Y LEER 10 FILAS
      *--------------------------------------------------------------
       LISTAR-PAGINA.
           EXEC SQL
               DECLARE C_CONS CURSOR FOR
                   SELECT COD_LIBRO,
                          TITULO,
                          AUTOR,
                          COALESCE(ANIO_PUBLICACION, 0),
                          COALESCE(STOCK_DISPONIBLE, 0),
                          COALESCE(UBICACION, :HV-UBIC-VACIA)
                     FROM KC03B1D.LIBROS
                    WHERE ESTADO = :HV-EST-ACTIVO
                      AND UPPER(COD_LIBRO) LIKE :DCL-LIKE-CODIGO
                      AND UPPER(TITULO)    LIKE :DCL-LIKE-TITULO
                      AND UPPER(AUTOR)     LIKE :DCL-LIKE-AUTOR
                      AND UPPER(CATEGORIA) LIKE :DCL-LIKE-CATEG
                    ORDER BY COD_LIBRO
           END-EXEC

           EXEC SQL OPEN C_CONS END-EXEC
           IF SQLCODE NOT = 0
               MOVE 'ERROR DB2 AL ABRIR CURSOR' TO WS-MERR-TEXTO
               MOVE SQLCODE TO WS-MERR-SQLCODE
               MOVE WS-MSG-ERROR TO LIN01O
               EXEC CICS SYNCPOINT ROLLBACK END-EXEC
           ELSE
      *        SALTAR LAS FILAS DE LAS PAGINAS ANTERIORES
               COMPUTE WS-SKIP = (DCL-PAGINA-ACTUAL - 1) * 10
               PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-SKIP
                   EXEC SQL
                       FETCH C_CONS
                         INTO :DCL-CONS-CODIGO,
                              :DCL-CONS-TITULO,
                              :DCL-CONS-AUTOR,
                              :DCL-CONS-ANIO,
                              :DCL-CONS-STOCK-DISPONIBLE,
                              :DCL-CONS-UBICACION
                   END-EXEC
               END-PERFORM

      *        LEER LAS 10 FILAS DE LA PAGINA ACTUAL
               MOVE 0 TO WS-FILAS-PAGINA
               PERFORM VARYING WS-LINEA FROM 1 BY 1
                       UNTIL WS-LINEA > 10
                   EXEC SQL
                       FETCH C_CONS
                         INTO :DCL-CONS-CODIGO,
                              :DCL-CONS-TITULO,
                              :DCL-CONS-AUTOR,
                              :DCL-CONS-ANIO,
                              :DCL-CONS-STOCK-DISPONIBLE,
                              :DCL-CONS-UBICACION
                   END-EXEC
                   IF SQLCODE = 0
                       ADD 1 TO WS-FILAS-PAGINA
                       PERFORM FORMATEAR-Y-MOVER-LINEA
                   ELSE
                       IF SQLCODE NOT = 100
                           MOVE 'ERROR DB2 EN FETCH' TO WS-MERR-TEXTO
                           MOVE SQLCODE TO WS-MERR-SQLCODE
                           MOVE WS-MSG-ERROR TO LIN01O
                           EXEC CICS SYNCPOINT ROLLBACK END-EXEC
                       END-IF
                       MOVE 11 TO WS-LINEA
                   END-IF
               END-PERFORM

               EXEC SQL CLOSE C_CONS END-EXEC
           END-IF.

      *--------------------------------------------------------------
      *   FORMATEAR LA FILA Y MOVERLA AL RENGLON QUE CORRESPONDE
      *--------------------------------------------------------------
       FORMATEAR-Y-MOVER-LINEA.
           MOVE DCL-CONS-CODIGO           TO WL-CODIGO
           MOVE DCL-CONS-TITULO           TO WL-TITULO
           MOVE DCL-CONS-AUTOR            TO WL-AUTOR
           MOVE DCL-CONS-ANIO             TO WL-ANIO
           MOVE DCL-CONS-STOCK-DISPONIBLE TO WL-STOCK
           MOVE DCL-CONS-UBICACION        TO WL-UBIC

           EVALUATE WS-LINEA
               WHEN 1  MOVE WS-LINEA-LIBRO TO LIN01O
               WHEN 2  MOVE WS-LINEA-LIBRO TO LIN02O
               WHEN 3  MOVE WS-LINEA-LIBRO TO LIN03O
               WHEN 4  MOVE WS-LINEA-LIBRO TO LIN04O
               WHEN 5  MOVE WS-LINEA-LIBRO TO LIN05O
               WHEN 6  MOVE WS-LINEA-LIBRO TO LIN06O
               WHEN 7  MOVE WS-LINEA-LIBRO TO LIN07O
               WHEN 8  MOVE WS-LINEA-LIBRO TO LIN08O
               WHEN 9  MOVE WS-LINEA-LIBRO TO LIN09O
               WHEN 10 MOVE WS-LINEA-LIBRO TO LIN10O
           END-EVALUATE.

      *--------------------------------------------------------------
      *   ARMAR LA LINEA DE ESTADO (PAGINA X DE Y - TOTAL N)
      *--------------------------------------------------------------
       ARMAR-MSG-ESTADO.
           MOVE DCL-PAGINA-ACTUAL  TO WS-ME-PAG
           MOVE WS-MAX-PAGINAS     TO WS-ME-MAX
           MOVE DCL-TOTAL-RESULTADOS TO WS-ME-TOT
           MOVE WS-MSG-ESTADO      TO MSGSTATO.

      *--------------------------------------------------------------
      *   ENVIAR MAPA - PRIMERA VEZ (CON ERASE)
      *--------------------------------------------------------------
       ENVIAR-MAPA-INICIAL.
           MOVE -1 TO CODIGOL
           EXEC CICS SEND MAP('CONS')
                MAPSET('CONMAP4')
                FROM(CONSO)
                ERASE
                CURSOR
                RESP(WS-RESP)
           END-EXEC.

      *--------------------------------------------------------------
      *   ENVIAR MAPA - ACTUALIZAR DATOS (SIN ERASE)
      *--------------------------------------------------------------
       ENVIAR-MAPA-CON-DATOS.
           MOVE -1 TO CODIGOL
           EXEC CICS SEND MAP('CONS')
                MAPSET('CONMAP4')
                FROM(CONSO)
                CURSOR
                RESP(WS-RESP)
           END-EXEC.

      *--------------------------------------------------------------
      *   VOLVER AL MENU PRINCIPAL
      *--------------------------------------------------------------
       VOLVER-AL-MENU.
           EXEC CICS XCTL
                PROGRAM('BIBMEN4')
           END-EXEC.
