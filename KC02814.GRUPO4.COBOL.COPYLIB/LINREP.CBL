000100*************************************************************
000200* COPYBOOK: LINREP                                          *
000300* PROPOSITO: LAYOUTS DE LINEAS PARA REPORTES               *
000400* AUTOR: GRUPO 4 - ESTUDIANTE KC03B1D                                 *
000500* FECHA: 10/06/2026                                           *
000600*************************************************************
000700*
000800 01 LINEA-CABECERA-1.
000900     05 FILLER    PIC X(40) VALUE SPACES.
001000     05 FILLER    PIC X(35)
001100         VALUE 'SISTEMA DE BIBLIOTECA UNIVERSITARIA'.
001200     05 FILLER    PIC X(58) VALUE SPACES.
001300
001400 01 LINEA-CABECERA-2.
001500     05 FILLER    PIC X(45) VALUE SPACES.
001600     05 FILLER    PIC X(25)
001700         VALUE 'UNIVERSIDAD DE LA MATANZA'.
001800     05 FILLER    PIC X(63) VALUE SPACES.
001900
002000 01 LINEA-CABECERA-3.
002100     05 FILLER              PIC X(5)  VALUE 'FECHA'.
002200     05 FILLER              PIC X(2)  VALUE ': '.
002300     05 LIN-FECHA           PIC X(10).
002400     05 FILLER              PIC X(20) VALUE SPACES.
002500     05 LIN-TITULO-REPORTE  PIC X(40).
002600     05 FILLER              PIC X(40) VALUE SPACES.
002700     05 FILLER              PIC X(7)  VALUE 'PAGINA '.
002800     05 LIN-NUMERO-PAGINA   PIC ZZ9.
002900     05 FILLER              PIC X(6)  VALUE SPACES.
003000
003100 01 LINEA-SEPARADOR         PIC X(252) VALUE ALL '-'.
003200
003300 01 LINEA-TITULO-LIBROS.
003400     05 FILLER    PIC X(10) VALUE 'CODIGO'.
003500     05 FILLER    PIC X(2)  VALUE SPACES.
003600     05 FILLER    PIC X(30) VALUE 'TITULO'.
003700     05 FILLER    PIC X(2)  VALUE SPACES.
003800     05 FILLER    PIC X(20) VALUE 'AUTOR'.
003900     05 FILLER    PIC X(2)  VALUE SPACES.
004000     05 FILLER    PIC X(15) VALUE 'EDITORIAL'.
004100     05 FILLER    PIC X(2)  VALUE SPACES.
004200     05 FILLER    PIC X(4)  VALUE 'ANIO'.
004300     05 FILLER    PIC X(2)  VALUE SPACES.
004400     05 FILLER    PIC X(5)  VALUE 'STOCK'.
004500     05 FILLER    PIC X(2)  VALUE SPACES.
004600     05 FILLER    PIC X(10) VALUE 'UBICACION'.
004700     05 FILLER    PIC X(27) VALUE SPACES.
004800
004900 01 LINEA-DETALLE-LIBRO.
005000     05 LIN-LIB-CODIGO      PIC X(10).
005100     05 FILLER              PIC X(2)  VALUE SPACES.
005200     05 LIN-LIB-TITULO      PIC X(30).
005300     05 FILLER              PIC X(2)  VALUE SPACES.
005400     05 LIN-LIB-AUTOR       PIC X(20).
005500     05 FILLER              PIC X(2)  VALUE SPACES.
005600     05 LIN-LIB-EDITORIAL   PIC X(15).
005700     05 FILLER              PIC X(2)  VALUE SPACES.
005800     05 LIN-LIB-ANIO        PIC 9(4).
005900     05 FILLER              PIC X(2)  VALUE SPACES.
006000     05 LIN-LIB-STOCK       PIC ZZ9.
006100     05 FILLER              PIC X(2)  VALUE SPACES.
006200     05 LIN-LIB-UBICACION   PIC X(10).
006300     05 FILLER              PIC X(27) VALUE SPACES.
006400
006500 01 LINEA-TOTAL-REGISTROS.
006600     05 FILLER              PIC X(20) VALUE 'TOTAL DE REGISTROS:'.
006700     05 LIN-TOTAL-REGISTROS PIC ZZZ,ZZZ,ZZ9.
006800     05 FILLER              PIC X(102) VALUE SPACES.
006900
007000 01 LINEA-TOTAL-ERRORES.
007100     05 FILLER              PIC X(18) VALUE 'TOTAL DE ERRORES: '.
007200     05 LIN-TOTAL-ERRORES   PIC ZZZ,ZZZ,ZZ9.
007300     05 FILLER              PIC X(104) VALUE SPACES.

