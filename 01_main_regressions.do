* ==============================================================
* Main Regression: Jio/BharatNet Effect on Education Outcomes
* ==============================================================


clear all
set more off

use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear

label variable year_numeric "Academic year (start year)"

duplicates report state_district year_numeric
duplicates list state_district year_numeric if _N > 1

xtset district_id year_numeric

count if year_numeric <= 2021 & (transition_rate_8to9 < 0.5 | transition_rate_8to9 > 1.2) & transition_rate_8to9 < .
display "Transition-rate observations trimmed as implausible (outside [0.5, 1.2], window <=2021): " r(N)

* --------------------------------------------------------------
*  MAIN REGRESSION -- TOTAL ENROLMENT (log)
* --------------------------------------------------------------
reghdfe log_total_enrolment bharatnet_x_post if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
estadd local othercontrols "No", replace
eststo model4_no_controls

reghdfe transition_rate_8to9 bharatnet_x_post ///
    if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
estadd local othercontrols "No", replace
eststo model5_transition_none

reghdfe log_total_enrolment bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
estadd local othercontrols "Yes", replace
eststo model1_enrolment

reghdfe transition_rate_8to9 bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
estadd local othercontrols "Yes", replace
eststo model2_transition

esttab model4_no_controls model5_transition_none model1_enrolment model2_transition, ///
    keep(bharatnet_x_post nightlights_log_mean) ///
    se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label ///
    title("Table 1: Effect of BharatNet Exposure x Post-Jio on Education Outcomes") ///
    mtitles("Enrolment: None" "Transition: None" "Enrolment: Full" "Transition: Full") ///
    coeflabels(bharatnet_x_post "BharatNet Exposure x Post-2016" ///
               nightlights_log_mean "Nightlights (log mean)") ///
    stats(othercontrols N r2_within, ///
          labels("Other Controls (Census, x Year FE)" "Observations" "Within R-squared") ///
          fmt(%s %9.0f %9.3f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Transition-rate columns additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "District and year fixed effects included in all specifications." ///
             "Other Controls = literacy rate, urbanization rate, SC share, and ST share" ///
             "(2011 Census), each interacted with year fixed effects.")

esttab model4_no_controls model5_transition_none model1_enrolment model2_transition ///
    using "C:\dissertation Data\results\Table1_Pooled_Results.rtf", replace ///
    keep(bharatnet_x_post nightlights_log_mean) ///
    se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label ///
    title("Table 1: Effect of BharatNet Exposure x Post-Jio on Education Outcomes") ///
    mtitles("Enrolment: None" "Transition: None" "Enrolment: Full" "Transition: Full") ///
    coeflabels(bharatnet_x_post "BharatNet Exposure x Post-2016" ///
               nightlights_log_mean "Nightlights (log mean)") ///
    stats(othercontrols N r2_within, ///
          labels("Other Controls (Census, x Year FE)" "Observations" "Within R-squared") ///
          fmt(%s %9.0f %9.3f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Transition-rate columns additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "District and year fixed effects included in all specifications." ///
             "Other Controls = literacy rate, urbanization rate, SC share, and ST share" ///
             "(2011 Census), each interacted with year fixed effects.")

display "Regression complete. Results saved to C:\dissertation Data\results\Table1_Pooled_Results.rtf"



			 ************latex*********
esttab model4_no_controls model5_transition_none model1_enrolment model2_transition ///
    using "C:\dissertation Data\results\Table1_Pooled_Results.tex", replace ///
    keep(bharatnet_x_post nightlights_log_mean) ///
    se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label booktabs ///
    title("Effect of BharatNet Exposure x Post-Jio on Education Outcomes") ///
    mtitles("Enrolment: None" "Transition: None" "Enrolment: Full" "Transition: Full") ///
    coeflabels(bharatnet_x_post "BharatNet Exposure x Post-2016" ///
               nightlights_log_mean "Nightlights (log mean)") ///
    stats(othercontrols N r2_within, ///
          labels("Other Controls (Census, x Year FE)" "Observations" "Within R-squared") ///
          fmt(%s %9.0f %9.3f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Transition-rate columns additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "District and year fixed effects included in all specifications." ///
             "Other Controls = literacy rate, urbanization rate, SC share, and ST share" ///
             "(2011 Census), each interacted with year fixed effects.")
			 
			 
			 
* ==============================================================
* Event Study: Table 2 (TeX + RTF) and Figure 1a/1b
* ==============================================================


clear all
set more off

global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear


xtset district_id year_numeric

* --------------------------------------------------------------
* BUILD EVENT-STUDY INTERACTIONS
* --------------------------------------------------------------
local eventyears 2013 2014 2016 2017 2018 2019 2020 2021
foreach y of local eventyears {
    capture drop inter_`y'
    generate inter_`y' = (year_numeric == `y') * phase1_share
}

* --------------------------------------------------------------
* EVENT STUDY -- TOTAL ENROLMENT (window: 2013-14 to 2021-22, untrimmed)
* --------------------------------------------------------------
reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)

matrix rtable_enrol = r(table)
local n_enrol = e(N)

capture confirm variable inter_2015
if _rc == 0 {
    display as error "UNEXPECTED (enrolment): inter_2015 exists as a variable. Investigate before trusting Figure 1a."
}
else {
    display as text "OK (enrolment): inter_2015 does not exist -- 2015 cannot appear in results."
}

display "Joint test: are 2013-14 and 2014-15 coefficients jointly zero (total enrolment)?"
test inter_2013 inter_2014

foreach y of local eventyears {
    capture local b_enrol_`y' = _b[inter_`y']
    capture local se_enrol_`y' = _se[inter_`y']
    capture local p_enrol_`y' = rtable_enrol["pvalue","inter_`y'"]
    if "`b_enrol_`y''" == "" | "`se_enrol_`y''" == "" | "`p_enrol_`y''" == "" {
        local b_enrol_`y' = .
        local se_enrol_`y' = .
        local p_enrol_`y' = 1
    }
}

coefplot, keep(inter_*) vertical ///
    yline(0, lcolor(red)) xline(2.5, lpattern(dash) lcolor(gray)) ///
    coeflabels(inter_2013 = "2013-14" ///
               inter_2014 = "2014-15" ///
               inter_2016 = "2016-17" ///
               inter_2017 = "2017-18" ///
               inter_2018 = "2018-19" ///
               inter_2019 = "2019-20" ///
               inter_2020 = "2020-21" ///
               inter_2021 = "2021-22") xlabel(, angle(45) labsize(small)) ///
    title("Figure 1a: Event Study - Total Enrolment") ///
    xtitle("Academic Year") ytitle("Coefficient (BharatNet x Year)") ///
    note("Base year (omitted) = 2015-16. Sample restricted to 2013-14 to 2021-22" ///
         "(2022-23/2023-24 excluded: UDISE+ methodology change, SDMIS). Bars show 95% CIs.") ///
    graphregion(color(white)) bgcolor(white)
graph export "$OUT\Figure1a_EventStudy_Enrolment.png", replace width(1400) height(900)

* --------------------------------------------------------------
* TRIM COUNT for transition rate 
count if year_numeric <= 2021 & (transition_rate_8to9 < 0.5 | transition_rate_8to9 > 1.2) & transition_rate_8to9 < .
display "Transition-rate observations trimmed as implausible (outside [0.5, 1.2], window <=2021): " r(N)

* --------------------------------------------------------------
* EVENT STUDY
reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t2_trans_trim

matrix rtable_trans = r(table)
local n_trans = e(N)

capture confirm variable inter_2015
if _rc == 0 {
    display as error "UNEXPECTED (transition rate): inter_2015 exists as a variable. Investigate before trusting Figure 1b."
}
else {
    display as text "OK (transition rate): inter_2015 does not exist -- 2015 cannot appear in results."
}

display "Joint test: are 2013-14 and 2014-15 coefficients jointly zero (transition rate, TRIMMED)?"
test inter_2013 inter_2014
local F_trim = r(F)
local p_trim = r(p)

foreach y of local eventyears {
    capture local b_trans_`y' = _b[inter_`y']
    capture local se_trans_`y' = _se[inter_`y']
    capture local p_trans_`y' = rtable_trans["pvalue","inter_`y'"]
    if "`b_trans_`y''" == "" | "`se_trans_`y''" == "" | "`p_trans_`y''" == "" {
        local b_trans_`y' = .
        local se_trans_`y' = .
        local p_trans_`y' = 1
    }
}

coefplot, keep(inter_*) vertical ///
    yline(0, lcolor(red)) xline(2.5, lpattern(dash) lcolor(gray)) ///
    coeflabels(inter_2013 = "2013-14" ///
               inter_2014 = "2014-15" ///
               inter_2016 = "2016-17" ///
               inter_2017 = "2017-18" ///
               inter_2018 = "2018-19" ///
               inter_2019 = "2019-20" ///
               inter_2020 = "2020-21" ///
               inter_2021 = "2021-22") xlabel(, angle(45) labsize(small)) ///
    title("Figure 1b: Event Study - Class 8 to 9 Transition Rate") ///
    xtitle("Academic Year") ytitle("Coefficient (BharatNet x Year)") ///
    note("Base year (omitted) = 2015-16. Sample restricted to 2013-14 to 2021-22" ///
         "(2022-23/2023-24 excluded: UDISE+ methodology change, SDMIS)." ///
         "Additionally excludes district-years with transition_rate_8to9 outside [0.5, 1.2]" ///
         "(implausible ratios from small class8/class9 denominators). Bars show 95% CIs.") ///
    graphregion(color(white)) bgcolor(white)
graph export "$OUT\Figure1b_EventStudy_Transition.png", replace width(1400) height(900)


capture program drop addstars
program define addstars, rclass
    args p
    local stars ""
    if `p' < 0.01 {
        local stars "***"
    }
    else if `p' < 0.05 {
        local stars "**"
    }
    else if `p' < 0.10 {
        local stars "*"
    }
    return local stars "`stars'"
end

file open texfile using "$OUT\Table2_EventStudy_Results.tex", write replace
file write texfile "\begin{table}[H]" _n
file write texfile "\centering" _n
file write texfile "\caption{Event Study Coefficients: BharatNet Exposure x Year}" _n
file write texfile "\begin{tabular}{lcc}" _n
file write texfile "\toprule" _n
file write texfile " & (1) & (2) \\" _n
file write texfile " & Total Enrolment & Transition Rate \\" _n
file write texfile "\midrule" _n

foreach y of local eventyears {
    if `b_enrol_`y'' == . & `b_trans_`y'' == . {
        continue
    }

    addstars `p_enrol_`y''
    local star_e = trim("`r(stars)'")
    addstars `p_trans_`y''
    local star_t = trim("`r(stars)'")

    local ylabel ""
    if "`y'" == "2013" local ylabel "2013-14"
    if "`y'" == "2014" local ylabel "2014-15"
    if "`y'" == "2016" local ylabel "2016-17"
    if "`y'" == "2017" local ylabel "2017-18"
    if "`y'" == "2018" local ylabel "2018-19"
    if "`y'" == "2019" local ylabel "2019-20"
    if "`y'" == "2020" local ylabel "2020-21"
    if "`y'" == "2021" local ylabel "2021-22"

    local be_fmt = trim("`: display %9.4f `b_enrol_`y'''")
    local bt_fmt = trim("`: display %9.4f `b_trans_`y'''")
    local se_e_fmt = trim("`: display %9.4f `se_enrol_`y'''")
    local se_t_fmt = trim("`: display %9.4f `se_trans_`y'''")
    if `b_enrol_`y'' == . {
        local be_fmt "--"
        local se_e_fmt "--"
        local star_e ""
    }
    if `b_trans_`y'' == . {
        local bt_fmt "--"
        local se_t_fmt "--"
        local star_t ""
    }

    file write texfile "`ylabel' & `be_fmt'`star_e' & `bt_fmt'`star_t' \\" _n
    file write texfile " & (`se_e_fmt') & (`se_t_fmt') \\" _n
}

file write texfile "\midrule" _n
file write texfile "Observations & `n_enrol' & `n_trans' \\" _n
file write texfile "\bottomrule" _n
file write texfile "\end{tabular}" _n
file write texfile "" _n
file write texfile "\vspace{0.2cm}" _n
file write texfile "\begin{minipage}{\textwidth}" _n
file write texfile "\footnotesize" _n
file write texfile "Base year (omitted): 2015-16. Sample restricted to 2013-14--2021-22 (2022-23/2023-24 excluded due to the UDISE+ SDMIS methodology change). Column (2) additionally excludes district-years with an implausible transition rate (outside [0.5, 1.2]), likely reflecting small-denominator measurement error in class 8/9 counts rather than genuine transition behavior -- see Table 2-Appendix for the untrimmed comparison. Standard errors clustered at district level in parentheses.\\" _n
file write texfile "Census controls (literacy, urbanization, SC share, ST share) and nightlights included but omitted for brevity.\\" _n
file write texfile "-- indicates the coefficient could not be estimated for this outcome/year.\\" _n
file write texfile "* p \$<\$ 0.10, ** p \$<\$ 0.05, *** p \$<\$ 0.01" _n
file write texfile "\end{minipage}" _n
file write texfile "\end{table}" _n
file close texfile

display "Saved: $OUT\Table2_EventStudy_Results.tex"

* --------------------------------------------------------------
* .RTF FILE 
* --------------------------------------------------------------
file open rtffile using "$OUT\Table2_EventStudy_Results.rtf", write replace
file write rtffile "{\rtf1\ansi\deff0" _n
file write rtffile "{\b Table 2: Event Study Coefficients (BharatNet Exposure x Year)}\par\par" _n

local bordercells "\clbrdrt\brdrs\brdrw10\clbrdrl\brdrs\brdrw10\clbrdrb\brdrs\brdrw10\clbrdrr\brdrs\brdrw10"

file write rtffile "\trowd `bordercells'\cellx2200 `bordercells'\cellx4700 `bordercells'\cellx7200" _n
file write rtffile "\intbl\qc Year\cell\qc Total Enrolment\cell\qc Transition Rate\cell\row" _n

foreach y of local eventyears {
    local ylabel ""
    if "`y'" == "2013" local ylabel "2013-14"
    if "`y'" == "2014" local ylabel "2014-15"
    if "`y'" == "2016" local ylabel "2016-17"
    if "`y'" == "2017" local ylabel "2017-18"
    if "`y'" == "2018" local ylabel "2018-19"
    if "`y'" == "2019" local ylabel "2019-20"
    if "`y'" == "2020" local ylabel "2020-21"
    if "`y'" == "2021" local ylabel "2021-22"

    if `b_enrol_`y'' == . & `b_trans_`y'' == . {
        continue
    }

    addstars `p_enrol_`y''
    local star_e = trim("`r(stars)'")
    addstars `p_trans_`y''
    local star_t = trim("`r(stars)'")

    local be_fmt = trim("`: display %9.4f `b_enrol_`y'''")
    local bt_fmt = trim("`: display %9.4f `b_trans_`y'''")
    local se_e_fmt = trim("`: display %9.4f `se_enrol_`y'''")
    local se_t_fmt = trim("`: display %9.4f `se_trans_`y'''")
    if `b_enrol_`y'' == . {
        local be_fmt "--"
        local se_e_fmt "--"
        local star_e ""
    }
    if `b_trans_`y'' == . {
        local bt_fmt "--"
        local se_t_fmt "--"
        local star_t ""
    }

    file write rtffile "\trowd `bordercells'\cellx2200 `bordercells'\cellx4700 `bordercells'\cellx7200" _n
    file write rtffile "\intbl\qc `ylabel'\cell\qc `be_fmt'`star_e' (`se_e_fmt')\cell\qc `bt_fmt'`star_t' (`se_t_fmt')\cell\row" _n
}

file write rtffile "\trowd `bordercells'\cellx2200 `bordercells'\cellx4700 `bordercells'\cellx7200" _n
file write rtffile "\intbl\qc Observations\cell\qc `n_enrol'\cell\qc `n_trans'\cell\row" _n
file write rtffile "\par Base year (omitted): 2015-16. Sample restricted to 2013-14--2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change).\par" _n
file write rtffile "Column (2) additionally excludes district-years with implausible transition rates (outside [0.5, 1.2]) -- see Table 2-Appendix for the untrimmed comparison.\par" _n
file write rtffile "Standard errors clustered at district level.\par" _n
file write rtffile "Census controls and nightlights included but omitted for brevity.\par" _n
file write rtffile "-- indicates the coefficient could not be estimated for this outcome/year.\par" _n
file write rtffile "* p<0.10, ** p<0.05, *** p<0.01" _n
file write rtffile "}" _n
file close rtffile

display "Saved: $OUT\Table2_EventStudy_Results.rtf"

* ==============================================================
* TABLE 2-APPENDIX: SENSITIVITY OF TRANSITION-RATE RESULTS

* ==============================================================
reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t2_trans_full

display "Joint test: are 2013-14 and 2014-15 coefficients jointly zero (transition rate, FULL SAMPLE)?"
test inter_2013 inter_2014
local F_full = r(F)
local p_full = r(p)

local note_pretrend = "Joint pre-trend test (2013-14 & 2014-15): trimmed F(2,590)=" + trim("`: display %9.2f `F_trim''") + ", p=" + trim("`: display %9.3f `p_trim''") + "; full sample F=" + trim("`: display %9.2f `F_full''") + ", p=" + trim("`: display %9.3f `p_full''") + "."

esttab t2_trans_trim t2_trans_full ///
    using "$OUT\Table2_Appendix_TrimSensitivity.tex", replace ///
    keep(inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021) ///
    se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label booktabs ///
    title("Table 2-Appendix: Transition Rate Event Study, Trimmed vs. Full Sample") ///
    mtitles("Trimmed (primary)" "Full sample") ///
    coeflabels(inter_2013 "2013-14" inter_2014 "2014-15" inter_2016 "2016-17" inter_2017 "2017-18" ///
               inter_2018 "2018-19" inter_2019 "2019-20" inter_2020 "2020-21" inter_2021 "2021-22") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Trimmed column excludes district-years with transition_rate_8to9 outside [0.5, 1.2]." ///
             "`note_pretrend'" ///
             "Census controls and nightlights included but omitted for brevity.")
