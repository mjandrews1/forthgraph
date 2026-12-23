\ smoke.4th - KU1 Arm A build smoke: the five glue words must exist.
\ Any undefined word ABORTs the pForth run (fail loud).
\ NOTE: no BYE - under -q the interpreter quits after the file, and a
\ BYE called inside a -q'd file throws a benign INCLUDE error
\ (corrections entry 6). Never call bye from -q scripts.
' SQL.OPEN drop
' SQL.EXEC drop
' SQL.QRY1 drop
' SQL.CLOSE drop
' SQL.ERRMSG drop
." KU1-SMOKE: all five custom words defined" cr
