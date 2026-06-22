BIBPRES DFHMSD TYPE=&SYSPARM,MODE=INOUT,LANG=COBOL,CTRL=FREEKB,        X
               TIOAPFX=YES
PRES    DFHMDI SIZE=(24,80),LINE=1,COLUMN=1
         DFHMDF POS=(01,02),LENGTH=38,                                 X
               ATTRB=(BRT,PROT),                                       X
               INITIAL='SISTEMA BIBLIOTECA - PRESTAMOS'
         DFHMDF POS=(03,01),LENGTH=79,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='---------------------------------------------------------------'
         DFHMDF POS=(04,02),LENGTH=16,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='OPERACION (P/D):'
TRATIPO DFHMDF POS=(04,20),LENGTH=01,                                  X
               ATTRB=(NORM,UNPROT,IC,FSET),                            X
               INITIAL=' '
         DFHMDF POS=(04,22),LENGTH=01,ATTRB=(PROT)
         DFHMDF POS=(06,02),LENGTH=14,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='COD. USUARIO:'
USUCOD  DFHMDF POS=(06,20),LENGTH=10,                                  X
               ATTRB=(NORM,UNPROT,FSET),                               X
               INITIAL='          '
         DFHMDF POS=(06,31),LENGTH=01,ATTRB=(PROT)
USUNOM  DFHMDF POS=(07,20),LENGTH=40,ATTRB=(NORM,PROT),INITIAL=' '
TIPUSU  DFHMDF POS=(07,62),LENGTH=01,ATTRB=(BRT,PROT),INITIAL=' '
         DFHMDF POS=(09,02),LENGTH=14,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='COD. LIBRO:'
LIBCOD  DFHMDF POS=(09,20),LENGTH=10,                                  X
               ATTRB=(NORM,UNPROT,FSET),                               X
               INITIAL='          '
         DFHMDF POS=(09,31),LENGTH=01,ATTRB=(PROT)
LIBTIT  DFHMDF POS=(10,20),LENGTH=45,ATTRB=(NORM,PROT),INITIAL=' '
         DFHMDF POS=(11,02),LENGTH=16,ATTRB=(NORM,PROT),INITIAL='STOCK DISPONIBLE'
STOCK   DFHMDF POS=(11,20),LENGTH=03,ATTRB=(BRT,PROT),INITIAL='000'
         DFHMDF POS=(13,02),LENGTH=12,ATTRB=(NORM,PROT),INITIAL='PRESTAMO:'
NUMPRE  DFHMDF POS=(13,20),LENGTH=09,ATTRB=(BRT,PROT),INITIAL='000000000'
         DFHMDF POS=(14,02),LENGTH=12,ATTRB=(NORM,PROT),INITIAL='FECHA:'
FECPRE  DFHMDF POS=(14,20),LENGTH=10,ATTRB=(NORM,PROT),INITIAL=' '
         DFHMDF POS=(15,02),LENGTH=12,ATTRB=(NORM,PROT),INITIAL='F. LIMITE:'
FECLIM  DFHMDF POS=(15,20),LENGTH=10,ATTRB=(NORM,PROT),INITIAL=' '
         DFHMDF POS=(16,02),LENGTH=12,ATTRB=(NORM,PROT),INITIAL='MULTA:'
MULTA   DFHMDF POS=(16,20),LENGTH=08,ATTRB=(BRT,PROT),INITIAL='00000.00'
         DFHMDF POS=(21,02),LENGTH=57,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='ENTER=CONFIRMAR  PF3=MENU  PF12=SALIR  CLEAR=LIMPIAR'
MSG      DFHMDF POS=(24,01),LENGTH=79,ATTRB=(BRT,PROT),INITIAL=' '
         DFHMSD TYPE=FINAL
         END
