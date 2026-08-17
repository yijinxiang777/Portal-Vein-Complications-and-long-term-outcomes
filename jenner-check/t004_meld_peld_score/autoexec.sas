/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the private SPLIT registry `trans.tpp` transplant-record
   dataset the original script reads via `libname trans "C:\...\In_data"`.
   Columns match what the tpp derivation step in Analysis00.sas expects:
   donor demographics/blood type, ABO/procedure-type codes, lab values used
   in the MELD/PELD formulas (TPPSRCRE creatinine, TPPTOBIL bilirubin,
   TPPINR, TPPALB albumin), and ischemia timing. Row values are entirely
   synthetic. */
data tpp_raw;
  length PROJID $4 PROTSEG $1 REGPRDIS $4 TPPDTEST $1 TPPDBTYP REGBLOOD $2
         TPPDNAT TPPDASIA TPPDBLK TPPDHAWI TPPDWHIT TPPDONRC TPPDMLTR $2
         TPPPROCT TPSDNRTY $1 TPPDHISP $1;
  input PROJID $ PROTSEG $ TPPDAGEY TPPDAGEM REGPRDIS $ TPPDTEST $
        TPPDBTYP $ REGBLOOD $ TPPDNAT $ TPPDASIA $ TPPDBLK $ TPPDHAWI $
        TPPDWHIT $ TPPDONRC $ TPPDMLTR $ TPPDHISP $ TPPPROCT $ TPSDNRTY $
        TPPSRCRE TPPTOBIL TPPINR TPPALB ELSTDTTP TPSTWIT TPSTCITH TPPTCITM;
  datalines;
S001 A 28 0 2101 0 A  A  . . . . 99 . . 0 1 1 0.8 3.2 1.1 4.0 200 45 6 30
S002 A 31 0 102  0 O  O  . . 99 . . . . 0 3 1 0.9 8.5 1.4 3.5 180 60 5 20
S003 A 25 0 313  0 B  A  99 . . . . . . 0 2 1 1.2 2.1 1.0 4.2 220 30 7 15
S004 A 0  8 313  1 A  A  . . . . 99 . . 0 2 4 0.3 15.0 1.8 2.8 90  40 4 25
S005 A 0  20 101 0 AB A  . 99 . . . . . 1 1 1 4.5 22.0 2.5 2.0 100 50 6 35
S006 A 40 0 605  0 O  O  . . . 99 . . . 0 1 3 0.7 4.0 1.0 3.9 210 25 5 10
S007 A 0  10 888 0 A  A  99 . . . . . . 0 2 2 0.6 6.5 1.2 3.0 95  35 3 20
;
run;

/* Minimal mock stand-in for the recoded demographic dataset (`trans.dem_rc`,
   the output of the t001 recoding bundle) needed here only for the
   TBIRTHDT_M age-in-months field the MELD/PELD age branch keys off, plus
   REGSEX which the source merge also keeps. Ages span both the MELD branch
   (>= 144 months) and the PELD branch (< 144 months). */
data dem_rc;
  length PROJID $4 REGSEX $1;
  input PROJID $ TBIRTHDT_M REGSEX $;
  datalines;
S001 180 1
S002 200 2
S003 190 1
S004 8   2
S005 20  1
S006 220 2
S007 10  1
;
run;
