BIBMENU DFHMSD TYPE=&SYSPARM,MODE=INOUT,LANG=COBOL,CTRL=FREEKB,        X
               TIOAPFX=YES
MENU    DFHMDI SIZE=(24,80),LINE=1,COLUMN=1
         DFHMDF POS=(01,02),LENGTH=43,                                 X
               ATTRB=(BRT,PROT),                                       X
               INITIAL='SISTEMA DE BIBLIOTECA - U.N. LA MATANZA'
         DFHMDF POS=(01,60),LENGTH=07,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='GRUPO: '
GRPNUM   DFHMDF POS=(01,68),LENGTH=02,                                 X
               ATTRB=(BRT,PROT),                                       X
               INITIAL='04'
         DFHMDF POS=(03,01),LENGTH=79,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='---------------------------------------------------------------'
         DFHMDF POS=(05,28),LENGTH=16,                                 X
               ATTRB=(BRT,PROT),                                       X
               INITIAL='MENU PRINCIPAL'
         DFHMDF POS=(08,15),LENGTH=35,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='1 - CONSULTA DE LIBROS'
         DFHMDF POS=(09,15),LENGTH=35,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='2 - MANTENIMIENTO DE USUARIOS'
         DFHMDF POS=(10,15),LENGTH=35,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='3 - PRESTAMOS Y DEVOLUCIONES'
         DFHMDF POS=(11,15),LENGTH=35,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='4 - REPORTES'
         DFHMDF POS=(12,15),LENGTH=35,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='X - SALIR'
         DFHMDF POS=(20,02),LENGTH=15,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='INGRESE OPCION:'
OPCION   DFHMDF POS=(20,19),LENGTH=01,                                 X
               ATTRB=(NORM,UNPROT,IC,FSET),                            X
               INITIAL=' '
         DFHMDF POS=(20,21),LENGTH=01,ATTRB=(PROT)
         DFHMDF POS=(22,02),LENGTH=60,                                 X
               ATTRB=(NORM,PROT),                                      X
               INITIAL='ENTER=ACEPTAR  PF3=SALIR  PF12=SALIR  CLEAR=LIMPIAR'
MENSAJE  DFHMDF POS=(24,01),LENGTH=79,                                 X
               ATTRB=(BRT,PROT),                                       X
               INITIAL=' '
         DFHMSD TYPE=FINAL
         END
