//COMPCDB2 JOB (UNLAM),'COMPILAR CICS DB2',CLASS=A,MSGCLASS=H,
//         NOTIFY=&SYSUID
//*==============================================================*
//* COMPILAR PROGRAMA CICS *CON* DB2 (ej: BIBCON4 / BIBPRE4)     *
//*                                                              *
//* Usa el PROC oficial DFHYITVL (COBOL LE) con 3 agregados:     *
//*  1. PARM.COB con la opcion SQL -> el coprocesador DB2 del    *
//*     compilador procesa los EXEC SQL y genera el DBRM.        *
//*  2. COB.DBRMLIB -> donde queda el DBRM (para el BINDPKG).    *
//*  3. LKED incluye DSNCLI (attach CICS-DB2) ademas del stub    *
//*     DFHEILID que ya mete el proc.                            *
//*                                                              *
//* NOTA: DFHYITDL NO sirve (es el proc de C, no COBOL+DB2).     *
//*                                                              *
//* DESPUES DE COMPILAR: correr BINDPKG (bind del package).      *
//* MODIFICAR SET PROG= y correr 1 vez por programa.             *
//*==============================================================*
//SET1     SET PROG=BIBPRE4
//*
//         JCLLIB ORDER=(DFH610.CICS.ADFHPROC)
//*
//CICSLE   EXEC DFHYITVL,
//         INDEX='DFH610.CICS',
//         AD370HLQ='IGY640',
//         LE370HLQ='CEE',
//         PROGLIB='KC02814.GRUPO4.LOAD.LIBRARY',
//         DSCTLIB='KC02814.GRUPO4.COBOL.COPYLIB',
//         PARM.COB='NODYNAM,OBJECT,RENT,APOST,MAP,XREF,SQL'
//TRN.SYSIN    DD DSN=KC02814.GRUPO4.COBOL.SOURCE(&PROG),DISP=SHR
//COB.STEPLIB  DD DSN=IGY640.SIGYCOMP,DISP=SHR
//             DD DSN=DSND10.SDSNLOAD,DISP=SHR
//             DD DSN=DSND10.DBDG.SDSNEXIT,DISP=SHR
//COB.DBRMLIB  DD DSN=KC02814.GRUPO4.DBRM(&PROG),DISP=SHR
//LKED.SYSLMOD DD DSN=KC02814.GRUPO4.LOAD.LIBRARY(&PROG),DISP=SHR
//LKED.SYSIN   DD *
  INCLUDE SYSLIB(DSNCLI)
/*
