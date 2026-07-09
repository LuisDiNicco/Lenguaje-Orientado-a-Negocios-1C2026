# HANDOFF — Puesta en marcha del CICS (Grupo 4, KC02814)

> Doc para retomar el trabajo (pensado para otro integrante usando Claude Code/Opus).
> Última actualización: 2026-07-08.

## Contexto en 30 segundos
TP de COBOL (UNLaM) sobre z/OS de Marist. La parte batch (CARGINI/USUMANT/PRESTAM/
REPORTES) está OK. El problema era el **CICS**: "no reconoce la transacción" y luego
abends. Se conecta con PCOMM (3270) y con **Zowe** (perfil zosmf ya configurado,
host `ZOS.KCTR.MARIST.EDU`, usuario TSO `KC03B1E`).

## Qué estaba mal (causas raíz encontradas)
1. **Repo local ≠ mainframe**: el menú estaba como `BIBMEN4`/`MEN4` en el host y
   `BIBMENU`/`MENU` en el repo; `BIBCONS` del host era un stub sin DB2; `BIBPRES`
   solo tenía el mapa. Basura en el host: `&PROG`, `BMENSET`, `ASMBMS`.
2. **Choque de nombres programa = mapset**: el programa y su mapset se llamaban
   igual (ej. `BIBMENU` programa **y** `BIBMENU` mapset) → como los dos son módulos
   en la MISMA `LOAD.LIBRARY`, uno pisaba al otro. Eso rompía todo.

## Decisiones tomadas
- Transacciones **genéricas** (las define el admin del Marista, no el alumno):
  `MENU`→BIBMENU, `CONS`→BIBCONS, `PRES`→BIBPRES.
- **Mapsets renombrados** para que NO choquen con los programas:

  | Trans | Programa (load) | Mapset (load) | Mapa | Copybook |
  |---|---|---|---|---|
  | MENU | BIBMENU | **MENUMAP** | MENU | MENUMAP |
  | CONS | BIBCONS | **CONSMAP** | CONS | CONSMAP |
  | PRES | BIBPRES | **PRESMAP** | PRES | PRESMAP |

## Entorno / datasets (confirmados en material de cátedra)
- COBOL 6.4: `IGY640.SIGYCOMP`
- CICS HLQ: `DFH610.CICS` (`.SDFHLOAD`, `.SDFHCOB`, `.ADFHPROC`)
- DB2 (subsistema DBDG): `DSND10.SDSNLOAD`, `DSND10.DBDG.SDSNEXIT`
- LE: `CEE.SCEELKED`