esttab t2_trans_trim t2_trans_full ///
    using "$OUT\Table2_Appendix_TrimSensitivity.rtf", replace ///
    keep(inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021) ///
    se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label ///
    title("Table 2-Appendix: Transition Rate Event Study, Trimmed vs. Full Sample") ///
    mtitles("Trimmed (primary)" "Full sample") ///
    coeflabels(inter_2013 "2013-14" inter_2014 "2014-15" inter_2016 "2016-17" inter_2017 "2017-18" ///
               inter_2018 "2018-19" inter_2019 "2019-20" inter_2020 "2020-21" inter_2021 "2021-22") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level." ///
             "Trimmed column excludes district-years with transition_rate_8to9 outside [0.5, 1.2]." ///
             "`note_pretrend'" ///
             "Census controls and nightlights included but omitted for brevity.")

display "Saved: $OUT\Table2_Appendix_TrimSensitivity.tex / .rtf"
display "`note_pretrend'"

* ==============================================================
* Table 5: Heterogeneity by Social Category (SC, ST, General)
* Table 6: Heterogeneity by Gender (Boys, Girls)
* Post-2019 cutoff (spike identified at 2019-20 in the event study)
* ==============================================================

clear all
set more off
global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

use "C:\dissertation Data\CLEAN FILES\regression_dataset_heterogeneity.dta", clear

