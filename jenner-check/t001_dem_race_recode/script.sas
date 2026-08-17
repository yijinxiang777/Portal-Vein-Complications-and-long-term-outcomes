/* Adapted from Analysis00.sas (yijinxiang777/Portal-Vein-Complications-and-long-term-outcomes)
   Source lines 5-59: proc format for race/diagnosis labels, then the dem_rc
   recoding step that builds age-in-months, a single race category from the
   seven SPLIT-registry race indicator flags, a multi-race flag, and an
   African-American vs non-African-American category. Original code read the
   private SPLIT registry via `libname trans "C:\...\In_data"` and wrote back
   to `trans.dem_rc`. Here the two libnames are replaced by a small mock
   `work.dem` DATASET (below) built inline with the same columns
   (REGNATIV/REGASIAN/REGBLACK/REGHAWII/REGWHITE/REGOTH/REGMULT/REGETHNI/
   TBIRTHDT), with entirely synthetic row values, and the output target is
   `work.dem_rc` instead of `trans.dem_rc`. All recoding logic, the format
   definitions, and the two proc freq checks are unmodified from the source. */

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

proc format;
value race 1 = 'Native Alaskan/Amer Ind'
           2 = 'Asian'
		   3 = 'Black/AfricanAmerican'
		   4 = 'Native Hawaii/Pacific Isl'
		   5 = 'White'
		   6 = 'Other race'
		   7 = 'Mixed Race';
value $reop "1" = 'Reoperation';
value $anti "1" = 'Anticoagulation';
value $radi "1" = 'Interventional radiology';
value $obs  "1" = 'Observation';
value diagnosis 1 = "Acute liver failure"
                2 = "Biliary atresia"
                3 = "Other cholestatic liver disease"
                4 = "Metabolic"
                5 = "Malignancy"
                6 = "Autoimmune/Immune-Mediated"
                7 = "Other";
run;

********************************************************************
* Create a modified demographic dataset (add age, race, whether aa or non-aa)
*********************;
data dem_rc;
     set dem;
     TBIRTHDT_M = round(TBIRTHDT*-12/365.25,2);
     array race_ary{7} REGNATIV REGASIAN REGBLACK REGHAWII REGWHITE REGOTH REGMULT;
     race_count = 0;
     do i = 1 to 7;
       if race_ary{i} = "1" then do;
          race_count = race_count + 1;
	      race = i;
	   end;
     end;
     if missing(race) then race = .;
     if race_count > 1 then do;
        race = 7;
        race_multi = 1;
     end;
     else race_multi = .;
	 format race race.;
	 if race in (1,2,4,5,6,7) then aa_cat = 0;
	 else if race = 3 then aa_cat = 1;
	 else aa_cat = .;
     do i = 1 to 7;
	    if race = 7 and race_ary{i} = "1" then
	    race_multi = CAT(race_multi,i);
	 end;
	 if REGETHNI = "3" then REGETHNI = "";
run;
*Check the recoding;
proc freq data= dem_rc;
table REGETHNI race_multi race race*REGNATIV race*REGASIAN race*REGBLACK race*REGHAWII race*REGWHITE race*REGOTH race*REGMULT;
run;
