/* Adapted from Analysis00.sas (yijinxiang777/Portal-Vein-Complications-and-long-term-outcomes)
   Source lines 147-201: the short-term (30-day) follow-up derivation, the
   mirror image of the long-term logic in t002. For each patient (PROJID,
   PROTSEG="A" visits only) it walks the early follow-up records in FASDTTP
   order and, using retain + first./last.-by-group logic, counts visits
   flagging portal vein thrombosis (TPFVCPVT) or stenosis (TPFVCPVS), derives
   pvc_st_type ("pvt"/"pvs"/"both"), and flags hepatic artery thrombosis
   complications (hepatic_st_compli) from TPFVCHAT. Original code read
   `trans.efupage1` via `libname trans "C:\...\In_data"`; here it reads a
   small mock `work.efupage1` dataset with the same columns, and the output
   datasets (short_term, short_term_last) land in WORK. Recoding logic is
   unmodified from the source. */

proc sort data= efupage1;
by PROJID FASDTTP;
run;

data short_term_pre;
    set efupage1;
	if PROTSEG = "A";
run;

data short_term;
    set short_term_pre;
	retain pvt_st_count pvs_st_count hvt_st_count hat_st_count fu_time_st FVC;
	by PROJID;
    if first.PROJID then do pvt_st_count =0; pvs_st_count =0; fu_time_st=FASDTTP;
                            hvt_st_count=0;hat_st_count=0;FVC = TPFVC30; end;
    if FASDTTP = . then fu_time_st = fu_time_st;
	else fu_time_st = FASDTTP;
	if TPFVC30 = . then FVC =FVC;
	else FVC = TPFVC30;
    if TPFVCPVT ="1" then do; pvc_st = 1; pvt_st_count=pvt_st_count+1; pvt_st = 1;
					   end;
    if TPFVCPVS ="1" then do; pvc_st = 1; pvs_st_count=pvs_st_count+1; pvs_st = 1;
					   end;
    if TPFVCHAT = "1" then do; hat_st_count =1; end;
	if last.projid and pvt_st_count > 0 and pvs_st_count >0 then pvc_st_type = "both";
	else if last.projid and pvs_st_count > 0 then pvc_st_type ="pvs";
	else if last.projid and pvt_st_count > 0 then pvc_st_type ="pvt";
    if last.projid and  hat_st_count >0 then hepatic_st_compli = 1;
	else hepatic_st_compli = 0;
	keep PROJID FVC FASDTTP fu_time_st pvc_st pvt_st  pvs_st
	pvt_st_count pvs_st_count pvc_st_type hepatic_st_compli;
run;
proc print data=short_term;
where  missing(fu_time_st);
run;
data short_term_last ;
set short_term;
by PROJID;
if last.projid;
FVC_s = FVC;
keep PROJID pvc_st_type fu_time_st  hepatic_st_compli FVC_s;
run;
proc freq data= short_term_last;
table  pvc_st_type hepatic_st_compli;
run;
proc freq data= short_term;
table  pvt_st pvs_st pvc_st;
run;