capture drop state_id
encode state, generate(state_id)
capture drop state_district
generate state_district = state + "_" + district
capture drop district_id
encode state_district, generate(district_id)
capture drop year_numeric
generate year_numeric = real(substr(year, 1, 4))
xtset district_id year_numeric

capture drop post_late
generate post_late = (year_numeric >= 2019)
capture drop bharatnet_x_late
generate bharatnet_x_late = phase1_share * post_late

capture confirm variable post
if _rc {
    generate post = (year_numeric >= 2016)
}
capture confirm variable bharatnet_x_post
if _rc {
    generate bharatnet_x_post = phase1_share * post
}

* --------------------------------------------------------------
* DATA QUALITY FIX 1: General-category DISE construction issue
* --------------------------------------------------------------
count if inlist(year_numeric, 2013, 2014) & !missing(enrolment_general)
display "General-category observations set to missing by the 2013-14/2014-15 exclusion: " r(N)
count if inlist(year_numeric, 2013, 2014) & enrolment_general < 0
display "  ...of which were actually negative (the rest in these two years were fine, excluded anyway): " r(N)
foreach v of varlist enrolment_general log_enrolment_general transition_general {
    replace `v' = . if inlist(year_numeric, 2013, 2014)
}

* --------------------------------------------------------------
* DATA QUALITY FIX 2: transition-rate trim, [0.5, 1.2]
* --------------------------------------------------------------
foreach v of varlist transition_sc transition_st transition_general transition_boys transition_girls {
    count if (`v' < 0.5 | `v' > 1.2) & `v' < .
    display "Trimmed as implausible (outside [0.5, 1.2]): `v' -- " r(N) " observations"
}

* --------------------------------------------------------------
* TABLE 5: HETEROGENEITY BY SOCIAL CATEGORY
* --------------------------------------------------------------
reghdfe log_enrolment_sc bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5_enrol_sc

reghdfe log_enrolment_st bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5_enrol_st

reghdfe log_enrolment_general bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5_enrol_general

reghdfe transition_sc bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_sc >= 0.5 & transition_sc <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5_trans_sc

reghdfe transition_st bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_st >= 0.5 & transition_st <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5_trans_st

reghdfe transition_general bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_general >= 0.5 & transition_general <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5_trans_general

esttab t5_enrol_sc t5_enrol_st t5_enrol_general t5_trans_sc t5_trans_st t5_trans_general ///
    using "$OUT\Table5_Heterogeneity_Category_Post2019.tex", replace ///
    keep(bharatnet_x_late) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label booktabs ///
    title("Table 5: Heterogeneity by Social Category (BharatNet x Post-2019)") ///
    mtitles("Enrol: SC" "Enrol: ST" "Enrol: Gen" "Trans: SC" "Trans: ST" "Trans: Gen") ///
    coeflabels(bharatnet_x_late "BharatNet Exposure x Post-2019") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Post-2019 dummy used given the effect is concentrated at 2019-20 in the main event study;" ///
             "control group includes 2016-17 through 2018-19, found null in that specification." ///
             "General-category outcomes (col. 3, 6) additionally exclude 2013-14 and 2014-15," ///
             "years where DISE's General = Total-SC-ST-OBC construction produced negative values." ///
             "Transition-rate columns (4-6) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

esttab t5_enrol_sc t5_enrol_st t5_enrol_general t5_trans_sc t5_trans_st t5_trans_general ///
    using "$OUT\Table5_Heterogeneity_Category_Post2019.rtf", replace ///
    keep(bharatnet_x_late) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label ///
    title("Table 5: Heterogeneity by Social Category (BharatNet x Post-2019)") ///
    mtitles("Enrol: SC" "Enrol: ST" "Enrol: Gen" "Trans: SC" "Trans: ST" "Trans: Gen") ///
    coeflabels(bharatnet_x_late "BharatNet Exposure x Post-2019") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Post-2019 dummy used given the effect is concentrated at 2019-20 in the main event study." ///
             "General-category outcomes (col. 3, 6) additionally exclude 2013-14 and 2014-15," ///
             "years where DISE's General = Total-SC-ST-OBC construction produced negative values." ///
             "Transition-rate columns (4-6) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

display "Table 5 (Category Heterogeneity, Post-2019) complete."

* --------------------------------------------------------------
* TABLE 6: HETEROGENEITY BY GENDER
* --------------------------------------------------------------
reghdfe log_enrolment_boys bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6_enrol_boys

reghdfe log_enrolment_girls bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6_enrol_girls

reghdfe transition_boys bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_boys >= 0.5 & transition_boys <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6_trans_boys

reghdfe transition_girls bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_girls >= 0.5 & transition_girls <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6_trans_girls

esttab t6_enrol_boys t6_enrol_girls t6_trans_boys t6_trans_girls ///
    using "$OUT\Table6_Heterogeneity_Gender_Post2019.tex", replace ///
    keep(bharatnet_x_late) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label booktabs ///
    title("Table 6: Heterogeneity by Gender (BharatNet x Post-2019)") ///
    mtitles("Enrol: Boys" "Enrol: Girls" "Trans: Boys" "Trans: Girls") ///
    coeflabels(bharatnet_x_late "BharatNet Exposure x Post-2019") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Post-2019 dummy used given the effect is concentrated at 2019-20 in the main event study." ///
             "Transition-rate columns (3-4) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

