/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the private SPLIT registry `trans.ltfupage2` longitudinal
   follow-up dataset the original script reads via
   `libname trans "C:\...\In_data"`. Multiple visit rows per PROJID, ordered
   by ATDATE, with PROTSEG="A" (the segment the source script filters to) and
   the portal-vein-thrombosis / portal-vein-stenosis / hepatic-artery-
   thrombosis indicator flags (LTFVCPVT/LTFVCPVS/LTFVCHAT) and FVC follow-up
   visit code the recoding logic keys off. Row values are entirely synthetic. */
data ltfupage2;
  length PROJID $4 PROTSEG $1 LTFVCPVT LTFVCPVS LTFVCHAT $1;
  input PROJID $ PROTSEG $ ATDATE LTFVC LTFVCPVT $ LTFVCPVS $ LTFVCHAT $;
  datalines;
S001 A 30  1 . . .
S001 A 180 1 1 . .
S001 A 365 1 . . .
S002 A 45  1 . . .
S002 A 200 1 . 1 .
S003 A 60  2 . . .
S003 A 240 2 . . 1
S003 A 400 2 1 1 .
S004 A 90  1 . . .
S005 A 30  1 . . .
S005 B 60  1 1 . .
S006 A 15  2 . . .
S006 A 300 2 . . .
;
run;