007400 01 LINEA-TITULO-USUARIOS.
007500     05 FILLER    PIC X(10) VALUE 'CODIGO'.
007600     05 FILLER    PIC X(2)  VALUE SPACES.
007700     05 FILLER    PIC X(30) VALUE 'NOMBRE'.
007800     05 FILLER    PIC X(2)  VALUE SPACES.
007900     05 FILLER    PIC X(30) VALUE 'APELLIDO'.
008000     05 FILLER    PIC X(2)  VALUE SPACES.
008100     05 FILLER    PIC X(15) VALUE 'TIPO DE USUARIO'.
008200     05 FILLER    PIC X(2)  VALUE SPACES.
008300     05 FILLER    PIC X(50)  VALUE 'EMAIL'.
008400     05 FILLER    PIC X(2)  VALUE SPACES.
008500     05 FILLER    PIC X(20)  VALUE 'TELEFONO'.
008600     05 FILLER    PIC X(2)  VALUE SPACES.
008700     05 FILLER    PIC X(60) VALUE 'DIRECCION'.
008800     05 FILLER    PIC X(2)  VALUE SPACES.
008900     05 FILLER    PIC X(10) VALUE 'FECHA ALTA'.
009000     05 FILLER    PIC X(2)  VALUE SPACES.
009100     05 FILLER    PIC X(10) VALUE 'ESTADO'.
009200     05 FILLER    PIC X(1) VALUE SPACES.