esttab t6_enrol_boys t6_enrol_girls t6_trans_boys t6_trans_girls ///
    using "$OUT\Table6_Heterogeneity_Gender_Post2019.rtf", replace ///
    keep(bharatnet_x_late) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label ///
    title("Table 6: Heterogeneity by Gender (BharatNet x Post-2019)") ///
    mtitles("Enrol: Boys" "Enrol: Girls" "Trans: Boys" "Trans: Girls") ///
    coeflabels(bharatnet_x_late "BharatNet Exposure x Post-2019") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Post-2019 dummy used given the effect is concentrated at 2019-20 in the main event study." ///
             "Transition-rate columns (3-4) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

display "Table 6 (Gender Heterogeneity, Post-2019) complete."
* ==============================================================
* COMPARISON: SAME HETEROGENEITY TABLES USING POOLED POST-2016
* ==============================================================

* --------------------------------------------------------------
* TABLE 5b: CATEGORY HETEROGENEITY, POST-2016
* --------------------------------------------------------------
reghdfe log_enrolment_sc bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5b_enrol_sc

reghdfe log_enrolment_st bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5b_enrol_st

reghdfe log_enrolment_general bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5b_enrol_general

reghdfe transition_sc bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_sc >= 0.5 & transition_sc <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5b_trans_sc

reghdfe transition_st bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_st >= 0.5 & transition_st <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5b_trans_st

reghdfe transition_general bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_general >= 0.5 & transition_general <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t5b_trans_general

esttab t5b_enrol_sc t5b_enrol_st t5b_enrol_general t5b_trans_sc t5b_trans_st t5b_trans_general ///
    using "$OUT\Table5b_Heterogeneity_Category_Post2016.tex", replace ///
    keep(bharatnet_x_post) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label booktabs ///
    title("Table 5b: Heterogeneity by Social Category (BharatNet x Post-2016)") ///
    mtitles("Enrol: SC" "Enrol: ST" "Enrol: Gen" "Trans: SC" "Trans: ST" "Trans: Gen") ///
    coeflabels(bharatnet_x_post "BharatNet Exposure x Post-2016") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "General-category outcomes (col. 3, 6) additionally exclude 2013-14 and 2014-15," ///
             "years where DISE's General = Total-SC-ST-OBC construction produced negative values." ///
             "Transition-rate columns (4-6) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

esttab t5b_enrol_sc t5b_enrol_st t5b_enrol_general t5b_trans_sc t5b_trans_st t5b_trans_general ///
    using "$OUT\Table5b_Heterogeneity_Category_Post2016.rtf", replace ///
    keep(bharatnet_x_post) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label ///
    title("Table 5b: Heterogeneity by Social Category (BharatNet x Post-2016)") ///
    mtitles("Enrol: SC" "Enrol: ST" "Enrol: Gen" "Trans: SC" "Trans: ST" "Trans: Gen") ///
    coeflabels(bharatnet_x_post "BharatNet Exposure x Post-2016") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "General-category outcomes (col. 3, 6) additionally exclude 2013-14 and 2014-15," ///
             "years where DISE's General = Total-SC-ST-OBC construction produced negative values." ///
             "Transition-rate columns (4-6) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

display "Table 5b (Category, Post-2016) complete."

* --------------------------------------------------------------
* TABLE 6b: GENDER HETEROGENEITY, POST-2016
* --------------------------------------------------------------
reghdfe log_enrolment_boys bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6b_enrol_boys

reghdfe log_enrolment_girls bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6b_enrol_girls

reghdfe transition_boys bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_boys >= 0.5 & transition_boys <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6b_trans_boys

reghdfe transition_girls bharatnet_x_post ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_girls >= 0.5 & transition_girls <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
eststo t6b_trans_girls

esttab t6b_enrol_boys t6b_enrol_girls t6b_trans_boys t6b_trans_girls ///
    using "$OUT\Table6b_Heterogeneity_Gender_Post2016.tex", replace ///
    keep(bharatnet_x_post) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label booktabs ///
    title("Table 6b: Heterogeneity by Gender (BharatNet x Post-2016)") ///
    mtitles("Enrol: Boys" "Enrol: Girls" "Trans: Boys" "Trans: Girls") ///
    coeflabels(bharatnet_x_post "BharatNet Exposure x Post-2016") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level in parentheses." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Transition-rate columns (3-4) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

esttab t6b_enrol_boys t6b_enrol_girls t6b_trans_boys t6b_trans_girls ///
    using "$OUT\Table6b_Heterogeneity_Gender_Post2016.rtf", replace ///
    keep(bharatnet_x_post) se star(* 0.10 ** 0.05 *** 0.01) b(%9.4f) se(%9.4f) label ///
    title("Table 6b: Heterogeneity by Gender (BharatNet x Post-2016)") ///
    mtitles("Enrol: Boys" "Enrol: Girls" "Trans: Boys" "Trans: Girls") ///
    coeflabels(bharatnet_x_post "BharatNet Exposure x Post-2016") ///
    stats(N, labels("Observations") fmt(%9.0f)) ///
    addnotes("Standard errors clustered at district level." ///
             "Sample: 2013-14 to 2021-22 (2022-23/2023-24 excluded, UDISE+ SDMIS methodology change)." ///
             "Transition-rate columns (3-4) additionally exclude district-years with an implausible" ///
             "transition rate (outside [0.5, 1.2])." ///
             "Census controls and nightlights included but omitted for brevity.")

display "Table 6b (Gender, Post-2016) complete."


* ==============================================================
* Table 3: Robustness Check - Excluding AP, Telangana, Delhi
* ==============================================================


clear all
set more off

global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear


capture confirm variable state_id
if _rc {
    encode state, generate(state_id)
}

capture confirm variable state_district
if _rc {
    generate state_district = state + "_" + district
}

capture confirm variable district_id
if _rc {
    encode state_district, generate(district_id)
}

capture confirm variable year_numeric
if _rc {
    generate year_numeric = real(substr(year, 1, 4))
    label variable year_numeric "Academic year (start year)"
}

xtset district_id year_numeric

drop if inlist(state, "ANDHRA PRADESH", "TELANGANA", "DELHI")


local eventyears 2013 2014 2016 2017 2018 2019 2020 2021
foreach y of local eventyears {
    capture drop inter_`y'
    generate inter_`y' = (year_numeric == `y') * phase1_share
}


capture program drop addstars
program define addstars, rclass
    args p
    local stars ""
    if `p' < 0.01 {
        local stars "***"
    }
    else if `p' < 0.05 {
        local stars "**"
    }
    else if `p' < 0.10 {
        local stars "*"
    }
    return local stars "`stars'"
end

* --------------------------------------------------------------
* ENROLMENT
* --------------------------------------------------------------
reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)

matrix rtable_enrol = r(table)
local n_enrol = e(N)

capture confirm variable inter_2015
if _rc == 0 {
    display as error "UNEXPECTED (enrolment, robustness sample): inter_2015 exists. Investigate before trusting Figure 2a."
}
else {
    display as text "OK (enrolment, robustness sample): inter_2015 does not exist."
}

display "Joint test (excl. AP/Telangana/Delhi): are 2013-14 and 2014-15 jointly zero (enrolment)?"
test inter_2013 inter_2014

