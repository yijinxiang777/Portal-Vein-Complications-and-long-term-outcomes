/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the private SPLIT registry `trans.efupage1` early
   follow-up dataset the original script reads via
   `libname trans "C:\...\In_data"`. Multiple visit rows per PROJID, ordered
   by FASDTTP, with PROTSEG="A" (the segment the source script filters to)
   and the portal-vein-thrombosis / portal-vein-stenosis / hepatic-artery-
   thrombosis indicator flags (TPFVCPVT/TPFVCPVS/TPFVCHAT) and TPFVC30
   30-day follow-up visit code the recoding logic keys off. Row values are
   entirely synthetic. */
data efupage1;
  length PROJID $4 PROTSEG $1 TPFVCPVT TPFVCPVS TPFVCHAT $1;
  input PROJID $ PROTSEG $ FASDTTP TPFVC30 TPFVCPVT $ TPFVCPVS $ TPFVCHAT $;
  datalines;
S001 A 10  1 . . .
S001 A 30  1 1 . .
S002 A 12  1 . . .
S002 A 28  1 . 1 .
S003 A 8   2 . . 1
S003 A 29  2 1 1 .
S004 A 15  1 . . .
S005 A 9   1 . . .
S005 B 20  1 1 . .
S006 A 5   2 . . .
S006 A 27  2 . . .
S007 A 14  1 1 . .
;
run;
