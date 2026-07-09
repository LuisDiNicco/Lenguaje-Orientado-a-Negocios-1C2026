       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIBMEN4.
      *
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COMMAREA.
           05 CA-PRIMERA-VEZ      PIC X VALUE 'S'.
           05 CA-ESTADO           PIC X VALUE ' '.
           05 FILLER              PIC X(78).
      *
       01  WS-CONSTANTES.
           05 WS-COMMAREA-LEN     PIC S9(4) COMP VALUE 80.
      *
       01  WS-RESP                PIC S9(8) COMP VALUE ZERO.
       01  WS-MENSAJE             PIC X(79) VALUE SPACES.
      *
       COPY DFHAID.
       COPY MENMAP4.
      *
       LINKAGE SECTION.
       01  DFHCOMMAREA            PIC X(80).
      *
       PROCEDURE DIVISION.
      *
       MAIN-PROGRAM.
           IF EIBCALEN > ZERO
               MOVE DFHCOMMAREA TO WS-COMMAREA
           END-IF.
      *
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   PERFORM PRIMERA-VEZ
               WHEN EIBAID = DFHPF3
                   PERFORM SALIR
               WHEN EIBAID = DFHPF12
                   PERFORM SALIR
               WHEN OTHER
                   PERFORM PROCESAR-MENU
           END-EVALUATE.
      *
       PRIMERA-VEZ.
           MOVE 'N' TO CA-PRIMERA-VEZ.
           MOVE 'BIENVENIDO AL SISTEMA DE BIBLIOTECA'
             TO WS-MENSAJE.
           PERFORM AVISAR-Y-SEGUIR.
      *
       PROCESAR-MENU.
           EXEC CICS RECEIVE MAP('MENU')
               MAPSET('MENMAP4')
               INTO(MENUI)
               RESP(WS-RESP)
           END-EXEC.
      *
           IF WS-RESP = DFHRESP(MAPFAIL)
               MOVE 'INGRESE UNA OPCION (1, 2 O 3)' TO WS-MENSAJE
               PERFORM AVISAR-Y-SEGUIR
           END-IF.
           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE 'ERROR AL LEER LA PANTALLA' TO WS-MENSAJE
               PERFORM AVISAR-Y-SEGUIR
           END-IF.
      *
           EVALUATE OPCIONI
               WHEN '1'
                   PERFORM LLAMAR-CONSULTAS
               WHEN '2'
                   PERFORM LLAMAR-PRESTAMOS
               WHEN '3'
                   PERFORM SALIR
               WHEN OTHER
                   MOVE 'OPCION NO VALIDA' TO WS-MENSAJE
                   PERFORM AVISAR-Y-SEGUIR
           END-EVALUATE.
      *
       LLAMAR-CONSULTAS.
           EXEC CICS XCTL PROGRAM('BIBCON4')
               COMMAREA(WS-COMMAREA)
               LENGTH(WS-COMMAREA-LEN)
               RESP(WS-RESP)
           END-EXEC.
           MOVE 'CONSULTAS: NO DISPONIBLE TODAVIA' TO WS-MENSAJE.
           PERFORM AVISAR-Y-SEGUIR.
      *
       LLAMAR-PRESTAMOS.
           EXEC CICS XCTL PROGRAM('BIBPRE4')
               COMMAREA(WS-COMMAREA)
               LENGTH(WS-COMMAREA-LEN)
               RESP(WS-RESP)
           END-EXEC.
           MOVE 'PRESTAMOS: NO DISPONIBLE TODAVIA' TO WS-MENSAJE.
           PERFORM AVISAR-Y-SEGUIR.
      *
       AVISAR-Y-SEGUIR.
           MOVE LOW-VALUES TO MENUO.
           MOVE '04' TO GRPNUMO.
           MOVE WS-MENSAJE TO MENSAJEO.
           MOVE -1 TO OPCIONL.
           PERFORM ENVIAR-MAPA.
           PERFORM RETORNAR.
      *
       ENVIAR-MAPA.
           EXEC CICS SEND MAP('MENU')
               MAPSET('MENMAP4')
               FROM(MENUO)
               ERASE
               CURSOR
           END-EXEC.
      *
       RETORNAR.
           EXEC CICS RETURN TRANSID('MEN4')
               COMMAREA(WS-COMMAREA)
               LENGTH(WS-COMMAREA-LEN)
           END-EXEC.
      *
       SALIR.
           MOVE 'SESION FINALIZADA - GRUPO 4 - UNLAM' TO WS-MENSAJE.
           EXEC CICS SEND TEXT
               FROM(WS-MENSAJE)
               ERASE
               FREEKB
           END-EXEC.
           EXEC CICS RETURN
           END-EXEC.