foreach y of local eventyears {
    capture local b_enrol_`y' = _b[inter_`y']
    capture local se_enrol_`y' = _se[inter_`y']
    capture local p_enrol_`y' = rtable_enrol["pvalue","inter_`y'"]
    if "`b_enrol_`y''" == "" | "`se_enrol_`y''" == "" | "`p_enrol_`y''" == "" {
        local b_enrol_`y' = .
        local se_enrol_`y' = .
        local p_enrol_`y' = 1
    }
}

coefplot, keep(inter_*) vertical ///
    yline(0, lcolor(red)) xline(2.5, lpattern(dash) lcolor(gray)) ///
    coeflabels(inter_2013 = "2013-14" ///
               inter_2014 = "2014-15" ///
               inter_2016 = "2016-17" ///
               inter_2017 = "2017-18" ///
               inter_2018 = "2018-19" ///
               inter_2019 = "2019-20" ///
               inter_2020 = "2020-21" ///
               inter_2021 = "2021-22") xlabel(, angle(45) labsize(small)) ///
    title("Figure 2a: Robustness (Excl. AP/Telangana/Delhi) - Enrolment") ///
    xtitle("Academic Year") ytitle("Coefficient (BharatNet x Year)") ///
    note("Base year (omitted) = 2015-16. Sample: 2013-14 to 2021-22.") ///
    graphregion(color(white)) bgcolor(white)
graph export "$OUT\Figure2a_Robustness_Enrolment.png", replace width(1400) height(900)

* --------------------------------------------------------------
* TRANSITION RATE -- trimmed to [0.5, 1.2], matching Table 2's primary spec
* --------------------------------------------------------------
count if year_numeric <= 2021 & (transition_rate_8to9 < 0.5 | transition_rate_8to9 > 1.2) & transition_rate_8to9 < .
display "Transition-rate observations trimmed as implausible (excl. AP/Telangana/Delhi sample): " r(N)

reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)

matrix rtable_trans = r(table)
local n_trans = e(N)

capture confirm variable inter_2015
if _rc == 0 {
    display as error "UNEXPECTED (transition rate, robustness sample): inter_2015 exists. Investigate before trusting Figure 2b."
}
else {
    display as text "OK (transition rate, robustness sample): inter_2015 does not exist."
}

display "Joint test (excl. AP/Telangana/Delhi): are 2013-14 and 2014-15 jointly zero (transition rate)?"
test inter_2013 inter_2014

foreach y of local eventyears {
    capture local b_trans_`y' = _b[inter_`y']
    capture local se_trans_`y' = _se[inter_`y']
    capture local p_trans_`y' = rtable_trans["pvalue","inter_`y'"]
    if "`b_trans_`y''" == "" | "`se_trans_`y''" == "" | "`p_trans_`y''" == "" {
        local b_trans_`y' = .
        local se_trans_`y' = .
        local p_trans_`y' = 1
    }
}

coefplot, keep(inter_*) vertical ///
    yline(0, lcolor(red)) xline(2.5, lpattern(dash) lcolor(gray)) ///
    coeflabels(inter_2013 = "2013-14" ///
               inter_2014 = "2014-15" ///
               inter_2016 = "2016-17" ///
               inter_2017 = "2017-18" ///
               inter_2018 = "2018-19" ///
               inter_2019 = "2019-20" ///
               inter_2020 = "2020-21" ///
               inter_2021 = "2021-22") xlabel(, angle(45) labsize(small)) ///
    title("Figure 2b: Robustness (Excl. AP/Telangana/Delhi) - Transition Rate") ///
    xtitle("Academic Year") ytitle("Coefficient (BharatNet x Year)") ///
    note("Base year (omitted) = 2015-16. Sample: 2013-14 to 2021-22." ///
         "Excludes district-years with transition_rate_8to9 outside [0.5, 1.2].") ///
    graphregion(color(white)) bgcolor(white)
graph export "$OUT\Figure2b_Robustness_Transition.png", replace width(1400) height(900)

* --------------------------------------------------------------
* WRITE .TEX FILE
* --------------------------------------------------------------
file open texfile using "$OUT\Table3_Robustness_Results.tex", write replace
file write texfile "\begin{table}[H]" _n
file write texfile "\centering" _n
file write texfile "\caption{Robustness Check: Excluding AP, Telangana, and Delhi}" _n
file write texfile "\begin{tabular}{lcc}" _n
file write texfile "\toprule" _n
file write texfile " & (1) & (2) \\" _n
file write texfile " & Total Enrolment & Transition Rate \\" _n
file write texfile "\midrule" _n

foreach y of local eventyears {
    if `b_enrol_`y'' == . & `b_trans_`y'' == . {
        continue
    }

    addstars `p_enrol_`y''
    local star_e = trim("`r(stars)'")
    addstars `p_trans_`y''
    local star_t = trim("`r(stars)'")

    local ylabel ""
    if "`y'" == "2013" local ylabel "2013-14"
    if "`y'" == "2014" local ylabel "2014-15"
    if "`y'" == "2016" local ylabel "2016-17"
    if "`y'" == "2017" local ylabel "2017-18"
    if "`y'" == "2018" local ylabel "2018-19"
    if "`y'" == "2019" local ylabel "2019-20"
    if "`y'" == "2020" local ylabel "2020-21"
    if "`y'" == "2021" local ylabel "2021-22"

    local be_fmt = trim("`: display %9.4f `b_enrol_`y'''")
    local bt_fmt = trim("`: display %9.4f `b_trans_`y'''")
    local se_e_fmt = trim("`: display %9.4f `se_enrol_`y'''")
    local se_t_fmt = trim("`: display %9.4f `se_trans_`y'''")
    if `b_enrol_`y'' == . {
        local be_fmt "--"
        local se_e_fmt "--"
        local star_e ""
    }
    if `b_trans_`y'' == . {
        local bt_fmt "--"
        local se_t_fmt "--"
        local star_t ""
    }

    file write texfile "`ylabel' & `be_fmt'`star_e' & `bt_fmt'`star_t' \\" _n
    file write texfile " & (`se_e_fmt') & (`se_t_fmt') \\" _n
}

file write texfile "\midrule" _n
file write texfile "Observations & `n_enrol' & `n_trans' \\" _n
file write texfile "\bottomrule" _n
file write texfile "\end{tabular}" _n
file write texfile "" _n
file write texfile "\vspace{0.2cm}" _n
file write texfile "\begin{minipage}{\textwidth}" _n
file write texfile "\footnotesize" _n
file write texfile "Base year (omitted): 2015-16. Sample: 2013-14--2021-22, matching the main specification. Column (2) additionally excludes district-years with an implausible transition rate (outside [0.5, 1.2]), matching Table 2's primary spec. Standard errors clustered at district level in parentheses.\\" _n
file write texfile "Andhra Pradesh, Telangana, and Delhi excluded (Telangana was carved out of Andhra Pradesh in 2014, creating inconsistent district boundaries across the panel; Delhi excluded as its own special case).\\" _n
file write texfile "Census controls and nightlights included but omitted for brevity.\\" _n
file write texfile "-- indicates the coefficient could not be estimated for this outcome/year.\\" _n
file write texfile "* p \$<\$ 0.10, ** p \$<\$ 0.05, *** p \$<\$ 0.01" _n
file write texfile "\end{minipage}" _n
file write texfile "\end{table}" _n
file close texfile

display "Saved: $OUT\Table3_Robustness_Results.tex"

* --------------------------------------------------------------
* WRITE .RTF FILE
* --------------------------------------------------------------
file open rtffile using "$OUT\Table3_Robustness_Results.rtf", write replace
file write rtffile "{\rtf1\ansi\deff0" _n
file write rtffile "{\b Table 3: Robustness Check - Excluding AP, Telangana, and Delhi}\par\par" _n

local bordercells "\clbrdrt\brdrs\brdrw10\clbrdrl\brdrs\brdrw10\clbrdrb\brdrs\brdrw10\clbrdrr\brdrs\brdrw10"

file write rtffile "\trowd `bordercells'\cellx2200 `bordercells'\cellx4700 `bordercells'\cellx7200" _n
file write rtffile "\intbl\qc Year\cell\qc Total Enrolment\cell\qc Transition Rate\cell\row" _n

foreach y of local eventyears {
    local ylabel ""
    if "`y'" == "2013" local ylabel "2013-14"
    if "`y'" == "2014" local ylabel "2014-15"
    if "`y'" == "2016" local ylabel "2016-17"
    if "`y'" == "2017" local ylabel "2017-18"
    if "`y'" == "2018" local ylabel "2018-19"
    if "`y'" == "2019" local ylabel "2019-20"
    if "`y'" == "2020" local ylabel "2020-21"
    if "`y'" == "2021" local ylabel "2021-22"

    if `b_enrol_`y'' == . & `b_trans_`y'' == . {
        continue
    }

    addstars `p_enrol_`y''
    local star_e = trim("`r(stars)'")
    addstars `p_trans_`y''
    local star_t = trim("`r(stars)'")

    local be_fmt = trim("`: display %9.4f `b_enrol_`y'''")
    local bt_fmt = trim("`: display %9.4f `b_trans_`y'''")
    local se_e_fmt = trim("`: display %9.4f `se_enrol_`y'''")
    local se_t_fmt = trim("`: display %9.4f `se_trans_`y'''")
    if `b_enrol_`y'' == . {
        local be_fmt "--"
        local se_e_fmt "--"
        local star_e ""
    }
    if `b_trans_`y'' == . {
        local bt_fmt "--"
        local se_t_fmt "--"
        local star_t ""
    }

    file write rtffile "\trowd `bordercells'\cellx2200 `bordercells'\cellx4700 `bordercells'\cellx7200" _n
    file write rtffile "\intbl\qc `ylabel'\cell\qc `be_fmt'`star_e' (`se_e_fmt')\cell\qc `bt_fmt'`star_t' (`se_t_fmt')\cell\row" _n
}

file write rtffile "\trowd `bordercells'\cellx2200 `bordercells'\cellx4700 `bordercells'\cellx7200" _n
file write rtffile "\intbl\qc Observations\cell\qc `n_enrol'\cell\qc `n_trans'\cell\row" _n
file write rtffile "\par Base year (omitted): 2015-16. Sample: 2013-14--2021-22. Column (2) additionally excludes district-years with implausible transition rates (outside [0.5, 1.2]). Standard errors clustered at district level.\par" _n
file write rtffile "AP, Telangana, and Delhi excluded.\par" _n
file write rtffile "Census controls and nightlights included but omitted for brevity.\par" _n
file write rtffile "-- indicates the coefficient could not be estimated for this outcome/year.\par" _n
file write rtffile "* p<0.10, ** p<0.05, *** p<0.01" _n
file write rtffile "}" _n
file close rtffile

display "Saved: $OUT\Table3_Robustness_Results.rtf"
display "Table 3 complete: Figures 2a/2b and Table3 (tex + rtf) saved."

*****************************************************
*OTHER ROBUSTNESS CHECKS
*****************************************************
* ==============================================================
* Placebo Test: Fake Treatment Timing, Pre-Jio Years Only


clear all
set more off
global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear

capture drop state_id
encode state, generate(state_id)
capture drop state_district
generate state_district = state + "_" + district
capture drop district_id
encode state_district, generate(district_id)
capture drop year_numeric
generate year_numeric = real(substr(year, 1, 4))
xtset district_id year_numeric

capture drop fake_post
generate fake_post = (year_numeric == 2015)
capture drop bharatnet_x_fakepost
generate bharatnet_x_fakepost = phase1_share * fake_post

quietly count if inrange(year_numeric, 2013, 2015)
display "Placebo-window observations (2013-14 through 2015-16): " r(N)

* --------------------------------------------------------------
* ENROLMENT -- placebo window only
* --------------------------------------------------------------
display ""
display "===== PLACEBO: log total enrolment, 2013-14 to 2015-16 only ====="
reghdfe log_total_enrolment bharatnet_x_fakepost ///
    literacy_rate urbanization_rate sc_share st_share nightlights_log_mean ///
    if inrange(year_numeric, 2013, 2015), ///
    absorb(district_id year_numeric) vce(cluster district_id)
local p_enrol = r(table)["pvalue","bharatnet_x_fakepost"]
local b_enrol = r(table)["b","bharatnet_x_fakepost"]

* --------------------------------------------------------------
* TRANSITION RATE -- placebo window only, same [0.5,1.2] trim
* --------------------------------------------------------------
display ""
display "===== PLACEBO: transition rate, 2013-14 to 2015-16 only, [0.5,1.2] trim ====="
reghdfe transition_rate_8to9 bharatnet_x_fakepost ///
    literacy_rate urbanization_rate sc_share st_share nightlights_log_mean ///
    if inrange(year_numeric, 2013, 2015) & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
local p_trans = r(table)["pvalue","bharatnet_x_fakepost"]
local b_trans = r(table)["b","bharatnet_x_fakepost"]

display ""
display "=================================================================="
display "PLACEBO TEST SUMMARY -- fake treatment at 2015-16, pre-Jio years only"
display "H0: bharatnet_x_fakepost = 0 (nothing should be happening yet)"
display "=================================================================="
display "Enrolment:        b = " %6.4f `b_enrol' "   p = " %6.4f `p_enrol'
display "Transition Rate:  b = " %6.4f `b_trans' "   p = " %6.4f `p_trans'
display "=================================================================="
display "A large p (fails to reject) on both is the result you want -- it"
display "means your estimator doesn't find a 'treatment effect' when applied"
display "to a period where nothing real is going on, which is direct"
display "evidence against your Table 1/Table 2 result being a spurious"
display "artifact of the estimator itself."

file open plfile using "$OUT\PlaceboTest_PreJio_Summary.txt", write replace
file write plfile "Placebo Test: Fake Treatment at 2015-16, Pre-Jio Years Only (2013-14 to 2015-16)" _n
file write plfile "H0: bharatnet_x_fakepost = 0" _n _n
file write plfile "Enrolment:        b = " %6.4f (`b_enrol') "   p = " %6.4f (`p_enrol') _n
file write plfile "Transition Rate:  b = " %6.4f (`b_trans') "   p = " %6.4f (`p_trans') _n
file close plfile
display "Saved: $OUT\PlaceboTest_PreJio_Summary.txt"

* ==============================================================
* Joint Pre-Trend Test -- Main Specification (Table 2)
* ==============================================================

clear all
set more off
global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear

capture drop state_id
encode state, generate(state_id)
capture drop state_district
generate state_district = state + "_" + district
capture drop district_id
encode state_district, generate(district_id)
capture drop year_numeric
generate year_numeric = real(substr(year, 1, 4))
xtset district_id year_numeric

local eventyears 2013 2014 2016 2017 2018 2019 2020 2021
foreach y of local eventyears {
    capture drop inter_`y'
    generate inter_`y' = (year_numeric == `y') * phase1_share
}

* --------------------------------------------------------------
* Outcome 1: log total enrolment (Table 2, enrolment columns)
* --------------------------------------------------------------
display ""
display "===== ENROLMENT: main specification (Table 2), full sample ====="
reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)

display ""
display "----- Joint pre-trend test (Enrolment): H0: beta_2013 = beta_2014 = 0 -----"
test inter_2013 inter_2014
local F_enrol = r(F)
local p_enrol = r(p)
local df1_enrol = r(df)
local df2_enrol = r(df_r)

* --------------------------------------------------------------
* Outcome 2: class 8-to-9 transition rate (Table 2, transition columns)
* trimmed to [0.5, 1.2] as throughout
* --------------------------------------------------------------
display ""
display "===== TRANSITION RATE: main specification (Table 2), full sample, [0.5,1.2] trim ====="
reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)

