** Korean synthetic data, 16.10.2025


** housekeeping
clear 

/*
** Import the data 
import delimited "C:\Users\oyaa001\OneDrive - Kristiania\Tolletaten og kristiania\Project pilot\korean synthetic data\df_syn_eng.csv"


save korean_import_raw


clear 
*/

** For Kristiania 
* use "C:\Users\oyaa001\OneDrive - Kristiania\Tolletaten og kristiania\Project pilot\korean synthetic data\korean_import_raw.dta"
 
 ** For home-tower
 
 cd "C:\Users\oyaa001\Dropbox\Kristiania\Research customs x kristiania\korean customs data"
 
 use korean_import_raw 
 
  
 summarize modeoftransport, det
 
 sort modeoftransport
 
 hist modeoftransport, frac
 
 
 
 
 
 
 
 
 ** mode 10 = maritime, mode 40 = air, mode 50 = mail
 
 label def transport 10 "Maritime" 20 "Rail" 30 "Road" 40  "Air" 50 "Mail" 90 "Other"
 label values modeoftransport transport
 
 hist modeoftransport, frac
 
 *Create a labeled bar chart
graph bar (count), over(modeoftransport, label(angle(vertical))) ///
    bar(1, color(navy)) blabel(bar, format(%9.0g) color(white)) ///
    ytitle("Number of declarations") ///
    title("Mode of Transport") ///
    legend(off)
	
	
	** KEEP only maritime and air
	drop if modeoftransport == 20
 * 13 obs dropped, rail
 drop if modeoftransport == 90
 *112 observations, other 
 drop if modeoftransport == 30
 * 186 obs dropped, road 
 drop if modeoftransport == 50
 * 886 obs dropped, mail
 
 reg fraud i.modeoftransport
 graph bar fraud, by(modeoftransport)
 ** Equal amounts of fraud on either transportmode
 
 probit fraud taxrate
 predict pred_fraud
 margins
 
 scatter pred_fraud taxrate
 
 scatter pred_fraud taxrate, ///
    mcolor(navy%60)  ///
    title("Predicted Fraud vs. Import Tax Rate") ///
    xtitle("Tax Rate (%)") ///
    ytitle("Predicted Fraud Probability") ///
    xlabel(, grid) ylabel(, grid) ///
    legend(off)

* Optionally add a fitted regression line:
*lfit pred_fraud taxrate, lcolor(maroon) lwidth(medthick)
 
twoway(scatter fraud taxrate) 
gen actu_tax = (itemprice/1000000) * (taxrate / 100)

label var actu_tax "Actual tax (in millions)"

probit fraud actu_tax

predict pred_fraud1
margins
twoway (scatter pred_fraud1 actu_tax) (scatter fraud actu_tax), ///
    title("Predicted Fraud vs. Import Tax") ///
    xtitle("Actual tax (in millions)") ///
    ytitle("Predicted Fraud Probability") ///
    xlabel(, grid) ylabel(, grid) ///
    legend(off)


tab fraud 

probit fraud itemprice
 
 