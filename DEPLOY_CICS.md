# Deploy CICS — Guía de armado (Grupo 4, KC02814)

> Basada en el material de cátedra (`5---CICS_1`, `2-JCL_1_1`, `1-Datasets_2`) y
> en la reconciliación repo ↔ mainframe hecha con Zowe.

## Lo que estaba mal

1. **El repo y el mainframe estaban desincronizados** (el menú estaba como
   `BIBMEN4`/`MEN4` en el host y como `BIBMENU`/`MENU` en el repo; BIBCONS del
   host era un stub sin DB2; BIBPRES solo tenía el mapa).
2. **Choque de nombres programa/mapset:** el programa y su mapset se llamaban
   igual (`BIBMENU` programa + `BIBMENU` mapset). Como los dos se linkean como
   módulo en la **misma** `LOAD.LIBRARY`, uno pisa al otro → la transacción no
   levanta bien. **Corregido:** ahora el mapset tiene nombre propio, distinto
   del programa.

## Naming definitivo (transacciones genéricas)

| Transacción | Programa (load) | Mapset (load) | Mapa (DFHMDI) | Copybook |
|---|---|---|---|---|
| `MENU` | `BIBMENU` | `MENUMAP` | `MENU` | `MENUMAP` |
| `CONS` | `BIBCONS` | `CONSMAP` | `CONS` | `CONSMAP` |
| `PRES` | `BIBPRES` | `PRESMAP` | `PRES` | `PRESMAP` |

> Las transacciones `MENU`/`CONS`/`PRES` las define el admin del Marista en el
> CSD (no es tarea del alumno). Si alguna "no se reconoce" después de compilar,
> se le pide al profe/admin que confirme que está definida para el Grupo 4 y
> apunta a `KC02814.GRUPO4.LOAD.LIBRARY`.

## Datasets del entorno (confirmados)

| Qué | Dataset |
|---|---|
| Compilador COBOL 6.4 | `IGY640.SIGYCOMP` |
| CICS load (traductor + DFHELII) | `DFH610.CICS.SDFHLOAD` |
| CICS copybooks (DFHAID, DFHBMSCA) | `DFH610.CICS.SDFHCOB` |
| CICS procs (DFHMAPS) | `DFH610.CICS.ADFHPROC` |
| DB2 (subsistema DBDG) | `DSND10.SDSNLOAD`, `DSND10.DBDG.SDSNEXIT` |
| Language Environment | `CEE.SCEELKED` |

---

## Paso 0 — Limpiar el mainframe (miembros viejos/basura)

Antes de subir lo nuevo, borrar del host lo que quedó del intento anterior:

```
# Mapas viejos (reemplazados por MENUMAP/CONSMAP/PRESMAP)
zowe files delete data-set "KC02814.GRUPO4.BMS.SOURCE(BIBMEN4)"  -f
zowe files delete data-set "KC02814.GRUPO4.BMS.SOURCE(BIBMENU)"  -f
zowe files delete data-set "KC02814.GRUPO4.BMS.SOURCE(BIBCONS)"  -f
zowe files delete data-set "KC02814.GRUPO4.BMS.SOURCE(BIBPRES)"  -f
# Programa menu viejo con sufijo de grupo
zowe files delete data-set "KC02814.GRUPO4.COBOL.SOURCE(BIBMEN4)" -f
# Symbolic maps generados viejos + basura
zowe files delete data-set "KC02814.GRUPO4.COBOL.COPYLIB(BIBMEN4)" -f
zowe files delete data-set "KC02814.GRUPO4.COBOL.COPYLIB(BMENSET)" -f
zowe files delete data-set "KC02814.GRUPO4.COBOL.COPYLIB(BIBMENU)" -f
zowe files delete data-set "KC02814.GRUPO4.COBOL.COPYLIB(BIBCONS)" -f
zowe files delete data-set "KC02814.GRUPO4.COBOL.COPYLIB(BIBPRES)" -f
# Load modules viejos + basura
zowe files delete data-set "KC02814.GRUPO4.LOAD.LIBRARY(&PROG)"   -f
zowe files delete data-set "KC02814.GRUPO4.LOAD.LIBRARY(BIBMEN4)" -f
# JCL basura (ASMBMS es una copia mal nombrada de BINDPKG)
zowe files delete data-set "KC02814.GRUPO4.JCL.SOURCE(ASMBMS)" -f
```

---

## Paso 1 — Subir el set reconciliado desde el repo

