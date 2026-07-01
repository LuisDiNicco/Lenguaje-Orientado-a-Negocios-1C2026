       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIBMENU.
      *
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COMMAREA.
           05 CA-PRIMERA-VEZ      PIC X VALUE 'S'.
           05 CA-ESTADO           PIC X VALUE ' '.
           05 FILLER              PIC X(78).
      *
       01  WS-CONSTANTES.
           05 WS-MAPSET           PIC X(8) VALUE 'MENU'.
           05 WS-MAPA             PIC X(8) VALUE 'MENU'.
           05 WS-COMMAREA-LEN     PIC S9(4) COMP VALUE 80.
      *
       COPY DFHAID.
       COPY BIBMENU.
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
           MOVE LOW-VALUES TO MENUO.
           MOVE 'BIENVENIDO AL SISTEMA DE BIBLIOTECA'
             TO MENSAJEO.
           PERFORM ENVIAR-MAPA.
           PERFORM RETORNAR.
      *
       PROCESAR-MENU.
           EXEC CICS RECEIVE MAP('MENU')
               MAPSET('BIBMENU')
               INTO(MENUI)
           END-EXEC.
      *
           EVALUATE OPCIONI
               WHEN '1'
                   EXEC CICS XCTL PROGRAM('BIBCONS')
                       COMMAREA(WS-COMMAREA)
                       LENGTH(WS-COMMAREA-LEN)
                   END-EXEC
               WHEN '2'
                   EXEC CICS XCTL PROGRAM('BIBPRES')
                       COMMAREA(WS-COMMAREA)
                       LENGTH(WS-COMMAREA-LEN)
                   END-EXEC
               WHEN '3'
                   PERFORM SALIR
               WHEN OTHER
                   MOVE 'OPCION NO VALIDA' TO MENSAJEO
                   PERFORM ENVIAR-MAPA
                   PERFORM RETORNAR
           END-EVALUATE.
      *
       ENVIAR-MAPA.
           EXEC CICS SEND MAP('MENU')
               MAPSET('BIBMENU')
               FROM(MENUO)
               ERASE
               CURSOR
           END-EXEC.
      *
       RETORNAR.
           EXEC CICS RETURN TRANSID('MENU')
               COMMAREA(WS-COMMAREA)
               LENGTH(WS-COMMAREA-LEN)
           END-EXEC.
      *
       SALIR.
           EXEC CICS RETURN
           END-EXEC.
