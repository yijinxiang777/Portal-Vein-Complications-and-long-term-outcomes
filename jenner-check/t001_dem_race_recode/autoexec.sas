/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the private SPLIT registry `trans.dem` dataset the
   original script reads via `libname trans "C:\...\In_data"`. Column shapes
   (single-character "1"/"" indicator flags per race category, REGETHNI,
   TBIRTHDT in days-before-birth convention used by the source script) match
   what Analysis00.sas expects; row values are entirely synthetic. */
data dem;
  length REGNATIV REGASIAN REGBLACK REGHAWII REGWHITE REGOTH REGMULT REGETHNI $1;
  input PROJID $ REGNATIV $ REGASIAN $ REGBLACK $ REGHAWII $ REGWHITE $ REGOTH $ REGMULT $ REGETHNI $ TBIRTHDT;
  datalines;
S001 . . . . 1 . . 2 -1826
S002 . . 1 . . . . 1 -912
S003 . 1 . . . . . 3 -3652
S004 . . . . . . . 1 -60
S005 1 . . . . . . 2 -4383
S006 . . 1 . 1 . . 1 -1200
S007 . . . . 1 . . 3 -2555
S008 . . . 1 . . . 2 -730
S009 . . . . . 1 . 1 -1095
S010 . 1 . . 1 . . 2 -2920
S011 . . 1 . . . . 3 -180
S012 . . . . 1 . . 1 -3285
;
run;
