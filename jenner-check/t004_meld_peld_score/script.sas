/* Adapted from Analysis00.sas (yijinxiang777/Portal-Vein-Complications-and-long-term-outcomes)
   Source lines 5-24 (proc format, needed for the `format diagnosis diagnosis.;`
   / `format donor_race race.;` statements below) and lines 212-302: the `tpp`
   transplant-characteristics derivation. It merges the transplant record with
   the recoded demographic dataset by PROJID, derives donor age, primary
   diagnosis category (via first()/index()/IN-list matching on REGPRDIS),
   donor race (array + IN-list scan), ABO match status, liver/transplant type,
   and then computes the pediatric MELD score (age >= 12 yrs, log-linear
   combination of creatinine/bilirubin/INR) and PELD score (age < 12 yrs,
   log-linear combination of bilirubin/INR/albumin/age indicator) exactly as
   in the source formulas. Original code read `trans.tpp` and `trans.dem_rc`
   via `libname trans "C:\...\In_data"` and wrote the derived `tpp` dataset
   back to that library; here both source libnames are replaced by small
   synthetic work.tpp_raw and work.dem_rc datasets with matching columns
   (dem_rc here is a minimal stand-in, not the full t001 recoding output),
   and the target dataset name (tpp) is kept as WORK. The scoring formulas,
   category logic, and final PROC PRINT/MEANS/FREQ checks are unmodified. */

proc format;
value race 1 = 'Native Alaskan/Amer Ind'
           2 = 'Asian'
		   3 = 'Black/AfricanAmerican'
		   4 = 'Native Hawaii/Pacific Isl'
		   5 = 'White'
		   6 = 'Other race'
		   7 = 'Mixed Race';
value diagnosis 1 = "Acute liver failure"
                2 = "Biliary atresia"
                3 = "Other cholestatic liver disease"
                4 = "Metabolic"
                5 = "Malignancy"
                6 = "Autoimmune/Immune-Mediated"
                7 = "Other";
run;

