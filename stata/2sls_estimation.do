*==============================================================================*
*  Pathways into Opioid Dependence — 2SLS estimation walkthrough
*  Replicating the identification strategy of Eichmeyer & Zhang (2022),
*  AEJ: Applied Economics, 14(4), 271-300.  DOI: 10.1257/app.20210048
*
*  Author : Harshitha Manjunath  (module ECO00092M — Applied Microeconometrics)
*  Purpose: Teaching / portfolio reconstruction of the paper's instrumental-
*           variable design, presented in the companion slide deck & video.
*
*  NOTE ON DATA: The paper uses restricted Veterans Health Administration (VHA)
*  electronic health records linked to Medicare, Medicaid and CDC mortality
*  files. That data is NOT public. Variable names below mirror the paper's
*  constructs so the *workflow* is transparent and auditable; the script is
*  illustrative and is not intended to be run against a public dataset.
*==============================================================================*

version 17
clear all
set more off

*------------------------------------------------------------------------------*
* 0.  Load the analytic sample (one row per ED visit, 2006-2016)
*------------------------------------------------------------------------------*
use "VHA_ED_2006_2016.dta", clear

* Key variables ---------------------------------------------------------------*
*   LONGTERMUSE       outcome Y : =1 if long-term opioid use (>=180 days)
*   PRESCRIBED        treatment : =1 if an opioid was prescribed at the ED visit
*                                 (ENDOGENOUS — correlated with unobserved
*                                  injury severity / patient preferences)
*   LENIENCY          instrument: physician leave-out prescribing leniency
*   PHYSID  YEAR      physician and calendar-year identifiers
*   Controls: HOSPYM (hospital x month FE), HOSPSHIFT (shift),
*             DIAG3 (3-digit diagnosis FE), AGE5YR (age band), ELIX (Elixhauser
*             comorbidity index), PAINSCORE, FEMALE, BLACK,
*             PRIOR_MONTH_OPIOID, LOGPRIORMME (log prior morphine-mg equiv.)

*==============================================================================*
* STEP 1 — Construct the instrument: physician prescribing leniency
*          (leave-out mean of residualised prescribing)
*==============================================================================*

* 1a. Residualise the prescribing decision on the full control set, so that
*     leniency reflects the physician's propensity to prescribe rather than the
*     case-mix they happen to see (hospital x time, diagnosis, demographics).
reg PRESCRIBED HOSPYM HOSPSHIFT DIAG3 AGE5YR ELIX PAINSCORE ///
        FEMALE BLACK PRIOR_MONTH_OPIOID LOGPRIORMME
predict RESIDRX, residuals

* 1b. Leave-one-out mean of the residual by physician-year. Subtracting the
*     patient's own visit (leave-out) avoids a mechanical correlation between
*     the instrument and that patient's outcome.
bysort PHYSID YEAR: egen SUMR = total(RESIDRX)
bysort PHYSID YEAR: gen  NJY  = _N
gen LENIENCY = (SUMR - RESIDRX) / (NJY - 1)
label variable LENIENCY "Physician leave-out prescribing leniency"

*==============================================================================*
* STEP 2 — OLS benchmark (biased): treatment entered directly
*==============================================================================*
* OLS is biased UPWARD because physicians prescribe to sicker patients, so
* PRESCRIBED is positively correlated with unobserved severity that also raises
* long-term use. Reported for comparison with the causal 2SLS estimate.
reg LONGTERMUSE PRESCRIBED HOSPYM HOSPSHIFT DIAG3 AGE5YR ELIX ///
        PAINSCORE FEMALE BLACK PRIOR_MONTH_OPIOID LOGPRIORMME, ///
        vce(cluster PHYSID)
estimates store OLS

*==============================================================================*
* STEP 3 — Two-stage least squares (causal LATE on compliers)
*          Table 5, column 1
*==============================================================================*
* PRESCRIBED is instrumented by LENIENCY. Standard errors clustered at the
* physician level (the level of the instrument's variation).
ivregress 2sls LONGTERMUSE HOSPYM HOSPSHIFT DIAG3 AGE5YR ELIX ///
        PAINSCORE FEMALE BLACK PRIOR_MONTH_OPIOID LOGPRIORMME ///
        (PRESCRIBED = LENIENCY), vce(cluster PHYSID)
estimates store TSLS

*------------------------------------------------------------------------------*
* Post-estimation diagnostics
*------------------------------------------------------------------------------*
* First-stage strength: report the F-statistic against the Stock-Yogo weak-
* instrument critical values. The paper reports F ~= 25 (>> 10), so the
* leniency instrument is strong.
estat firststage

* Endogeneity test: is OLS actually biased? A rejection justifies the IV.
estat endog

*==============================================================================*
* (Optional) Loop the four outcomes reported in the paper
*==============================================================================*
foreach Y in LONGTERMUSE OPIOIDSEEKING OUD_DX OVERDOSE_DEATH {
    ivregress 2sls `Y' HOSPYM HOSPSHIFT DIAG3 AGE5YR ELIX ///
            PAINSCORE FEMALE BLACK PRIOR_MONTH_OPIOID LOGPRIORMME ///
            (PRESCRIBED = LENIENCY), vce(cluster PHYSID)
    estimates store TSLS_`Y'
}

* Assemble a comparison table (OLS vs 2SLS for the headline outcome).
esttab OLS TSLS, se star(* 0.10 ** 0.05 *** 0.01) ///
        keep(PRESCRIBED) ///
        title("OLS vs 2SLS: effect of ED opioid prescription on long-term use")

*==============================================================================*
* Interpretation
*   - 2SLS coefficient on PRESCRIBED is the LATE for COMPLIERS (~39% of the
*     sample) — patients whose prescription is determined by which physician
*     they were quasi-randomly assigned to.
*   - Paper's headline: +1.2 pp increase in long-term use on a 5.8% base,
*     i.e. IV roughly HALVES the OLS estimate, confirming upward selection bias.
*==============================================================================*
