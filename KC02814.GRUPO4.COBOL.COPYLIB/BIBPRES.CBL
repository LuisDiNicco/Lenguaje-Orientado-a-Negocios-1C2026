       01  PRESI.
           02  FILLER PIC X(12).
           02  TRATIPOL    COMP  PIC  S9(4).
           02  TRATIPOF    PICTURE X.
           02  FILLER REDEFINES TRATIPOF.
             03 TRATIPOA    PICTURE X.
           02  TRATIPOI  PIC X(1).
           02  USUCODL    COMP  PIC  S9(4).
           02  USUCODF    PICTURE X.
           02  FILLER REDEFINES USUCODF.
             03 USUCODA    PICTURE X.
           02  USUCODI  PIC X(10).
           02  USUNOML    COMP  PIC  S9(4).
           02  USUNOMF    PICTURE X.
           02  FILLER REDEFINES USUNOMF.
             03 USUNOMA    PICTURE X.
           02  USUNOMI  PIC X(40).
           02  TIPUSUL    COMP  PIC  S9(4).
           02  TIPUSUF    PICTURE X.
           02  FILLER REDEFINES TIPUSUF.
             03 TIPUSUA    PICTURE X.
           02  TIPUSUI  PIC X(1).
           02  LIBCODL    COMP  PIC  S9(4).
           02  LIBCODF    PICTURE X.
           02  FILLER REDEFINES LIBCODF.
             03 LIBCODA    PICTURE X.
           02  LIBCODI  PIC X(10).
           02  LIBTITL    COMP  PIC  S9(4).
           02  LIBTITF    PICTURE X.
           02  FILLER REDEFINES LIBTITF.
             03 LIBTITA    PICTURE X.
           02  LIBTITI  PIC X(45).
           02  STOCKL    COMP  PIC  S9(4).
           02  STOCKF    PICTURE X.
           02  FILLER REDEFINES STOCKF.
             03 STOCKA    PICTURE X.
           02  STOCKI  PIC X(3).
           02  NUMPREL    COMP  PIC  S9(4).
           02  NUMPREF    PICTURE X.
           02  FILLER REDEFINES NUMPREF.
             03 NUMPREA    PICTURE X.
           02  NUMPREI  PIC X(9).
           02  FECPREL    COMP  PIC  S9(4).
           02  FECPREF    PICTURE X.
           02  FILLER REDEFINES FECPREF.
             03 FECPREA    PICTURE X.
           02  FECPREI  PIC X(10).
           02  FECLIML    COMP  PIC  S9(4).
           02  FECLIMF    PICTURE X.
           02  FILLER REDEFINES FECLIMF.
             03 FECLIMA    PICTURE X.
           02  FECLIMI  PIC X(10).
           02  MULTAL    COMP  PIC  S9(4).
           02  MULTAF    PICTURE X.
           02  FILLER REDEFINES MULTAF.
             03 MULTAA    PICTURE X.
           02  MULTAI  PIC X(8).
           02  MSGL    COMP  PIC  S9(4).
           02  MSGF    PICTURE X.
           02  FILLER REDEFINES MSGF.
             03 MSGA    PICTURE X.
           02  MSGI  PIC X(79).
       01  PRESO REDEFINES PRESI.
           02  FILLER PIC X(12).
           02  FILLER PICTURE X(3).
           02  TRATIPOO  PIC X(1).
           02  FILLER PICTURE X(3).
           02  USUCODO  PIC X(10).
           02  FILLER PICTURE X(3).
           02  USUNOMO  PIC X(40).
           02  FILLER PICTURE X(3).
           02  TIPUSUO  PIC X(1).
           02  FILLER PICTURE X(3).
           02  LIBCODO  PIC X(10).
           02  FILLER PICTURE X(3).
           02  LIBTITO  PIC X(45).
           02  FILLER PICTURE X(3).
           02  STOCKO  PIC ZZ9.
           02  FILLER PICTURE X(3).
           02  NUMPREO  PIC Z(8)9.
           02  FILLER PICTURE X(3).
           02  FECPREO  PIC X(10).
           02  FILLER PICTURE X(3).
           02  FECLIMO  PIC X(10).
           02  FILLER PICTURE X(3).
           02  MULTAO  PIC ZZZZ9.99.
           02  FILLER PICTURE X(3).
           02  MSGO  PIC X(79).
