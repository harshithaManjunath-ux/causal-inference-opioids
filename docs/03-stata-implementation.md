# 3 · The Stata Implementation

[← IV identification](02-iv-identification-strategy.md) · [Back to README](../README.md) · [Next: Findings & limitations →](04-findings-and-limitations.md)

---

The full script is **[`stata/2sls_estimation.do`](../stata/2sls_estimation.do)**. This note walks through the three things that make the implementation non-trivial: **building** the instrument, **estimating** 2SLS with the right standard errors, and **diagnosing** the result.

> **Data note.** The paper uses restricted VHA/Medicare/Medicaid/CDC records, which are not public. The do-file is an auditable reconstruction of the *workflow* — variable names mirror the paper's constructs so the logic is transparent, but it is illustrative rather than runnable against an open dataset.

## Step 1 — Construct the leniency instrument

The instrument is not a variable that exists in the data; it has to be *built*. The goal is a measure of each physician's prescribing propensity, purged of the case-mix they happen to see and of the focal patient's own visit.

```stata
* 1a. Residualise the prescribing decision on the full control set
reg PRESCRIBED HOSPYM HOSPSHIFT DIAG3 AGE5YR ELIX PAINSCORE ///
        FEMALE BLACK PRIOR_MONTH_OPIOID LOGPRIORMME
predict RESIDRX, residuals

* 1b. Leave-one-out mean of the residual by physician-year
bysort PHYSID YEAR: egen SUMR = total(RESIDRX)
bysort PHYSID YEAR: gen  NJY  = _N
gen LENIENCY = (SUMR - RESIDRX) / (NJY - 1)
```

Two design choices matter here:

- **Residualising first** (step 1a) removes hospital × month, diagnosis, and demographic variation, so `LENIENCY` reflects the physician's *style*, not the patients they were dealt.
- **Leave-one-out** (step 1b) subtracts the focal patient's own residual (`SUMR - RESIDRX`) and divides by the remaining count (`NJY - 1`). Including the patient's own visit would mechanically correlate the instrument with that patient's outcome and reintroduce bias.

## Step 2 — The OLS benchmark

```stata
reg LONGTERMUSE PRESCRIBED [controls], vce(cluster PHYSID)
```

Reported not because it is credible but because the **comparison** with 2SLS is the whole point: OLS ≈ 2.5pp vs 2SLS ≈ 1.2pp makes the upward selection bias visible and quantified.

## Step 3 — 2SLS with clustered inference

```stata
ivregress 2sls LONGTERMUSE [controls] (PRESCRIBED = LENIENCY), ///
        vce(cluster PHYSID)
estat firststage   // weak-instrument diagnostics (Stock–Yogo)
estat endog        // Durbin–Wu–Hausman: is OLS actually biased?
```

- `(PRESCRIBED = LENIENCY)` is Stata's syntax for "instrument the endogenous regressor `PRESCRIBED` with `LENIENCY`."
- **Clustering at `PHYSID`** is deliberate: the instrument varies at the physician level, so residuals are correlated within physician. Clustering there is what keeps the standard errors honest.
- `estat firststage` returns the first-stage F against Stock–Yogo critical values (≈25 here — strong). `estat endog` tests whether the difference between OLS and 2SLS is statistically meaningful, i.e. whether the endogeneity that motivates the whole design is really present.

## Extending to all four outcomes

The paper reports the same design for four outcomes. A short loop keeps the code DRY:

```stata
foreach Y in LONGTERMUSE OPIOIDSEEKING OUD_DX OVERDOSE_DEATH {
    ivregress 2sls `Y' [controls] (PRESCRIBED = LENIENCY), vce(cluster PHYSID)
    estimates store TSLS_`Y'
}
```

and `esttab` (from the `estout` package) assembles a publication-style OLS-vs-2SLS table. The point of showing this is that a real analysis is a *pipeline* — construct, benchmark, estimate, diagnose, tabulate — not a single command.

---

[← IV identification](02-iv-identification-strategy.md) · [Back to README](../README.md) · [Next: Findings & limitations →](04-findings-and-limitations.md)