data tpp;
  merge tpp_raw dem_rc;
   by PROJID;
   if PROTSEG = "A";
   *Donor age;
   donor_age = max(TPPDAGEY*12, TPPDAGEM);
   *Primary diagnosis;
   if first(cats(REGPRDIS))='2' then diagnosis = 1;
   else if index( REGPRDIS, '101') >0 then  diagnosis = 2;
   else if REGPRDIS in ("102",'107') then diagnosis = 3;
   else if REGPRDIS in ('110', '313', '603', '604', '701','702','704','999') then diagnosis =7;
   else if REGPRDIS in ("108",'605') then diagnosis = 6;
   else if first(cats(REGPRDIS))='4' then diagnosis = 5;
   else if first(cats(REGPRDIS))='3' or REGPRDIS in ('111','112','113','888')then diagnosis = 4;
   else diagnosis =.;
   if diagnosis =2 then diagnosis_cat="BA  ";
   else if diagnosis in (1,3,4,5,6,7) then diagnosis_cat="Other";
   else diagnosis_cat ="    ";
   *donor's Race;
        array race_ary{7} TPPDNAT TPPDASIA TPPDBLK TPPDHAWI TPPDWHIT TPPDONRC TPPDMLTR;
     do i = 1 to 7;
       if race_ary{i} in ("1", "99") then donor_race = i;
     end;
	 rename TPPDHISP= dornor_eth;
	 drop i TPPDNAT TPPDASIA TPPDBLK TPPDHAWI TPPDWHIT TPPDONRC TPPDMLTR;
	 format donor_race race.;
   *abo macthing;
   if TPPDBTYP=REGBLOOD and REGBLOOD~="" then abo_match = "Indentical  ";else
   if TPPDBTYP~=REGBLOOD and not missing(REGBLOOD) and not missing(TPPDBTYP) then abo_match="Incompatible";
   else abo_match ="      ";
   *liver type;
   *TPPPROCT 1=Whole liver, 2=Partial liver, remainder not transplanted or living transplant, 3=Split liver, 9=Unknown;
   *TPSDNRTY 1=Deceased- Brain Death, 2=Deceased- Donation after Cardiac Death (DCD), 3=Living, 9=Unknown;
   if TPPPROCT = "1" then liver_type = "Whole            "; else
   if TPPPROCT = "3" then liver_type = "Split            "; else
   if TPPPROCT = "2" and TPSDNRTY in ("1","2","3") then liver_type ="partial_Deceased"; else
   if TPPPROCT = "2" and TPSDNRTY in ("4") then liver_type ="partial_living"; else
   if TPPPROCT = "2"  then liver_type ="partial_unknown"; else
   liver_type ="    ";
   if TPPPROCT = "1" then transplant_type = "Whole             ";
   else if TPPPROCT in ("2" "3") then transplant_type = "split/reduced/live";
   if TPSDNRTY in ("4") then donor_live = "Living ";
   else if TPSDNRTY in ("1","3","2") then donor_live ="Deceased";
   *MELD Score calculation;
   *MELD Score = 0.957 x Loge(creatinine mg/dL)
                  + 0.378 x Loge(bilirubin mg/dL)
                  + 1.120 x Loge(INR) + 0.6431;
   if TBIRTHDT_M >= 144 then do;
     if TPPSRCRE = 0 then creatinine =.;
     else if 0 < TPPSRCRE < 1 then creatinine = 1;
	 else if TPPSRCRE > 4 or TPPDTEST = "1" then creatinine = 4;
     else creatinine = TPPSRCRE;
	 if TPPTOBIL = 0 or TPPTOBIL >10 then bilirubin =.;
	 else if 0 < TPPTOBIL < 1 then bilirubin = 1;
     else bilirubin = TPPTOBIL;
	 if TPPINR = 0 then TPPINR = .;
     meld_cal = round(10*(0.957 * log(creatinine) + 0.378 * log(bilirubin)
                + 1.12 * log(TPPINR) + 0.6431),1);
     end;
   *PELD Score calculation;
   *PELD Score = 0.480 x Loge(bilirubin mg/dL) bilirubin
                 + 1.857 x Loge(INR) TPPINR
                 - 0.687 x Loge(albumin g/dL) TPPALB
                 + 0.436 if the patient is less than 1 year old;
     if TBIRTHDT_M < 144 then do;
     if TPPALB = 0 or TPPALB >10 then albumin =.;
     else if 0 < TPPALB < 1 then albumin = 1;
     else albumin = TPPALB;
	 if TPPTOBIL = 0 or TPPTOBIL >10 then bilirubin =.;
     else if 0 < TPPTOBIL < 1 then bilirubin = 1;
     else bilirubin = TPPTOBIL;
	 if 0 < TBIRTHDT_M < 12 or (TBIRTHDT_M < 24 and (TBIRTHDT_M*30 + ELSTDTTP)< 365.25)
 then age_ind = 1;
	 else if TBIRTHDT_M =. then age_ind = .;
	 else age_ind = 0;
	 if TPPINR = 0 then TPPINR = .;
     peld_cal = round(10*(0.480 * log(bilirubin) +
                + 1.857 * log(TPPINR) - 0.687 * log(albumin) + 0.436 * age_ind),1);
	 if peld_cal <-10 then peld_cal=.;
     end;
     /*Create bilirubin for control*/
	 if 0<bilirubin <2 then bilirubin_cat = "<2 ";
	 else if 2<=bilirubin =<6 then bilirubin_cat = "2-6";
	 else if 6<bilirubin then bilirubin_cat = ">6";
     format diagnosis diagnosis.;
run;
proc print data =tpp;
where peld_cal <-10 and peld_cal ~=.;
var meld_cal TBIRTHDT_M TPPALB albumin peld_cal TPPTOBIL bilirubin peld_cal TPPINR;
run;
proc means data =tpp mean std q1 median q3 min max;
var TPSTWIT TPSTCITH TPPTCITM;
run;
proc freq data = tpp;
table diagnosis_cat REGPRDIS*diagnosis liver_type*TPPPROCT liver_type*TPSDNRTY/missing;
run;
proc freq data = tpp;
table diagnosis REGPRDIS abo_match liver_type bilirubin_cat transplant_type/missing;
run;
