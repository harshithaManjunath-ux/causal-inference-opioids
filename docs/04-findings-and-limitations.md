# 4 · Findings & Limitations

[← Stata implementation](03-stata-implementation.md) · [Back to README](../README.md)

---

## The causal estimates

Instrumenting the prescribing decision with physician leniency, a single ED opioid prescription causally increases each of four outcomes:

| Outcome | Causal (2SLS) effect | Baseline | Approx. % increase | t-stat |
|---|---:|---:|---:|---:|
| Long-term opioid use (≥180 days) | +1.17 pp | 5.8% | ~20% | 5.79 *** |
| Opioid-seeking behaviour | +2.46 pp | 14.8% | ~17% | 7.83 *** |
| Opioid use disorder (OUD) diagnosis | +0.34 pp | 3.3% | ~10% | 2.09 ** |
| Overdose mortality (within 3 years) | +0.075 pp | 0.17% | ~44% | 2.21 ** |

*Significance: \*\*\* p<0.01, \*\* p<0.05.* All effects persist beyond 24 months rather than fading, and they trace a coherent **use → misuse → disorder → death** pathway. The largest *proportional* effect is on overdose mortality — a small absolute number, but a ~44% increase on a low base, which is what makes the policy stakes so high.

## The headline methodological result

The 2SLS estimate for long-term use (+1.2pp) is roughly **half** the OLS estimate (~2.5pp, reported in the paper's appendix). That gap is not a nuisance — it is the payoff of the design. It is a direct, quantitative measurement of the **upward selection bias** that motivated the instrument in the first place: OLS was over-stating the harm because it conflated "was prescribed" with "was sicker."

## The key limitation: the exclusion restriction

A distinction-level appraisal has to name the weakest assumption, and here it is **exclusion**. The instrument is only valid if physician leniency affects patient outcomes *solely* through the opioid prescription. But lenient prescribers may differ systematically in **other dimensions of care** — time spent per patient, overall quality of care, discharge instructions, follow-up. If so, leniency reaches outcomes through more than one channel and the exclusion restriction fails.

### Reasoning about the direction of bias

Naming a threat is not enough; a good appraisal reasons about *which way* it would push the estimate.

| If lenient physicians provide… | Effect on the estimate |
|---|---|
| **Lower-quality** care overall | `β₁` biased **upward** — the poor-care effect is wrongly attributed to the prescription |
| **Higher-quality** care overall | `β₁` biased **downward** — good care offsets the prescription's harm, masking it |

Because the sign of the bias is genuinely ambiguous, the exclusion restriction cannot simply be assumed away.

### The paper's defences — and a proposed further test

The authors offer three defences:

1. **Placebo test** (Table 4): leniency has no effect on outcomes for diagnoses rarely treated with opioids — if leniency worked through another channel, an effect should appear there.
2. **Controls for other physician behaviours** (Appendix G.8): adding measures of other practice patterns leaves `β₁` essentially unchanged.
3. **Shift-level instrument** (Appendix G.8, col. 3): an alternative instrument at the shift level gives consistent results.

The project proposes a concrete extension: **collect patient-satisfaction, instruction-quality, and time-per-patient measures and test their correlation with leniency directly.** If lenient physicians are indistinguishable on those dimensions, the exclusion restriction is far more credible; if not, the estimate needs re-interpreting. Designing that test — rather than treating the paper's defences as the last word — is what moves the appraisal from *summary* to *critique*.

## Bottom line

Within its assumptions, the paper makes a persuasive causal case that **physician prescribing variation is itself a driver of opioid dependence** — meaning policy should target the *extensive* margin (whether to prescribe at all), not only the intensive margin (how much). The estimate is a LATE on compliers, so it speaks precisely to the patients a prescribing-guideline change would move — which is exactly the population a policymaker cares about.

---

[← Stata implementation](03-stata-implementation.md) · [Back to README](../README.md)
