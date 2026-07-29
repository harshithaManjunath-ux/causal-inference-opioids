# 1 · The Paper & the Real-World Evidence Setting

[← Back to README](../README.md) · [Next: IV identification →](02-iv-identification-strategy.md)

---

## The causal question

Over 70,000 Americans die of opioid overdoses each year, and prescription opioids are widely suspected to be an entry point into dependence. But suspicion is not causation. The clinical decision to prescribe an opioid in the emergency department involves a genuine trade-off — immediate pain relief against the risk of longer-term dependence — and the *right* balance is unknown, because the randomised trials that exist are small and do not follow patients long enough to observe dependence, disorder, and death.

Eichmeyer & Zhang (2022) ask the question directly: **does receiving an opioid prescription during an ED visit causally increase a patient's probability of long-term use, opioid use disorder, and overdose death?**

## Why this is real-world evidence

"Real-world evidence" (RWE) means evidence generated from data collected outside the controlled conditions of a randomised trial — electronic health records, insurance claims, registries, mortality files. This study is a textbook RWE design: it uses **linked administrative records for a near-population of US military veterans**, not a sample recruited into a study.

| Source | Years | What it contributes |
|---|---|---|
| **VHA electronic health records** | 2006–2016 | ED visits, pharmacy dispensing, clinical notes — the treatment and much of the case-mix |
| **Medicare claims** | 2011–2016 | Parts A, B, D — outcomes and utilisation outside the VHA |
| **Medicaid claims** | 2011–2014 | Medical + pharmacy claims — dual-eligible coverage |
| **CDC National Death Index** | — | Cause-of-death for the mortality outcome |

The analytic sample, after selection, is **≈1,958,209 veterans, 5,313 physicians, and 152 hospitals**. About **26%** of ED visits result in an opioid prescription. The cohort averages 55 years, is ~90% male, and carries elevated rates of depression (24%) and PTSD (13%).

## The strengths and the hazards of RWE

RWE buys two things a trial cannot: **scale** (millions of patients, enabling precise estimates even for rare outcomes like overdose death) and **long follow-up** through linked mortality data. What it does *not* buy is randomisation — and that is the entire methodological challenge. Patients are not randomly prescribed opioids; sicker patients are. Any credible RWE causal claim therefore has to manufacture a source of as-good-as-random variation. Here, that source is **which physician a patient is assigned to** — the subject of the [next note](02-iv-identification-strategy.md).

## Sample construction choices (and why they matter)

The authors exclude diagnoses with prescription rates below ~10% (where opioids are rarely appropriate and the instrument has little bite), heavy prior users (for whom a single ED prescription is not the relevant margin), and end-of-life patients (whose opioid use reflects palliative care, not dependence). Each exclusion sharpens the population to the one the policy question is about: ordinary ED patients at the margin of being prescribed or not. Recognising that *sample definition is itself an identifying choice* is part of reading an RWE study well.

---

[← Back to README](../README.md) · [Next: IV identification →](02-iv-identification-strategy.md)
