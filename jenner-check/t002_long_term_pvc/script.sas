/* Adapted from Analysis00.sas (yijinxiang777/Portal-Vein-Complications-and-long-term-outcomes)
   Source lines 69-121: the long-term follow-up derivation. For each patient
   (PROJID, PROTSEG="A" visits only) it walks the longitudinal follow-up
   records in ATDATE order and, using retain + first./last.-by-group logic,
   counts how many visits flagged portal vein thrombosis (LTFVCPVT) or portal
   vein stenosis (LTFVCPVS), derives a pvc_lt_type ("pvt"/"pvs"/"both"), and
   flags hepatic artery thrombosis complications (hepatic_lt_compli) from
   LTFVCHAT. Original code read `trans.ltfupage2` via
   `libname trans "C:\...\In_data"`; here it reads a small mock `work.ltfupage2`
   dataset with the same columns, and the two output datasets keep their
   original names (long_term, long_term_last) but land in WORK instead of a
   permanent library. Recoding logic is unmodified from the source. */

proc sort data= ltfupage2;
by PROJID ATDATE;
run;

data long_term_pre;
    set ltfupage2;
	if PROTSEG = "A";
run;
data long_term;
    set long_term_pre;
	by PROJID;
	retain pvt_lt_count pvs_lt_count hvt_lt_count hat_lt_count fu_time_lt FVC;
    if first.PROJID then do pvt_lt_count =0; pvs_lt_count =0;FVC=LTFVC;
                            fu_time_lt=ATDATE;hvt_lt_count=0;hat_lt_count=0; end;
	if ATDATE = . then fu_time_lt = fu_time_lt;
	else fu_time_lt = ATDATE;
	if missing(LTFVC) then FVC =FVC;
	else FVC=LTFVC;
	if LTFVCPVT ="1" then do; pvc_lt = 1; pvt_lt_count=pvt_lt_count+1; pvt_lt = 1;
					   end;
    if LTFVCPVS ="1" then do; pvc_lt = 1;  pvs_lt_count=pvs_lt_count+1;  pvs_lt = 1;
					   end;
    if LTFVCHAT = "1" then do; hat_lt_count =1; end;
    if last.projid and pvt_lt_count > 0 and pvs_lt_count >0 then pvc_lt_type = "both";
	else if last.projid and pvs_lt_count > 0 then pvc_lt_type ="pvs";
	else if last.projid and pvt_lt_count > 0 then pvc_lt_type ="pvt";
    if last.projid and hat_lt_count >0 then hepatic_lt_compli = 1;
	else hepatic_lt_compli = 0;
	keep PROJID FVC ATDATE fu_time_lt pvc_lt_type pvc_lt pvt_lt  pvs_lt
	     pvt_lt_count pvs_lt_count pvc_lt_type hepatic_lt_compli ;
run;
proc print data=long_term;
where  missing(fu_time_lt);
run;
proc freq data=long_term;
table FVC*pvt_lt_count FVC*pvs_lt_count/missing;
run;
data long_term_last;
set long_term;
by PROJID;
if last.projid;
FVC_l = FVC;
keep PROJID pvc_lt_type hepatic_lt_compli fu_time_lt FVC_l;
run;
proc freq data= long_term_last;
table  pvc_lt_type hepatic_lt_compli;
run;
*check the recoding of the variable;
proc freq data= long_term;
table  pvt_lt pvs_lt pvc_lt;
run;