display ""
display "----- Joint pre-trend test (Transition Rate): H0: beta_2013 = beta_2014 = 0 -----"
test inter_2013 inter_2014
local F_trans = r(F)
local p_trans = r(p)
local df1_trans = r(df)
local df2_trans = r(df_r)


display ""
display "=================================================================="
display "SUMMARY -- Joint Pre-Trend Test, Main Specification (Table 2)"
display "=================================================================="
display "Enrolment:        F(`df1_enrol', `df2_enrol') = " %6.3f `F_enrol' "   p = " %6.4f `p_enrol'
display "Transition Rate:  F(`df1_trans', `df2_trans') = " %6.3f `F_trans' "   p = " %6.4f `p_trans'
display "=================================================================="

file open ptfile using "$OUT\JointPreTrend_Table2_MainSpec.txt", write replace
file write ptfile "Joint Pre-Trend Test, Main Specification (Table 2)" _n
file write ptfile "H0: beta_2013 = beta_2014 = 0" _n _n
file write ptfile "Enrolment:        F(`df1_enrol', `df2_enrol') = " %6.3f (`F_enrol') "   p = " %6.4f (`p_enrol') _n
file write ptfile "Transition Rate:  F(`df1_trans', `df2_trans') = " %6.3f (`F_trans') "   p = " %6.4f (`p_trans') _n
file close ptfile
display "Saved: $OUT\JointPreTrend_Table2_MainSpec.txt"

* ==============================================================
* Bad-Control Check: Dropping nightlights_log_mean
* ==============================================================
clear all
set more off
global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear

capture drop state_id
encode state, generate(state_id)
capture drop state_district
generate state_district = state + "_" + district
capture drop district_id
encode state_district, generate(district_id)
capture drop year_numeric
generate year_numeric = real(substr(year, 1, 4))
xtset district_id year_numeric

local eventyears 2013 2014 2016 2017 2018 2019 2020 2021
foreach y of local eventyears {
    capture drop inter_`y'
    generate inter_`y' = (year_numeric == `y') * phase1_share
}

* --------------------------------------------------------------
* ENROLMENT -- with nightlights 
* --------------------------------------------------------------
reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtab_enrol_with = r(table)

* ENROLMENT -- without nightlights
reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtab_enrol_without = r(table)

* --------------------------------------------------------------
* TRANSITION RATE -- with nightlights 
* --------------------------------------------------------------
reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtab_trans_with = r(table)

* TRANSITION RATE -- without nightlights
reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtab_trans_without = r(table)

* --------------------------------------------------------------
* Comparison table
* --------------------------------------------------------------
file open ntfile using "$OUT\TableC_Nightlights_BadControl_Check.tex", write replace
file write ntfile "\begin{table}[H]" _n
file write ntfile "\centering" _n
file write ntfile "\caption{Robustness: With vs. Without Nightlights Control}" _n
file write ntfile "\begin{tabular}{lcccc}" _n
file write ntfile "\toprule" _n
file write ntfile " & \multicolumn{2}{c}{Enrolment} & \multicolumn{2}{c}{Transition Rate} \\" _n
file write ntfile " & With Nightlights & Without & With Nightlights & Without \\" _n
file write ntfile "\midrule" _n

foreach y of local eventyears {
    local ylabel ""
    if "`y'" == "2013" local ylabel "2013-14"
    if "`y'" == "2014" local ylabel "2014-15"
    if "`y'" == "2016" local ylabel "2016-17"
    if "`y'" == "2017" local ylabel "2017-18"
    if "`y'" == "2018" local ylabel "2018-19"
    if "`y'" == "2019" local ylabel "2019-20"
    if "`y'" == "2020" local ylabel "2020-21"
    if "`y'" == "2021" local ylabel "2021-22"

    local be_w = rtab_enrol_with["b","inter_`y'"]
    local pe_w = rtab_enrol_with["pvalue","inter_`y'"]
    local be_wo = rtab_enrol_without["b","inter_`y'"]
    local pe_wo = rtab_enrol_without["pvalue","inter_`y'"]
    local bt_w = rtab_trans_with["b","inter_`y'"]
    local pt_w = rtab_trans_with["pvalue","inter_`y'"]
    local bt_wo = rtab_trans_without["b","inter_`y'"]
    local pt_wo = rtab_trans_without["pvalue","inter_`y'"]

    local se_w ""
    local se_wo ""
    local st_w ""
    local st_wo ""
    if `pe_w' < 0.01 local se_w "***"
    else if `pe_w' < 0.05 local se_w "**"
    else if `pe_w' < 0.10 local se_w "*"
    if `pe_wo' < 0.01 local se_wo "***"
    else if `pe_wo' < 0.05 local se_wo "**"
    else if `pe_wo' < 0.10 local se_wo "*"
    if `pt_w' < 0.01 local st_w "***"
    else if `pt_w' < 0.05 local st_w "**"
    else if `pt_w' < 0.10 local st_w "*"
    if `pt_wo' < 0.01 local st_wo "***"
    else if `pt_wo' < 0.05 local st_wo "**"
    else if `pt_wo' < 0.10 local st_wo "*"

    local be_w_fmt : display %6.4f `be_w'
    local be_wo_fmt : display %6.4f `be_wo'
    local bt_w_fmt : display %6.4f `bt_w'
    local bt_wo_fmt : display %6.4f `bt_wo'

    file write ntfile "`ylabel' & `be_w_fmt'`se_w' & `be_wo_fmt'`se_wo' & `bt_w_fmt'`st_w' & `bt_wo_fmt'`st_wo' \\" _n
}
file write ntfile "\bottomrule" _n
file write ntfile "\end{tabular}" _n
file write ntfile "\vspace{0.2cm}" _n
file write ntfile "\begin{minipage}{\textwidth}" _n
file write ntfile "\footnotesize" _n
file write ntfile "* p \$<\$ 0.10, ** p \$<\$ 0.05, *** p \$<\$ 0.01" _n
file write ntfile "\end{minipage}" _n
file write ntfile "\end{table}" _n
file close ntfile
display "Saved: $OUT\TableC_Nightlights_BadControl_Check.tex"

display ""
display "Check: does inter_2019 (transition rate) hold up without nightlights?"
display "With:    b=" %6.4f rtab_trans_with["b","inter_2019"] "  p=" %6.4f rtab_trans_with["pvalue","inter_2019"]
display "Without: b=" %6.4f rtab_trans_without["b","inter_2019"] "  p=" %6.4f rtab_trans_without["pvalue","inter_2019"]

* ==============================================================
* COVID-Window Robustness Check
* ==============================================================


clear all
set more off
global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

* --------------------------------------------------------------
* HELPER: significance stars
* --------------------------------------------------------------
capture program drop addstars
program define addstars, rclass
    args p
    local stars ""
    if `p' < 0.01 {
        local stars "***"
    }
    else if `p' < 0.05 {
        local stars "**"
    }
    else if `p' < 0.10 {
        local stars "*"
    }
    return local stars "`stars'"
