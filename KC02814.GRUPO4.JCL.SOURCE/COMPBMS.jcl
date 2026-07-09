//COMPBMS  JOB (UNLAM),'COMPILAR MAPA BMS',CLASS=A,MSGCLASS=H,
//         NOTIFY=&SYSUID
//*==============================================================*
//* ENSAMBLAR MAPA BMS - GENERA LOAD MODULE Y COPYBOOK (DSECT)   *
//* Basado en el material de catedra (5---CICS_1, seccion 6.1).  *
//*                                                              *
//* MODIFICAR SET MAPA= CON EL NOMBRE DEL MAPA Y CORRER UNA VEZ  *
//* POR CADA MAPA:  MENUMAP , CONSMAP , PRESMAP                  *
//*                                                              *
//* GENERA, POR CADA MAPA:                                       *
//*   - COPYBOOK SIMBOLICO -> COBOL.COPYLIB(&MAPA)  (para COPY)  *
//*     SIN ESTO LOS PROGRAMAS COBOL NO COMPILAN.                *
//*   - MODULO FISICO      -> LOAD.LIBRARY(&MAPA)   (SEND MAP)   *
//*                                                              *
//* DFH610.CICS es el HLQ de CICS segun la catedra. Si el        *
//* Marista lo cambio, confirmarlo con el profe/admin.          *
//*==============================================================*
//SET1     SET MAPA=MENMAP4
//*
//         JCLLIB ORDER=(DFH610.CICS.ADFHPROC)
//*
//         EXEC DFHMAPS,
//         INDEX='DFH610.CICS',
//         MAPLIB='KC02814.GRUPO4.LOAD.LIBRARY',
//         DSCTLIB='KC02814.GRUPO4.COBOL.COPYLIB',
//         MAPNAME=&MAPA
//*
//COPY.SYSUT1     DD DSN=KC02814.GRUPO4.BMS.SOURCE(&MAPA),DISP=SHR
//LINKMAP.SYSLMOD DD DSN=KC02814.GRUPO4.LOAD.LIBRARY(&MAPA),DISP=SHR
