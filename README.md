# 💊 Instrumental Variables in Practice — Do ED Opioid Prescriptions *Cause* Dependence?

[![Type](https://img.shields.io/badge/Project-Econometrics%20Presentation-1a3c6e)]()
[![Grade](https://img.shields.io/badge/Grade-Distinction-2e8b57)]()
[![Method](https://img.shields.io/badge/Method-IV%20%2F%202SLS-red)]()
[![Evidence](https://img.shields.io/badge/Evidence-Real--World%20(EHR%20%2B%20Claims)-orange)]()
[![Code](https://img.shields.io/badge/Code-Stata-1a5276?logo=stata)](stata/2sls_estimation.do)
[![Video](https://img.shields.io/badge/▶-15--min%20Presentation-c0392b)](video/Pathways_into_Opioid_Dependence_Presentation.mp4)

A graduate applied-microeconometrics project that dissects the **instrumental-variable identification strategy** of Eichmeyer & Zhang (2022), *"Pathways into Opioid Dependence: Evidence from Practice Variation in Emergency Departments"* (**[AEJ: Applied Economics, 14(4), 271–300](https://doi.org/10.1257/app.20210048)**).

The deliverable was a **10-slide deck and a 15-minute narrated video** that explain — from first principles — how a two-stage least squares design turns messy, real-world health records into a *causal* estimate, and where that design can break. It was awarded a **distinction**.

> ### 🎯 The one-sentence takeaway
> Because physicians prescribe opioids to *sicker* patients, a naïve regression **over-states** the harm of prescribing. Using the **quasi-random assignment of ED patients to physicians** — some more prescribing-prone than others — as an instrument, the paper recovers the causal effect: a single ED opioid prescription raises long-term use by **+1.2 percentage points** (on a 5.8% base) and lifts opioid-seeking behaviour, OUD diagnosis, and overdose mortality. IV roughly **halves** the biased OLS estimate.

---

## ▶️ Watch the presentation

[![Watch the presentation](figures/video-thumbnail.png)]
https://github.com/user-attachments/assets/9790d3f4-3e4b-456e-9f67-3bfdd58fa215
(video/Pathways_into_Opioid_Dependence_Presentation.mp4)

*A 15-minute walk-through of the causal question, the 2SLS design, the four identifying assumptions, the Stata implementation, and the key limitation. Click to open the video, or [download it here](video/Pathways_into_Opioid_Dependence_Presentation.mp4).*

---

## 📑 Contents

- [Why this project](#-why-this-project)
- [The identification problem](#-the-identification-problem)
- [The IV solution — and its four assumptions](#-the-iv-solution--and-its-four-assumptions)
- [Real-world evidence: the data](#-real-world-evidence-the-data)
- [The Stata workflow](#-the-stata-workflow)
- [What the causal estimates say](#-what-the-causal-estimates-say)
- [Where the design can break](#-where-the-design-can-break)
- [What this project demonstrates](#-what-this-project-demonstrates)
- [Repository structure](#-repository-structure)
- [Related work](#-related-work)

---

## 💡 Why this project

The assignment was not to *re-run* the paper — it was to **prove understanding of instrumental variables** by teaching the design to an audience. That framing is deliberately harder: you cannot hide behind a regression table. You have to be able to say *why* OLS is biased, *why* physician leniency is a valid instrument, *what* the resulting estimate actually measures (a LATE on compliers, not an average treatment effect), and *how* the whole thing would be coded and diagnosed in Stata.

This repository packages that explanation: the slide deck, the narrated video, an annotated Stata do-file reconstructing the estimator, and written notes that go a layer deeper than the slides.

---

## 🧩 The identification problem

The causal question is simple: **does receiving an opioid prescription in the emergency department cause long-term dependence?** The obstacle is selection. Consider the naïve regression:

```
Yᵢ = β₀ + β₁·Prescribedᵢ + εᵢ        (OLS — biased)
```

`Prescribedᵢ` is **endogenous**: physicians prescribe to patients with more severe injuries and more pain, and that same unobserved severity independently raises the probability of long-term use. So `Cov(Prescribed, ε) > 0`, and OLS **over-attributes** later dependence to the prescription itself. We need a source of variation in prescribing that is unrelated to patient severity.

<p align="center">
  <img src="figures/fig-causal-framework.png" alt="OLS vs 2SLS framework" width="82%">
</p>

---

## 🔑 The IV solution — and its four assumptions

The instrument is **physician prescribing leniency** — a leave-out, residualised measure of how prescribing-prone each ED physician is. Patients arriving at the ED are assigned to whichever physician is on shift, *with almost no discretion* — so a patient's exposure to a lenient-vs-strict prescriber is effectively random. Leniency shifts the probability of a prescription **without** being tied to the patient's own severity.

The 2SLS estimator is:

```
Stage 1:  Prescribedᵢ = δ₀ + δ₁·Leniencyᵢ + δ₂·Xᵢ + νᵢ
Stage 2:  Yᵢ = β₀ + β₁·Prescribed̂ᵢ + θ·Xᵢ + εᵢ
```

`β₁` is the **Local Average Treatment Effect (LATE)** on *compliers* — the ≈39% of patients whose prescription is determined by which physician they happened to draw. The project frames the estimator's validity as four assumptions, each tied to explicit evidence in the paper:

<p align="center">
  <img src="figures/fig-iv-assumptions.png" alt="The four IV identifying assumptions" width="82%">
</p>

| Assumption | What it requires | Evidence in the paper |
|---|---|---|
| **Relevance** — `Cov(S, Z) ≠ 0` | The instrument actually moves prescribing | First-stage **F ≈ 25** (≫ 10 Stock–Yogo threshold); a 10pp more lenient physician raises the Rx rate by ~17pp |
| **Independence** | Instrument is as-good-as-random | Balance test **F = 2.4** on patient characteristics (vs F = 280 for the Rx itself) — no sorting of patients to lenient physicians |
| **Exclusion** — `Cov(Z, X) = 0` | Leniency affects outcomes *only* through prescribing | Placebo on rarely-prescribed diagnoses shows **zero** effect |
| **Monotonicity** | No "defiers" | No patient is *less* likely to be prescribed by a more lenient physician |

The pay-off: 2SLS bias ≈ `1/(F+1)` ≈ **4% of the OLS bias** — the instrument buys you most of the way to a clean causal estimate.

---

## 🏥 Real-world evidence: the data

This is a **real-world evidence (RWE)** study in the truest sense — no trial, no survey, but linked administrative health records for a near-population of US veterans.

<p align="center">
  <img src="figures/fig-data-sample.png" alt="Data sources and sample" width="82%">
</p>

| Source | Years | Contents |
|---|---|---|
| **VHA EHR** | 2006–2016 | ED visits, pharmacy dispensing, clinical notes |
| **Medicare** | 2011–2016 | Parts A, B, D claims |
| **Medicaid** | 2011–2014 | Medical + pharmacy claims |
| **CDC NDI** | — | Cause-of-death for all veterans |

After sample construction (excluding rarely-prescribing diagnoses, heavy prior users, and end-of-life patients), the analytic sample is **≈1.96 million veterans · 5,313 physicians · 152 hospitals**. Roughly **26%** of ED visits end in an opioid prescription; the cohort averages 55 years, is 90% male, and carries high rates of depression (24%) and PTSD (13%) — precisely the vulnerability that makes the causal question matter.

*Working with linked EHR + claims + mortality data — and the selection and measurement problems they carry — is the core RWE skill this project exercises.*

---

## ⌨️ The Stata workflow

The estimator is reconstructed as an annotated do-file: **[`stata/2sls_estimation.do`](stata/2sls_estimation.do)**. The interesting part is that the instrument has to be *built*, not just declared — leniency is a leave-out, residualised mean:

```stata
* STEP 1 — residualise the prescribing decision on the full control set
reg PRESCRIBED HOSPYM HOSPSHIFT DIAG3 AGE5YR ELIX PAINSCORE ///
        FEMALE BLACK PRIOR_MONTH_OPIOID LOGPRIORMME
predict RESIDRX, residuals

* leave-one-out mean of the residual by physician-year  →  the instrument
bysort PHYSID YEAR: egen SUMR = total(RESIDRX)
bysort PHYSID YEAR: gen  NJY  = _N
gen LENIENCY = (SUMR - RESIDRX) / (NJY - 1)

* STEP 3 — 2SLS, clustering SEs at the physician level
ivregress 2sls LONGTERMUSE HOSPYM HOSPSHIFT DIAG3 AGE5YR ELIX ///
        PAINSCORE FEMALE BLACK PRIOR_MONTH_OPIOID LOGPRIORMME ///
        (PRESCRIBED = LENIENCY), vce(cluster PHYSID)
estat firststage   // weak-instrument diagnostics
estat endog        // is OLS actually biased?
```

<p align="center">
  <img src="figures/fig-stata-code.png" alt="Stata implementation slide" width="82%">
</p>

The [full do-file](stata/2sls_estimation.do) adds the OLS benchmark, loops the four outcomes, and assembles an OLS-vs-2SLS comparison table. *(The underlying VHA data is restricted and not public; the script is an auditable reconstruction of the workflow, with variable names mirroring the paper's constructs.)*

---

## 📊 What the causal estimates say

<p align="center">
  <img src="figures/fig-main-findings.png" alt="Main 2SLS findings" width="82%">
</p>

Instrumenting for prescribing, a single ED opioid prescription causally increases:

| Outcome | Causal effect | Baseline | % increase |
|---|---:|---:|---:|
| Long-term opioid use (≥180 days) | **+1.17 pp** | 5.8% | ~20% |
| Opioid-seeking behaviour | **+2.46 pp** | 14.8% | ~17% |
| Opioid use disorder (OUD) diagnosis | **+0.34 pp** | 3.3% | ~10% |
| Overdose mortality (within 3 yrs) | **+0.075 pp** | 0.17% | ~44% |

All effects are statistically significant and persist beyond 24 months. Crucially, **the 2SLS estimate is about half the OLS estimate** (~2.5pp for long-term use) — direct, quantitative confirmation of the upward selection bias the whole design was built to remove.

---

## ⚠️ Where the design can break

A distinction-level treatment has to be honest about the weakest link. Here it is the **exclusion restriction**: lenient prescribers may differ in *other* dimensions of care — time per patient, quality, discharge instructions — so leniency could touch outcomes through channels other than the prescription itself.

The project works through the **direction of bias** in each case (if lenient = lower-quality care, `β₁` is biased up; if lenient = higher-quality care, biased down), reviews the paper's three defences (the placebo test, controls for other physician behaviours, and a shift-level instrument), and proposes a concrete further check: collect patient-satisfaction, instruction-quality, and time-per-patient measures and test their correlation with leniency. *Being able to name the assumption most likely to fail, and reason about which way it pushes the estimate, is the point of the exercise.*

---

## 🎓 What this project demonstrates

- **Causal econometrics** — instrumental variables / 2SLS from the ground up: endogeneity, the exclusion restriction, LATE vs ATE, complier interpretation, weak-instrument diagnostics, and bias-direction reasoning.
- **Real-world evidence** — building an analytic sample from linked EHR, Medicare/Medicaid claims, and mortality records; handling selection and measurement issues that don't arise in trial data.
- **Stata** — constructing a leave-out instrument, `ivregress 2sls`, physician-clustered inference, and post-estimation testing (`estat firststage`, `estat endog`).
- **Research communication** — distilling a 30-page AEJ paper into a 10-slide deck and a 15-minute video pitched at explaining, not just reporting.
- **Critical appraisal** — identifying the single most fragile assumption and designing a test for it, rather than presenting the result as settled.

---

## 📁 Repository structure

```
opioid-iv-analysis/
│
├── README.md                        ← you are here
├── slides/
│   └── Pathways_into_Opioid_Dependence_Slides.pdf   ← the 10-slide deck
├── video/
│   └── Pathways_into_Opioid_Dependence_Presentation.mp4  ← 15-min narrated video
├── stata/
│   └── 2sls_estimation.do           ← annotated IV/2SLS workflow
├── figures/                         ← slide figures used in this README
│   ├── fig-causal-framework.png
│   ├── fig-iv-assumptions.png
│   ├── fig-data-sample.png
│   ├── fig-main-findings.png
│   ├── fig-stata-code.png
│   └── video-thumbnail.png
├── docs/
│   ├── 01-paper-and-rwe-setting.md
│   ├── 02-iv-identification-strategy.md
│   ├── 03-stata-implementation.md
│   └── 04-findings-and-limitations.md
├── CITATION.cff
└── LICENSE
```

---

## 🔗 Related work

Part of a portfolio of applied quantitative-methods projects:

- 📊 **[severe-angina-hta](https://github.com/harshithaManjunath-ux/severe-angina-hta)** — a decision-analytic Health Technology Assessment (cost-effectiveness, QALYs, NMB, sensitivity analysis).
- 🫀 **[Decision-Tree-Model](https://github.com/harshithaManjunath-ux/Decision-Tree-Model)** — the underlying Excel decision model for that HTA.

---

## 📚 Source paper

Eichmeyer, S. & Zhang, J. (2022). 'Pathways into Opioid Dependence: Evidence from Practice Variation in Emergency Departments.' *American Economic Journal: Applied Economics*, 14(4), 271–300. https://doi.org/10.1257/app.20210048

---

## 👤 Author

**Harshitha Manjunath**
Built for the module *Applied Microeconometrics (ECO00092M)* — awarded a distinction.

*This repository presents academic coursework for portfolio purposes. It is an independent educational analysis of a published paper; it is not affiliated with or endorsed by the authors, and the underlying VHA data is not included. All figures are from my own slide deck. The published paper is © the American Economic Association and is linked, not redistributed, here.*
