# 2 · The Instrumental-Variable Identification Strategy

[← Paper & RWE setting](01-paper-and-rwe-setting.md) · [Back to README](../README.md) · [Next: Stata implementation →](03-stata-implementation.md)

---

## Why OLS is biased

Start with the regression we would *like* to run:

```
Yᵢ = β₀ + β₁·Prescribedᵢ + εᵢ
```

where `Yᵢ` is long-term opioid use and `Prescribedᵢ = 1` if the patient received an opioid at the ED visit. The problem is that `Prescribedᵢ` is **endogenous**. Physicians prescribe opioids to patients with more severe injuries, higher pain scores, and characteristics that *also* independently raise the risk of long-term use. That unobserved severity sits in the error term `εᵢ`, so `Cov(Prescribedᵢ, εᵢ) > 0` and:

> OLS attributes the effect of *being a sicker patient* to *the prescription itself*, biasing β₁ **upward**.

Conditioning on observed controls helps but cannot solve this — severity is only partly observed. We need exogenous variation in prescribing.

## The instrument: physician prescribing leniency

When a patient arrives at the ED, they are assigned to whichever physician is available, with **almost no discretion on either side**. Physicians differ substantially in how readily they prescribe opioids. So two patients with similar injuries arriving at similar times can face very different prescription probabilities purely because of *who was on shift* — variation that is unrelated to their own severity.

The instrument `Z` is a **leave-out, residualised measure of physician leniency**: for each physician-year, the mean residual prescribing propensity over *all their other patients* (see the [Stata note](03-stata-implementation.md) for construction). Leaving out the patient's own visit prevents a mechanical correlation with that patient's outcome.

## Two-stage least squares

```
Stage 1 (first stage):   Prescribedᵢ = δ₀ + δ₁·Leniencyᵢ + δ₂·Xᵢ + νᵢ
Stage 2 (second stage):  Yᵢ = β₀ + β₁·Prescribed̂ᵢ + θ·Xᵢ + εᵢ
```

The first stage isolates the component of prescribing driven by physician leniency; the second stage regresses the outcome on that predicted, exogenous component. The resulting `β₁` is **not** the average treatment effect — it is the **Local Average Treatment Effect (LATE)** on **compliers**: the ≈39% of patients who get a prescription *because* they drew a lenient physician and would not have otherwise. This is exactly the policy-relevant margin — the patients a prescribing-guideline change would actually affect.

## The four identifying assumptions

An IV estimate is only as credible as its assumptions. The project ties each to explicit evidence.

### 1. Relevance — `Cov(Prescribed, Z) ≠ 0`
The instrument must actually move the treatment. The first-stage **F-statistic ≈ 25**, comfortably above the Stock–Yogo weak-instrument threshold of 10. A 10-percentage-point more lenient physician raises the prescription rate by ~17pp. *Strong instrument.*

### 2. Independence — the instrument is as-good-as-random
Leniency must be uncorrelated with patient characteristics. A **balance test regressing patient characteristics on leniency yields F = 2.4**, versus F = 280 when the same characteristics are used to predict the prescription itself. Patients are not sorting to lenient physicians; assignment is effectively random.

### 3. Exclusion restriction — `Cov(Z, X) = 0`
Leniency must affect outcomes *only through* the prescription, not through any other channel. Supporting evidence: a **placebo exercise** on diagnoses that are only rarely treated with opioids shows *no* effect of leniency on outcomes — if leniency worked through some other pathway, we would see an effect there too. (This is the assumption most open to challenge — see the [limitations note](04-findings-and-limitations.md).)

### 4. Monotonicity — no defiers
No patient is made *less* likely to receive a prescription by being assigned a more lenient physician. The first stage is positive across all subgroups, consistent with monotonicity. This assumption is what licenses the complier (LATE) interpretation.

## How much bias does IV remove?

A convenient approximation: the finite-sample bias of 2SLS relative to OLS is roughly `1/(F+1)`. With `F ≈ 25`, that is about **4% of the OLS bias** — the instrument removes almost all of the selection problem. Empirically, the 2SLS estimate for long-term use (+1.2pp) is about **half** the OLS estimate (~2.5pp), directly quantifying the upward bias.

---

[← Paper & RWE setting](01-paper-and-rwe-setting.md) · [Back to README](../README.md) · [Next: Stata implementation →](03-stata-implementation.md)