## Lo que YA se hizo
- **Backup completo** del host (fuente) en `C:\Users\LeonardoBarbaro\Desktop\BACKUP_MAINFRAME_20260708\` (ver `LEEME.txt` ahí).
- Repo reconciliado: BMS `MENUMAP/CONSMAP/PRESMAP`, programas `BIBMENU` y
  `BIBCONS` (versión completa con DB2) apuntando a los mapsets nuevos.
- Subidos al host y **compilados**:
  - `COMPBMS` (MAPA=MENUMAP) → RC=4 → `LOAD(MENUMAP)` + `COPYLIB(MENUMAP)`.
  - `COMPCICS` (PROG=BIBMENU) → compile RC=4 / link RC=0 → `LOAD(BIBMENU)` + `DBRM(BIBMENU)`.
  - Verificado: `BIBMENU` y `MENUMAP` son módulos SEPARADOS (choque resuelto).

## Estado actual  ← EMPEZAR ACÁ

### ✅ 2026-07-08 — EL MENÚ FUNCIONA (y es robusto)
`MEN4` muestra el menú en la región CICSTS61. Cadena completa operativa:
transacción `MEN4` → programa `BIBMEN4` → mapset `MENMAP4` → library `GRUPO4`
(RANKING 50). Lo que sigue: CONS y PRES (ver "Próximos pasos", usando la
nomenclatura única con sufijo 4 de más abajo).

Versión final de BIBMEN4 (JOB01833 CC 0000) con manejo de errores:
- `RECEIVE MAP` con `RESP()`: Enter sin opción (MAPFAIL, daba abend **AEI9**)
  ahora pide "INGRESE UNA OPCION".
- XCTL a **`BIBCON4`/`BIBPRE4`** (nombres nuevos) con `RESP()`: si no existen
  todavía muestra "NO DISPONIBLE TODAVIA" en vez de abend AEI0. Cuando se
  deployen con esos nombres, el menú los llama sin recompilar.
- Opción 3 / F3 / F12: `SEND TEXT` "SESION FINALIZADA" y RETURN limpio.

### CAUSA RAÍZ REAL (hallada 2026-07-08 mirando el JCL de la región STC06384)
El `DFHRPL` de la región CICS (de dónde carga los programas) es:
```
DFH610.CICS.SDFHLOAD / CEE.SCEECICS / SCEERUN2 / SCEERUN /
TSOECCC.CICSTS12.STUDENT.LOADLIB   <-- programas de alumnos
DSND10.SDSNLOAD
```
- **`KC02814.GRUPO4.LOAD.LIBRARY` NO está en el DFHRPL.** Todo lo que compilamos ahí,
  CICS nunca lo cargó. Hay que compilar en **`TSOECCC.CICSTS12.STUDENT.LOADLIB`**.
- Esa loadlib es **COMPARTIDA entre todos los grupos** (hay `G61MAP1`, `JSMAP..`, etc.,
  con prefijo único). → Los nombres deben ser **únicos por grupo**. Genérico `BIBMENU`
  chocaría con otros. El `BIBMEN4`/`MEN4` original del grupo era el enfoque correcto.
- El compile en sí YA quedó bien (proc oficial `DFHYITVL`, CC 0000); el módulo era
  correcto, solo estaba en la librería equivocada.

### SOLUCIÓN REAL (hallada con `CEMT INQUIRE LIBRARY`)
CICS carga vía **recursos LIBRARY dinámicos**: cada alumno registra el suyo con CEDA
(ej. `KC03CA5→KC03CA5.LOAD.LIBRARY` Ena, `KC03C8D→...` Ena, etc.). **NO había ninguna
LIBRARY para `KC02814.GRUPO4.LOAD.LIBRARY`** → por eso CICS nunca encontró nuestros
programas (que YA están bien compilados ahí: BIBMENU=7152 bytes, MENUMAP, BIBCONS).
- **Transid del grupo = `MEN4` → programa `BIBMENU`** (msg: "MEN4 cannot run because
  program BIBMENU is not available"). BIBMENU estaba DISABLED (sin librería que lo dé).
- El alumno TIENE autoridad CEDA (otros definieron LIBRARYs propias).

**FIX (en terminal CICS):**
```
CEDA DEFINE LIBRARY(GRUPO4) GROUP(GRUPO4)
   -> DSNAME01 = KC02814.GRUPO4.LOAD.LIBRARY ; RANKING = 005 ; STATUS = ENABLED
   -> Enter (guarda), F3 (sale)
