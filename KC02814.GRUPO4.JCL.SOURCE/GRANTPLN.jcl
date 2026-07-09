//GRANTPLN JOB (UNLAM),'GRANT PLAN CICS',CLASS=A,MSGCLASS=H,
//         NOTIFY=&SYSUID
//*==============================================================*
//* GRANT DE EJECUCION DEL PLAN CURSOG04 AL RESTO DEL GRUPO      *
//* >>> LO CORRE EL OWNER (KC03B1D) <<<                          *
//* Motivo (2026-07-08): SYSPLANAUTH mostraba que SOLO el owner  *
//* tenia EXECUTE sobre el plan -> las transacciones CICS con    *
//* authid KC03B1E daban SQLCODE -922.                           *
//*==============================================================*
//STEP1    EXEC PGM=IKJEFT01,REGION=0M
//STEPLIB  DD DSN=DSND10.SDSNLOAD,DISP=SHR
//         DD DSN=DSND10.DBDG.SDSNEXIT,DISP=SHR
//         DD DSN=DSND10.DBDG.RUNLIB.LOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  GRANT EXECUTE
     ON PLAN CURSOG04
     TO KC03G23, KC03G1C, KC03B1E;

  GRANT BIND
     ON PLAN CURSOG04
     TO KC03G23, KC03G1C, KC03B1E;
/*
//SYSTSIN  DD *
  DSN SYSTEM(DBDG)
  RUN PROGRAM(DSNTEP2) PLAN(DSNTEP13)
  END
/*