```
# Mapas BMS (nombre de miembro = nombre de mapset)
zowe files upload file-to-data-set "KC02814.GRUPO4.BMS.SOURCE/MENUMAP.txt" "KC02814.GRUPO4.BMS.SOURCE(MENUMAP)"
zowe files upload file-to-data-set "KC02814.GRUPO4.BMS.SOURCE/CONSMAP.txt" "KC02814.GRUPO4.BMS.SOURCE(CONSMAP)"
zowe files upload file-to-data-set "KC02814.GRUPO4.BMS.SOURCE/PRESMAP.txt" "KC02814.GRUPO4.BMS.SOURCE(PRESMAP)"
# Programas COBOL
zowe files upload file-to-data-set "KC02814.GRUPO4.COBOL.SOURCE/BIBMENU.cbl" "KC02814.GRUPO4.COBOL.SOURCE(BIBMENU)"
zowe files upload file-to-data-set "KC02814.GRUPO4.COBOL.SOURCE/BIBCONS.cbl" "KC02814.GRUPO4.COBOL.SOURCE(BIBCONS)"
# JCL de compilacion
zowe files upload file-to-data-set "KC02814.GRUPO4.JCL.SOURCE/COMPBMS.jcl"  "KC02814.GRUPO4.JCL.SOURCE(COMPBMS)"
zowe files upload file-to-data-set "KC02814.GRUPO4.JCL.SOURCE/COMPCICS.jcl" "KC02814.GRUPO4.JCL.SOURCE(COMPCICS)"
```

> Asegurate de que exista el PDS `KC02814.GRUPO4.DBRM` (FB, LRECL=80):
> `zowe files create data-set-partitioned "KC02814.GRUPO4.DBRM" --record-format FB --record-length 80 --directory-blocks 10`

---

## Paso 2 — Compilar (en orden)

**Primero los mapas** (`COMPBMS`, cambiando `SET MAPA=`), después los
**programas** (`COMPCICS`, cambiando `SET PROG=`). RC=0 en mapas; RC≤4 en programas.

1. `COMPBMS`  con `SET MAPA=MENUMAP`
2. `COMPBMS`  con `SET MAPA=CONSMAP`
3. `COMPBMS`  con `SET MAPA=PRESMAP`  *(solo si ya está el mapa; el programa BIBPRES es aparte)*
4. `COMPCICS` con `SET PROG=BIBMENU`
5. `COMPCICS` con `SET PROG=BIBCONS`

Para arrancar rápido con el menú: hacé **1 y 4** solamente (BIBMENU no usa DB2).

---

## Paso 3 — Probar

Pantalla CICS limpia (**CLEAR**), tipear `MENU`, **Enter**.
- Si ya estaba definida la transacción y el programa quedó cargado, aparece el
  menú. Opción `1` → consulta (BIBCONS).
- Si recompilaste algo que ya estaba instalado: `CEMT SET PROGRAM(BIBMENU) NEWCOPY`
  (y `MENUMAP`, `BIBCONS`, `CONSMAP`).
- Depurar: `CEDF`.

---

## Paso 4 — DB2 para BIBCONS

BIBCONS usa SQL, así que además de compilar necesita el **bind del package**
(está `BINDPKG.jcl` en el host, colección `CURSOG04`). El plan de la región lo
maneja el admin. Si BIBCONS da `SQL -805/-818/-811`, coordinar el bind/plan con
el profe.

> Estrategia: que **`MENU` (BIBMENU, sin DB2) funcione primero**. Eso aísla el
> problema CICS del de DB2.

---

## Pendiente

- **`BIBPRES` (programa) no existe todavía.** El mapa (`PRESMAP`) ya está en el
  repo. La opción **2** del menú hace `XCTL PROGRAM('BIBPRES')` → hasta que se
  escriba el programa, esa opción abenda (AEI9). Falta `BIBPRES.cbl`.

---

## Tabla de errores comunes (cátedra, sección 7)

| Síntoma | Causa típica |
|---|---|
| ABEND ASRA | Acceder `DFHCOMMAREA` sin verificar `EIBCALEN`, o largo de COMMAREA |
| ABEND AEI9 | Programa no encontrado (nombre en XCTL/LINK ≠ PROGRAM-ID, o no está en LOAD) |
| ABEND APCW | El módulo no se compiló con el proc oficial → CICS no reconoce el nivel del compilador. Compilar con `DFHYITVL` (sin DB2) o `DFHYITDL` (con DB2); el stub `DFHEILID` debe ir primero en el link (el proc lo hace) |
| MAPFAIL | `RECEIVE MAP` sin datos (CLEAR/PA sin escribir) — hay que manejarlo |
| NOTFND | `READ`/`FETCH` sin registro — manejar con EIBRESP |
| Pantalla en blanco tras RETURN | Faltó `TRANSID` en el RETURN |
| LOW-VALUES en entrada | Campo no modificado (MDT off) |
| Campo "corrido" | Falta *stopper field* (PROT,LEN=1) tras el UNPROT |
| SQL -818/-811 | DBRM y plan no coinciden → recompilar y rebindear |