CEDA INSTALL LIBRARY(GRUPO4) GROUP(GRUPO4)
CEMT SET PROGRAM(BIBMENU) ENABLED NEWCOPY
CEMT SET PROGRAM(MENUMAP) NEWCOPY
```
Luego CLEAR y tipear **MEN4**. Debería levantar el menú.

> **RANKING — lección aprendida (2026-07-08)**: se definió con RANKING=50 (default)
> y MEN4 abendó **APCW**. `CEMT INQUIRE PROGRAM(BIBMENU)` expandido mostró
> `Librarydsn(KC03CA8.LOAD.LIBRARY)` y `Definesource(GRUPO7)`: ¡el **Grupo 7 también
> tiene un programa llamado BIBMENU**! (el suyo, roto, de 808 bytes; el nuestro mide
> 7152). Con ranking 50 su library ganaba. Fix aplicado:
> `CEMT SET LIBRARY(GRUPO4) RANKING(5)` + `CEMT SET PROGRAM(BIBMENU) ENABLED NEWCOPY`
> (persistir con `CEDA ALTER LIBRARY(GRUPO4) GROUP(GRUPO4) RANKING(005)`).
>
> ⚠️ **Conflicto con GRUPO7 → se resolvió con nombres únicos** (decisión 2026-07-08):
> en vez de pelear rankings, se volvió al enfoque `BIBMEN4` (nombre único por grupo).

### Deploy de BIBMEN4 (hecho 2026-07-08)
- Nuevo fuente `COBOL.SOURCE(BIBMEN4)`: copia de BIBMENU con `PROGRAM-ID. BIBMEN4`
  y **fix**: `RETURN TRANSID('MEN4')` (estaba `'MENU'`, hubiera abendado al 1er Enter).
  También está en el repo local (`BIBMEN4.cbl`).
- Compilado con COMPCICS (`SET PROG=BIBMEN4`) → JOB01794 **CC 0000** → `LOAD(BIBMEN4)`.
- En CICS (CEDA del alumno):
  ```
  CEDA DEFINE PROGRAM(BIBMEN4) GROUP(GRUPO4) LANGUAGE(COBOL)
  CEDA DEFINE TRANSACTION(MEN4) GROUP(GRUPO4) PROGRAM(BIBMEN4)
  CEDA INSTALL PROGRAM(BIBMEN4) GROUP(GRUPO4)
  CEDA INSTALL TRANSACTION(MEN4) GROUP(GRUPO4)
  ```
- El ranking de la LIBRARY quedó en 50 (con nombre único ya no importa).
- **Gotcha CEDA**: el primer `CEDA DEFINE LIBRARY` no se guardó (se salió con F3 sin
  Enter y sin DSNAME01) → `CEMT I LIBRARY(GRUPO4)` daba NOT FOUND y el programa
  quedaba "not available". En los paneles CEDA: completar campos → **Enter** →
  verificar `DEFINE SUCCESSFUL` → recién ahí F3.
- **El mapset MENUMAP TAMBIÉN chocaba** (otro grupo tiene un MENUMAP: Use=147,
  616 bytes, sin nuestro mapa MENU → abend **ABM0**). Renombrado a **`MENMAP4`**:
  - `BMS.SOURCE(MENMAP4)`: igual a MENUMAP pero label DFHMSD = MENMAP4 (mapa `MENU`
    y campos sin cambios). Compilado JOB01829 CC 0004 → `LOAD(MENMAP4)` +
    `COPYLIB(MENMAP4)`.
  - `BIBMEN4` actualizado: `COPY MENMAP4` y `MAPSET('MENMAP4')`. Recompilado
    JOB01830 CC 0000.
  - En CICS: `CEDA DEFINE PROGRAM(MENMAP4) GROUP(GRUPO4) LANGUAGE(ASSEMBLER)` +
    `CEDA INSTALL PROGRAM(MENMAP4) GROUP(GRUPO4)` + `CEMT SET PROGRAM(BIBMEN4)
    NEWCOPY`.
- **Nomenclatura final del grupo (usar SIEMPRE nombres únicos, sufijo 4)**:
  | Trans | Programa | Mapset | Mapa |
  |---|---|---|---|
  | MEN4 | BIBMEN4 | MENMAP4 | MENU |
  | (cons) | BIBCON4 (pendiente) | CONMAP4 (pendiente) | CONS |
  | (pres) | BIBPRE4 (pendiente) | PREMAP4 (pendiente) | PRES |
  Ajustar los XCTL de BIBMEN4 (hoy apuntan a `BIBCONS`/`BIBPRES`) cuando se
  deployeen esos programas.

> DFHRPL (fijo) = SDFHLOAD + LE + TSOECCC.CICSTS12.STUDENT.LOADLIB + SDSNLOAD.
> El deploy real del grupo NO va ahí: va a KC02814.GRUPO4.LOAD.LIBRARY + LIBRARY dinámica.

### 🚧 2026-07-08 (tarde) — CONS Y PRES DEPLOYADOS, FALTA EL BIND DEL OWNER

**Qué se hizo (todo compilado y en el host):**
- `CONMAP4` (BMS) — renombre de CONSMAP con fix: los campos `MENSAJE1..10`
  superaban los 7 chars que permite DFHMDF → ahora `LIN01..LIN10`. CC 0000.
- `PREMAP4` (BMS) — reescrito prolijo desde PRESMAP (tenía líneas >71). CC 0000.
- `BIBCON4` — consulta paginada. **El SQL del viejo BIBCONS estaba contra un
  esquema inexistente (`KC02814.LIBROS`, columnas `LIB_*`)**; corregido al real:
  `KC03B1D.LIBROS` con `COD_LIBRO/TITULO/AUTOR/ANIO_PUBLICACION/...` (ver RUNSQL).
  Transid `CON4`, PF3 vuelve a BIBMEN4. Compile+link OK (JOB01901).
- `BIBPRE4` — préstamos/devoluciones NUEVO (lógica del batch PRESTAM: valida
  usuario/libro/stock/máx por tipo/vencidos; alta con `SEQ_PRESTAMOS`; devolución
  con multa $50/día). Transid `PRE4`. Compile+link OK (JOB01902).
- `COMPCDB2` (JCL nuevo) — compila CICS+DB2: proc `DFHYITVL` + `PARM.COB` con
  opción `SQL` + `COB.DBRMLIB` + link con `INCLUDE SYSLIB(DSNCLI)`.
  ⚠️ `DSNCLI` está en `DFH610.CICS.SDFHLOAD` (NO en SDSNLOAD). ⚠️ `DFHYITDL`
  NO sirve: es el proc de C.
- **Gotcha SQL del site**: los literales `'A'`/`'P'` en EXEC SQL dan **-206 en el
  bind** (el coprocesador los trata como identificadores). Usar SIEMPRE host
  variables para literales (por eso el batch PRESTAM usa HV-EST-*).

**Conexión CICS-DB2 (resuelto 2026-07-08 tarde/noche):**
- La región tiene `SEC=NO` (no hay CESN) → `AUTHTYPE(USERID)` = CICSUSER, inútil.
- Se crearon DB2ENTRYs propios por CEDA (¡los alumnos pueden, como la LIBRARY!):
  `G4CON` (TRANSID CON4) y `G4PRE` (TRANSID PRE4), `PLAN(CURSOG04)`,
  **`AUTHID(KC03B1E)`** fijo y **`THREADLIMIT(3)`**.
- ⚠️ Gotcha 1: con `THREADLIMIT(0)` todo desborda al POOL y usa el plan/authid
  del DB2CONN (KC02461) → -922. Poner THREADLIMIT > 0.
- ⚠️ Gotcha 2: `SYSPLANAUTH` mostró que el GRANT EXECUTE del plan a los
  integrantes NO estaba (solo el owner) → -922. Fix: el owner corre
  `JCL.SOURCE(GRANTPLN)`. Si algún día se hace FREE del plan, repetirlo.
- ⚠️ Gotcha 3 (ASP3): si el SQL falla y no se hace `EXEC CICS SYNCPOINT ROLLBACK`,
  el RETURN abenda ASP3 y no se ve el SQLCODE. BIBCON4/BIBPRE4 ya hacen rollback
  en todos los caminos de error y muestran el SQLCODE en pantalla.
- Recordar: **cada recompilación con COMPCDB2 exige re-correr BINDPKG** (token).

**Qué FALTA (bloqueado por permisos DB2):**
1. `KC03B1E` no puede: `BIND PACKAGE` (falta `CREATE IN` sobre colecciones) ni
   `BIND PLAN(CURSOG04)` (solo tiene EXECUTE; el BIND lo tiene el owner).
   → **EL OWNER (KC03B1D) debe correr `JCL.SOURCE(BINDPKG)`** (ya apunta a
   `BIND PLAN(CURSOG04) MEMBER(CARGINI,USUMANT,PRESTAM,REPORTES,BIBCON4,BIBPRE4)`;
   DB2 13 crea los packages implícitos en `DSN_DEFAULT_COLLID_CURSOG04`).
   Verificado en catálogo: hoy el PKLIST del plan solo tiene REPORTES.
2. Confirmar qué **plan usa la conexión CICS-DB2** para nuestras transacciones:
   en CICS correr `CEMT INQUIRE DB2CONN` (mirar `Plan(...)` / `Authid`).
   Si el plan del pool NO es CURSOG04, pedir al admin un DB2ENTRY para
   CON4/PRE4 con plan CURSOG04 (o que incluya nuestra colección en su plan).
3. En CICS (CEDA, ver pasos abajo): definir/instalar CONMAP4, PREMAP4, BIBCON4,
   BIBPRE4 y las transacciones CON4/PRE4.
4. Hasta que esté el bind+plan, CON4 abre la pantalla (no toca DB2) pero al
   buscar dará `ERROR DB2 ... SQLCODE=-805` (esperado).

## Próximos pasos
1. **Validar MENU** (NEWCOPY + probar). 
2. **CONS**: `COMPBMS(MAPA=CONSMAP)` + compilar `BIBCONS` con **`DFHYITDL`** (COBOL
   LE + DB2; NO con COMPCICS/DFHYITVL porque usa SQL). Falta armar ese JCL (mirror
   de COMPCICS pero con proc DFHYITDL + DBRMLIB). Además **bind del package**
   (`JCL.SOURCE(BINDPKG)`, colección `CURSOG04`; el plan lo maneja el admin).
   Si da SQL -805/-818 → coordinar con profe.
3. **BIBPRES (programa)**: escribirlo. El mapa `PRESMAP` ya está (mapset PRESMAP,
   mapa PRES; campos TRATIPO/USUCOD/USUNOM/TIPUSU/LIBCOD/LIBTIT/STOCK/NUMPRE/
   FECPRE/FECLIM/MULTA/MSG). Hasta entonces, la opción 2 del menú abenda (AEI9).
4. **Limpieza del host** (opcional, con cuidado): borrar `&PROG`, `BIBMEN4`,
   `BMENSET`, `ASMBMS` y mapas/copybooks viejos (todo está en el backup).

## Comandos útiles (Zowe)
```
# Subir un fuente
zowe files upload file-to-data-set "<local>" "KC02814.GRUPO4.<PDS>(<MIEMBRO>)"
# Compilar (editar el SET MAPA= / SET PROG= adentro del JCL antes)
zowe jobs submit data-set "KC02814.GRUPO4.JCL.SOURCE(COMPBMS)"  --wfo --rff jobid retcode --rft string
zowe jobs submit data-set "KC02814.GRUPO4.JCL.SOURCE(COMPCICS)" --wfo --rff jobid retcode --rft string
# Ver spool de un job
zowe jobs view all-spool-content <JOBID>
# Listar miembros
zowe files list all-members "KC02814.GRUPO4.LOAD.LIBRARY"
```

## Gotchas (para no repetir errores)
- **BMS: las líneas de continuación deben arrancar EXACTAMENTE en la columna 16.**
  El MENUMAP original las tenía en la col 18 → assembler descartaba esas
  sentencias (los `INITIAL=` de títulos y opciones) y el mapa salía "vacío":
  solo se veían los campos con nombre. Síntoma: COMPBMS da RC=0004 con
  statements flagged (bien escrito da RC=0000 y "No Statements Flagged").
  MENMAP4 quedó corregido el 2026-07-08; CONMAP4/PREMAP4 ya estaban bien.
- **Programa y mapset NUNCA con el mismo nombre** (chocan en LOAD.LIBRARY).
- Nombre de miembro BMS = nombre del mapset (COMPBMS usa `&MAPA` para fuente y salida).
- `RC=4` es normal en el compile CICS; el link debe dar `RC=0`.
- Tras recompilar algo ya cargado en CICS: `CEMT SET PROGRAM(x) NEWCOPY`.
- Compilar CICS SOLO con los procs oficiales: `DFHYITVL` (sin DB2, ya en
  `COMPCICS.jcl`) o `DFHYITDL` (con DB2). A mano con `IGYWCL` da **APCW**.
- Las transacciones (CSD) y el plan DB2 los define el admin (Joseph), no el alumno.
- Ver `DEPLOY_CICS.md` para el detalle completo de compilación/deploy.
