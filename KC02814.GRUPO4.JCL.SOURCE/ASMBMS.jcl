//ASMBMS   JOB (UNLAM),'ASM BMS',CLASS=A,MSGCLASS=H,
//         NOTIFY=&SYSUID
//*==============================================================*
//* JCL: ASMBMS - ENSAMBLA EL MAPA BMS CON LA PROC DFHMAPS       *
//* USA LOS PARAMETROS SIMBOLICOS DE LA PROC:                    *
//*   INDEX   = HLQ DE CICS (PARA SDFHMAC)                       *
//*   MAPLIB  = DESTINO DEL MAPA FISICO (LOAD MODULE)            *
//*   DSCTLIB = DESTINO DEL MAPA SIMBOLICO (COPYBOOK / DSECT)    *
//*   MAPNAME = NOMBRE DEL MAPSET                                *
//* SOLO SE OVERRIDEA  COPY.SYSUT1  (LA FUENTE DEL MAPA).        *
//*                                                              *
//* GENERA:                                                      *
//*   - SIMBOLICO -> KC02814.GRUPO4.COBOL.COPYLIB(BIBCONS)       *
//*   - FISICO    -> KC02814.GRUPO4.LOAD.LIBRARY(BIBCONS)        *
//* SIRVE PARA BIBMENU/BIBCONS/BIBPRES CAMBIANDO  SET MAPA=      *
//*==============================================================*
//         SET CICSHLQ=DFH610.CICS
//         SET MAPA=BIBCONS
//         SET HLQ=KC02814.GRUPO4
//*
//         JCLLIB ORDER=(&CICSHLQ..SDFHPROC)
//*
//MAPGEN  EXEC DFHMAPS,MAPNAME=&MAPA,
//             INDEX=&CICSHLQ,
//             MAPLIB=&HLQ..LOAD.LIBRARY,
//             DSCTLIB=&HLQ..COBOL.COPYLIB
//COPY.SYSUT1 DD DSN=&HLQ..BMS.SOURCE(&MAPA),DISP=SHR
//
