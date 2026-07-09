       01  MENUI.
           02  FILLER PIC X(12).
           02  GRPNUML    COMP  PIC  S9(4).
           02  GRPNUMF    PICTURE X.
           02  FILLER REDEFINES GRPNUMF.
             03 GRPNUMA    PICTURE X.
           02  GRPNUMI  PIC X(2).
           02  OPCIONL    COMP  PIC  S9(4).
           02  OPCIONF    PICTURE X.
           02  FILLER REDEFINES OPCIONF.
             03 OPCIONA    PICTURE X.
           02  OPCIONI  PIC X(1).
           02  MENSAJEL    COMP  PIC  S9(4).
           02  MENSAJEF    PICTURE X.
           02  FILLER REDEFINES MENSAJEF.
             03 MENSAJEA    PICTURE X.
           02  MENSAJEI  PIC X(79).
       01  MENUO REDEFINES MENUI.
           02  FILLER PIC X(12).
           02  FILLER PICTURE X(3).
           02  GRPNUMO  PIC X(2).
           02  FILLER PICTURE X(3).
           02  OPCIONO  PIC X(1).
           02  FILLER PICTURE X(3).
           02  MENSAJEO  PIC X(79).