end

* ==============================================================
* PART A: MAIN EVENT STUDY, FULL WINDOW vs COVID-EXCLUDED WINDOW
* ==============================================================
use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear

capture drop state_id
encode state, generate(state_id)
capture drop state_district
generate state_district = state + "_" + district
capture drop district_id
encode state_district, generate(district_id)
capture drop year_numeric
generate year_numeric = real(substr(year, 1, 4))
xtset district_id year_numeric

local eventyears 2013 2014 2016 2017 2018 2019 2020 2021
foreach y of local eventyears {
    capture drop inter_`y'
    generate inter_`y' = (year_numeric == `y') * phase1_share
}

* ----- A1: FULL WINDOW (primary spec, matches Table 2) -----
reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtable_enrol_full = r(table)

reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtable_trans_full = r(table)

foreach y of local eventyears {
    capture local b_enrol_full_`y' = rtable_enrol_full["b","inter_`y'"]
    capture local p_enrol_full_`y' = rtable_enrol_full["pvalue","inter_`y'"]
    capture local b_trans_full_`y' = rtable_trans_full["b","inter_`y'"]
    capture local p_trans_full_`y' = rtable_trans_full["pvalue","inter_`y'"]
}

* ----- A2: COVID-EXCLUDED WINDOW (2020-21 dropped entirely; 2019-20 retained) -----
local eventyears_covidex 2013 2014 2016 2017 2018 2019 2021

reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021 & year_numeric != 2020, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtable_enrol_cx = r(table)
display "Joint pre-trend test (COVID-excluded window, enrolment): are 2013-14 and 2014-15 jointly zero?"
test inter_2013 inter_2014

reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & year_numeric != 2020 ///
       & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtable_trans_cx = r(table)
display "Joint pre-trend test (COVID-excluded window, transition rate): are 2013-14 and 2014-15 jointly zero?"
test inter_2013 inter_2014

foreach y of local eventyears_covidex {
    capture local b_enrol_cx_`y' = rtable_enrol_cx["b","inter_`y'"]
    capture local p_enrol_cx_`y' = rtable_enrol_cx["pvalue","inter_`y'"]
    capture local b_trans_cx_`y' = rtable_trans_cx["b","inter_`y'"]
    capture local p_trans_cx_`y' = rtable_trans_cx["pvalue","inter_`y'"]
}

* ----- A3: side-by-side comparison table -----
file open texfile using "$OUT\Table2c_COVID_Window_Sensitivity.tex", write replace
file write texfile "\begin{table}[H]" _n
file write texfile "\centering" _n
file write texfile "\caption{Robustness: Full Window vs. COVID-Excluded Window (2020-21 Dropped)}" _n
file write texfile "\begin{tabular}{lcccc}" _n
file write texfile "\toprule" _n
file write texfile " & \multicolumn{2}{c}{Enrolment} & \multicolumn{2}{c}{Transition Rate} \\" _n
file write texfile " & Full Window & COVID Excl. & Full Window & COVID Excl. \\" _n
file write texfile "\midrule" _n