009500 01 LINEA-DETALLE-USUARIO.
009600     05 LIN-USU-CODIGO       PIC X(10).
009700     05 FILLER               PIC X(2)  VALUE SPACES.
009800     05 LIN-USU-NOMBRE       PIC X(30).
009900     05 FILLER               PIC X(2)  VALUE SPACES.
010000     05 LIN-USU-APELLIDO     PIC X(30).
010100     05 FILLER               PIC X(2)  VALUE SPACES.
010200     05 LIN-USU-TIPO-USUARIO PIC X(15).
010300     05 FILLER               PIC X(2)  VALUE SPACES.
010400     05 LIN-USU-EMAIL        PIC X(50).
010500     05 FILLER               PIC X(2)  VALUE SPACES.
010600     05 LIN-USU-TELEFONO     PIC X(20).
010700     05 FILLER               PIC X(2)  VALUE SPACES.
010800     05 LIN-USU-DIRECCION    PIC X(60).
010900     05 FILLER               PIC X(1) VALUE SPACES.
011000     05 LIN-USU-FECHA-ALTA   PIC X(20).
011100     05 FILLER               PIC X(2)  VALUE SPACES.
011200     05 LIN-USU-ESTADO       PIC X(60).
011300     05 FILLER               PIC X(1) VALUE SPACES.

       01 LINEA-TITULO-PRESTAMOS.
           05 FILLER                  PIC X(5)  VALUE 'TIPO'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'USUARIO'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'LIBRO'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'FECHA'.
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'ESTADO'.
           05 FILLER                  PIC X(80) VALUE SPACES.

       01 LINEA-DETALLE-PRESTAMO.
           05 LIN-PRE-TIPO            PIC X(1).
           05 FILLER                  PIC X(6)  VALUE SPACES.
           05 LIN-PRE-USUARIO         PIC X(10).
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 LIN-PRE-LIBRO           PIC X(10).
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 LIN-PRE-FECHA           PIC X(10).
           05 FILLER                  PIC X(2)  VALUE SPACES.
           05 LIN-PRE-ESTADO          PIC X(10).
           05 FILLER                  PIC X(80) VALUE SPACES.

       01 LINEA-PERIODO.
           05 FILLER                  PIC X(9) VALUE 'PERIODO: '.
           05 LIN-PER-DESDE           PIC X(10).
           05 FILLER                  PIC X(3) VALUE ' A '.
           05 LIN-PER-HASTA           PIC X(10).
           05 FILLER                  PIC X(101) VALUE SPACES.
      *
       01 LINEA-TITULO-TOP.
           05 FILLER                  PIC X(10) VALUE 'CODIGO'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(40) VALUE 'TITULO'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(30) VALUE 'AUTOR'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'PRESTAMOS'.
           05 FILLER                  PIC X(37) VALUE SPACES.
      *
       01 LINEA-DETALLE-TOP.
           05 LIN-TOP-CODIGO          PIC X(10).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-TOP-TITULO          PIC X(40).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-TOP-AUTOR           PIC X(30).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-TOP-CANTIDAD        PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(40) VALUE SPACES.
      *
       01 LINEA-TITULO-VENCIDOS.
           05 FILLER                  PIC X(10) VALUE 'USUARIO'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(25) VALUE 'NOMBRE'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'LIBRO'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(35) VALUE 'TITULO'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'VENCE'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(5) VALUE 'DIAS'.
           05 FILLER                  PIC X(28) VALUE SPACES.
      *
       01 LINEA-DETALLE-VENCIDOS.
           05 LIN-VEN-USUARIO         PIC X(10).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-VEN-NOMBRE          PIC X(25).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-VEN-LIBRO           PIC X(10).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-VEN-TITULO          PIC X(35).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-VEN-FECHA           PIC X(10).
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-VEN-DIAS            PIC ZZZ9.
           05 FILLER                  PIC X(29) VALUE SPACES.
      *
       01 LINEA-TITULO-ESTAD.
           05 FILLER                  PIC X(4) VALUE 'ANIO'.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 FILLER                  PIC X(3) VALUE 'MES'.
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'PRESTAMOS'.
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 FILLER                  PIC X(12) VALUE 'DEVOLUCIONES'.
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 FILLER                  PIC X(12) VALUE 'MULTAS'.
           05 FILLER                  PIC X(78) VALUE SPACES.
      *
       01 LINEA-DETALLE-ESTAD.
           05 LIN-EST-ANIO            PIC 9999.
           05 FILLER                  PIC X(2) VALUE SPACES.
           05 LIN-EST-MES             PIC 99.
           05 FILLER                  PIC X(5) VALUE SPACES.
           05 LIN-EST-PRESTAMOS       PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(7) VALUE SPACES.
           05 LIN-EST-DEVOLUCIONES    PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(6) VALUE SPACES.
           05 LIN-EST-MULTAS          PIC ZZZ,ZZ9.99.
           05 FILLER                  PIC X(79) VALUE SPACES.
      *
       01 LINEA-TITULO-INVENTARIO.
           05 FILLER                  PIC X(20) VALUE 'CATEGORIA'.
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'LIBROS'.
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'STOCK TOT'.
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'STOCK DISP'.
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 FILLER                  PIC X(10) VALUE 'PRESTADOS'.
           05 FILLER                  PIC X(57) VALUE SPACES.
      *
       01 LINEA-DETALLE-INVENTARIO.
           05 LIN-INV-CATEGORIA       PIC X(20).
           05 FILLER                  PIC X(4) VALUE SPACES.
           05 LIN-INV-TOTAL-LIBROS    PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(7) VALUE SPACES.
           05 LIN-INV-STOCK-TOTAL     PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(7) VALUE SPACES.
           05 LIN-INV-STOCK-DISP      PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(7) VALUE SPACES.
           05 LIN-INV-PRESTADOS       PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(59) VALUE SPACES.
      *
       01 LINEA-SIN-DATOS.
           05 FILLER                  PIC X(31)
              VALUE 'NO SE ENCONTRARON DATOS PARA '.
           05 LIN-SIN-DATOS-REPORTE   PIC X(40).
           05 FILLER                  PIC X(62) VALUE SPACES.
      *
       01 LINEA-TOTAL-FILAS.
           05 FILLER                  PIC X(21)
              VALUE 'FILAS DEL REPORTE: '.
           05 LIN-TOTAL-FILAS         PIC ZZZ,ZZ9.
           05 FILLER                  PIC X(105) VALUE SPACES.
