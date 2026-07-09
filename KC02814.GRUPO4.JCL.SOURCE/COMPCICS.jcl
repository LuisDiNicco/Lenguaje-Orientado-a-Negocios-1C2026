//COMPCICS JOB (UNLAM),'COMPILAR CICS LE',CLASS=A,MSGCLASS=H,
//         NOTIFY=&SYSUID
//*==============================================================*
//* COMPILAR PROGRAMA CICS *SIN* DB2  (ej: BIBMENU)             *
//*                                                              *
//* Usa el PROC OFICIAL de CICS para COBOL LE: DFHYITVL          *
//*   TRN (DFHECP1$ traduce EXEC CICS) -> COB (IGYCRCTL) ->      *
//*   COPYLINK (mete el stub DFHEILID) -> LKED.                  *
//*                                                              *
//* IMPORTANTE: el stub DFHEILID va PRIMERO en el link; es lo    *
//* que hace que CICS reconozca el nivel del compilador. Sin eso *
//* da abend APCW (que es lo que pasaba armandolo con IGYWCL).   *
//*                                                              *
//* Para programas CON DB2 (BIBCONS / BIBPRES) usar DFHYITDL.    *
//*                                                              *
//* MODIFICAR SET PROG= y correr 1 vez por programa sin DB2.     *
//*==============================================================*
//SET1     SET PROG=BIBMEN4
//*
//         JCLLIB ORDER=(DFH610.CICS.ADFHPROC)
//*
//CICSLE   EXEC DFHYITVL,
//         INDEX='DFH610.CICS',
//         AD370HLQ='IGY640',
//         LE370HLQ='CEE',
//         PROGLIB='KC02814.GRUPO4.LOAD.LIBRARY',
//         DSCTLIB='KC02814.GRUPO4.COBOL.COPYLIB'
//TRN.SYSIN    DD DSN=KC02814.GRUPO4.COBOL.SOURCE(&PROG),DISP=SHR
//LKED.SYSLMOD DD DSN=KC02814.GRUPO4.LOAD.LIBRARY(&PROG),DISP=SHR
//LKED.SYSIN   DD DUMMY
