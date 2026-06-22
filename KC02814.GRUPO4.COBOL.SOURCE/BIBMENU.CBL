       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIBMENU.
       AUTHOR. GRUPO 4.
       DATE-WRITTEN. 22/06/2026.
      *****************************************************************
      * PROGRAMA: BIBMENU - MENU PRINCIPAL CICS                       *
      * DESCRIPCION: MENU PSEUDOCONVERSACIONAL DEL SISTEMA            *
      *   - PRIMER INGRESO: MUESTRA EL MAPA MENU                      *
      *   - ENTER: LEE OPCION Y NAVEGA                                *
      *   - PF3/PF12/X: FINALIZA                                      *
      *   - CLEAR: REDIBUJA EL MENU                                   *
      *                                                               *
      * TRANSACCION ESPERADA: MENU                                    *
      * MAPSET: BIBMENU                                               *
      * MAPA: MENU                                                    *
      *****************************************************************

       DATA DIVISION.

       WORKING-STORAGE SECTION.
       COPY DFHAID.
       COPY BIBMENU.

       01  WS-VARIABLES.
           05 WS-RESP                 PIC S9(8) COMP VALUE 0.
           05 WS-MSG-SALIDA           PIC X(60)
              VALUE 'SALIENDO DEL SISTEMA DE BIBLIOTECA'.

      *
      * AREA QUE VIAJA ENTRE INTERACCIONES. EN CICS EL WORKING-STORAGE
      * SE REINICIA EN CADA EJECUCION, POR ESO EL ESTADO PERSISTE ACA.
      *
       01  WS-COMMAREA.
           05 CA-PRIMERA-VEZ          PIC X VALUE 'S'.
              88 CA-ES-PRIMERA-VEZ    VALUE 'S'.
              88 CA-NO-PRIMERA-VEZ    VALUE 'N'.
           05 CA-ESTADO               PIC X VALUE 'M'.
           05 CA-ULTIMA-OPCION        PIC X VALUE SPACE.
           05 FILLER                  PIC X(77) VALUE SPACES.

       LINKAGE SECTION.
       01  DFHCOMMAREA                PIC X(80).

       PROCEDURE DIVISION.

       MAIN-LOGIC.
           IF EIBCALEN > ZERO
               MOVE DFHCOMMAREA TO WS-COMMAREA
           ELSE
               MOVE 'S' TO CA-PRIMERA-VEZ
               MOVE 'M' TO CA-ESTADO
               MOVE SPACE TO CA-ULTIMA-OPCION
           END-IF

           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                    PERFORM MOSTRAR-PRIMERA-VEZ
               WHEN EIBAID = DFHCLEAR
                    PERFORM MOSTRAR-PRIMERA-VEZ
               WHEN EIBAID = DFHPF3
                    PERFORM SALIR-SISTEMA
               WHEN EIBAID = DFHPF12
                    PERFORM SALIR-SISTEMA
               WHEN EIBAID = DFHENTER
                    PERFORM PROCESAR-MENU
               WHEN OTHER
                    MOVE LOW-VALUES TO MENUO
                    MOVE '04' TO GRPNUMO
                    MOVE 'TECLA NO VALIDA - USE ENTER, PF3 O PF12'
                         TO MENSAJEO
                    PERFORM ENVIAR-MENU
           END-EVALUATE

           PERFORM RETORNAR-MENU.

      *--------------------------------------------------------------
      *   PRIMER INGRESO / CLEAR
      *--------------------------------------------------------------
       MOSTRAR-PRIMERA-VEZ.
           MOVE LOW-VALUES TO MENUO
           MOVE '04' TO GRPNUMO
           MOVE 'SELECCIONE UNA OPCION Y PRESIONE ENTER' TO MENSAJEO
           MOVE 'N' TO CA-PRIMERA-VEZ
           MOVE 'M' TO CA-ESTADO
           MOVE SPACE TO CA-ULTIMA-OPCION
           PERFORM ENVIAR-MENU.

      *--------------------------------------------------------------
      *   LEER OPCION Y NAVEGAR
      *--------------------------------------------------------------
       PROCESAR-MENU.
           EXEC CICS RECEIVE MAP('MENU')
                MAPSET('BIBMENU')
                INTO(MENUI)
                RESP(WS-RESP)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE LOW-VALUES TO MENUO
               MOVE '04' TO GRPNUMO
               MOVE 'NO SE RECIBIERON DATOS DEL MENU' TO MENSAJEO
               PERFORM ENVIAR-MENU
               EXIT PARAGRAPH
           END-IF

           MOVE OPCIONI TO CA-ULTIMA-OPCION

           EVALUATE OPCIONI
               WHEN '1'
                    EXEC CICS XCTL
                         PROGRAM('BIBCONS')
                         COMMAREA(WS-COMMAREA)
                         LENGTH(LENGTH OF WS-COMMAREA)
                    END-EXEC
               WHEN '2'
                    MOVE LOW-VALUES TO MENUO
                    MOVE '04' TO GRPNUMO
                    MOVE 'USUARIOS SE PROCESA POR BATCH: USUMANT'
                         TO MENSAJEO
                    PERFORM ENVIAR-MENU
               WHEN '3'
                    EXEC CICS XCTL
                         PROGRAM('BIBPRES')
                         COMMAREA(WS-COMMAREA)
                         LENGTH(LENGTH OF WS-COMMAREA)
                    END-EXEC
               WHEN '4'
                    MOVE LOW-VALUES TO MENUO
                    MOVE '04' TO GRPNUMO
                    MOVE 'REPORTES SE PROCESA POR BATCH: REPORTES'
                         TO MENSAJEO
                    PERFORM ENVIAR-MENU
               WHEN 'X'
                    PERFORM SALIR-SISTEMA
               WHEN 'x'
                    PERFORM SALIR-SISTEMA
               WHEN OTHER
                    MOVE LOW-VALUES TO MENUO
                    MOVE '04' TO GRPNUMO
                    MOVE 'OPCION INVALIDA. USE 1, 2, 3, 4 O X'
                         TO MENSAJEO
                    PERFORM ENVIAR-MENU
           END-EVALUATE.

      *--------------------------------------------------------------
      *   ENVIAR MAPA DEL MENU
      *--------------------------------------------------------------
       ENVIAR-MENU.
           EXEC CICS SEND MAP('MENU')
                MAPSET('BIBMENU')
                FROM(MENUO)
                ERASE
                CURSOR
                RESP(WS-RESP)
           END-EXEC.

      *--------------------------------------------------------------
      *   RETORNAR EN MODO PSEUDOCONVERSACIONAL
      *--------------------------------------------------------------
       RETORNAR-MENU.
           EXEC CICS RETURN
                TRANSID('MENU')
                COMMAREA(WS-COMMAREA)
                LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC.

      *--------------------------------------------------------------
      *   SALIR DEFINITIVAMENTE DE CICS
      *--------------------------------------------------------------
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