foreach y of local eventyears {
    local ylabel ""
    if "`y'" == "2013" local ylabel "2013-14"
    if "`y'" == "2014" local ylabel "2014-15"
    if "`y'" == "2016" local ylabel "2016-17"
    if "`y'" == "2017" local ylabel "2017-18"
    if "`y'" == "2018" local ylabel "2018-19"
    if "`y'" == "2019" local ylabel "2019-20"
    if "`y'" == "2020" local ylabel "2020-21"
    if "`y'" == "2021" local ylabel "2021-22"

    local be_full "--"
    local bt_full "--"
    if "`b_enrol_full_`y''" != "" {
        addstars `p_enrol_full_`y''
        local be_full = trim("`: display %9.4f `b_enrol_full_`y'''") + trim("`r(stars)'")
    }
    if "`b_trans_full_`y''" != "" {
        addstars `p_trans_full_`y''
        local bt_full = trim("`: display %9.4f `b_trans_full_`y'''") + trim("`r(stars)'")
    }

    local be_cx "--"
    local bt_cx "--"
    if "`b_enrol_cx_`y''" != "" {
        addstars `p_enrol_cx_`y''
        local be_cx = trim("`: display %9.4f `b_enrol_cx_`y'''") + trim("`r(stars)'")
    }
    if "`b_trans_cx_`y''" != "" {
        addstars `p_trans_cx_`y''
        local bt_cx = trim("`: display %9.4f `b_trans_cx_`y'''") + trim("`r(stars)'")
    }

    file write texfile "`ylabel' & `be_full' & `be_cx' & `bt_full' & `bt_cx' \\" _n
}

file write texfile "\bottomrule" _n
file write texfile "\end{tabular}" _n
file write texfile "\vspace{0.2cm}" _n
file write texfile "\begin{minipage}{\textwidth}" _n
file write texfile "\footnotesize" _n
file write texfile "``Full Window'' = primary specification (Table 2), 2013-14--2021-22. ``COVID Excl.'' drops 2020-21 entirely from the estimation sample (not just that coefficient) -- district and year fixed effects and all other coefficients are re-estimated without it, so that column has no 2020-21 row. 2019-20 is retained in both windows: India's lockdown was announced 24 March 2020, at the tail end of the 2019-20 academic year, so 2019-20 itself was substantively undisrupted.\\" _n
file write texfile "-- indicates the coefficient is not estimated in that window (2020-21 row under COVID Excl.).\\" _n
file write texfile "Standard errors clustered at district level; census controls and nightlights included but omitted for brevity.\\" _n
file write texfile "* p \$<\$ 0.10, ** p \$<\$ 0.05, *** p \$<\$ 0.01" _n
file write texfile "\end{minipage}" _n
file write texfile "\end{table}" _n
file close texfile
display "Saved: $OUT\Table2c_COVID_Window_Sensitivity.tex"

* ----- A4: figure, COVID-excluded window only -----
coefplot, keep(inter_*) vertical ///
    yline(0, lcolor(red)) xline(2.5, lpattern(dash) lcolor(gray)) ///
    coeflabels(inter_2013 = "2013-14" ///
               inter_2014 = "2014-15" ///
               inter_2016 = "2016-17" ///
               inter_2017 = "2017-18" ///
               inter_2018 = "2018-19" ///
               inter_2019 = "2019-20" ///
               inter_2021 = "2021-22") xlabel(, angle(45) labsize(small)) ///
    title("Figure 3b: COVID-Excluded Window - Transition Rate") ///
    xtitle("Academic Year") ytitle("Coefficient (BharatNet x Year)") ///
    note("Base year (omitted) = 2015-16. 2020-21 dropped from the sample; 2019-20 retained.") ///
    graphregion(color(white)) bgcolor(white)
graph export "$OUT\Figure3b_COVID_Excluded_Transition.png", replace width(1400) height(900)

display "Part A complete: Table2c (tex) and Figure3b saved."

* ==============================================================
* PART B: TABLE 3's SC TRANSITION-RATE COEFFICIENT, WITH/WITHOUT
* THE COVID YEARS POOLED INTO POST-2018
* ==============================================================
use "C:\dissertation Data\CLEAN FILES\regression_dataset_heterogeneity.dta", clear

capture drop state_id
encode state, generate(state_id)
capture drop state_district
generate state_district = state + "_" + district
capture drop district_id
encode state_district, generate(district_id)
capture drop year_numeric
generate year_numeric = real(substr(year, 1, 4))
xtset district_id year_numeric

capture drop post_late
generate post_late = (year_numeric >= 2018)
capture drop bharatnet_x_late
generate bharatnet_x_late = phase1_share * post_late

display ""
display "----- B1: SC transition rate, Post-2018, FULL window (matches Table 3 col 4) -----"
reghdfe transition_sc bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & transition_sc >= 0.5 & transition_sc <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)

display ""
display "----- B2: SC transition rate, Post-2018, COVID year (2020-21) DROPPED, 2019-20 retained -----"
reghdfe transition_sc bharatnet_x_late ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & year_numeric != 2020 ///
       & transition_sc >= 0.5 & transition_sc <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)

display ""
display "Part B complete. Compare the bharatnet_x_late coefficient/significance in B1 vs B2 --"
display "if it survives dropping 2020-21 from the post-2018 pool (with 2019-20 still in), that's"
display "evidence the SC transition effect isn't purely a COVID-window artifact."

* ==============================================================
* Balanced Panel Check
* ==============================================================


clear all
set more off
global OUT "C:\dissertation Data\results"
capture mkdir "$OUT"

use "C:\dissertation Data\CLEAN FILES\regression_dataset.dta", clear

capture drop state_id
encode state, generate(state_id)
capture drop state_district
generate state_district = state + "_" + district
capture drop district_id
encode state_district, generate(district_id)
capture drop year_numeric
generate year_numeric = real(substr(year, 1, 4))
xtset district_id year_numeric

* --------------------------------------------------------------
* Flag balanced districts: non-missing enrolment in all 9 years
* --------------------------------------------------------------
capture drop nonmiss_enrol
generate byte nonmiss_enrol = !missing(log_total_enrolment) & inrange(year_numeric, 2013, 2021)
capture drop n_years_present
bysort district_id: egen n_years_present = total(nonmiss_enrol)

quietly summarize n_years_present
display "Max possible years in window: should be 9 (2013-2021). Observed max: " r(max)

capture drop balanced_district
generate byte balanced_district = (n_years_present == 9)

quietly count if balanced_district == 1 & year_numeric == 2013
local n_balanced = r(N)
quietly levelsof district_id, local(alldist)
local n_total : word count `alldist'
display "Balanced districts: `n_balanced'  |  Districts in full sample: (check against N_clust in Table 2, ~593)"

* --------------------------------------------------------------
* Event-time interactions
* --------------------------------------------------------------
local eventyears 2013 2014 2016 2017 2018 2019 2020 2021
foreach y of local eventyears {
    capture drop inter_`y'
    generate inter_`y' = (year_numeric == `y') * phase1_share
}

* --------------------------------------------------------------
* ENROLMENT -- balanced panel only
* --------------------------------------------------------------
display ""
display "===== ENROLMENT: balanced panel only ====="
reghdfe log_total_enrolment inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean if year_numeric <= 2021 & balanced_district == 1, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtab_enrol_bal = r(table)

* --------------------------------------------------------------
* TRANSITION RATE -- balanced panel only, same [0.5,1.2] trim
* --------------------------------------------------------------
display ""
display "===== TRANSITION RATE: balanced panel only, [0.5,1.2] trim ====="
reghdfe transition_rate_8to9 inter_2013 inter_2014 inter_2016 inter_2017 inter_2018 inter_2019 inter_2020 inter_2021 ///
    c.literacy_rate#i.year_numeric ///
    c.urbanization_rate#i.year_numeric ///
    c.sc_share#i.year_numeric ///
    c.st_share#i.year_numeric ///
    nightlights_log_mean ///
    if year_numeric <= 2021 & balanced_district == 1 ///
       & transition_rate_8to9 >= 0.5 & transition_rate_8to9 <= 1.2, ///
    absorb(district_id year_numeric) vce(cluster district_id)
matrix rtab_trans_bal = r(table)

display ""
display "=================================================================="
display "Compare against your full-sample Table 2 numbers directly:"
display "Balanced-panel inter_2019 (transition rate): b=" %6.4f rtab_trans_bal["b","inter_2019"] ///
    "  p=" %6.4f rtab_trans_bal["pvalue","inter_2019"]
display "Full-sample inter_2019 (transition rate) was: b=0.0350  p=0.002"
display "=================================================================="


