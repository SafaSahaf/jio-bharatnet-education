# Mobile Internet Expansion and Educational Decisions: Evidence from India

MSc Economics dissertation, University of Warwick.

## Summary

This paper asks whether access of cheap and fast mobile internet changed the education outcomes in India. In September 2016 Reliance Jio launched nationwide 4G service at very low prices. I use variation in the pre-existing BharatNet Phase I fibre rollout across districts to estimate the effect on school enrolment and on the transition rate of students from Class 8 to Class 9 since this marks the point where government mandated education (RTE) ends.

## Research design

- **Unit of analysis:** district-year panel.
- **Treatment variation:** each district's exposure to BharatNet Phase I fibre (the share of a district's Gram Panchayats connected under Phase I, built before Jio's launch), compared before and after Jio's launch in September 2016. Districts with more exposure are treated as more affected by the arrival of cheap mobile internet. Identification comes from differences in exposure across districts and states, not from timing.
- **Estimation:** reduced-form (intent-to-treat) difference-in-differences, plus event-study specifications with 2015-16 as the base year. The pooled model uses a Post-2016 indicator, and the heterogeneity results are repeated with a Post-2019 cutoff.
- **Why reduced form:** household internet use cannot be observed directly, so every result is an intent-to-treat effect of exposure to infrastructure after Jio's entry, not an effect of internet use itself.

## Data

- **Outcomes:** school administrative data from DISE (2013-14 to 2017-18) and UDISE+ (2018-19 to 2021-22), aggregated to district-year: total enrolment, Class 8 to 9 transition rate, and subgroup breakdowns by social category and gender.
- **Controls:** 2011 Census literacy rate, urbanization rate and SC/ST population shares (each interacted with year fixed effects), and nightlights (VIIRS, via SHRUG) as a time-invariant proxy for local economic activity.
- **BharatNet data:** Gram Panchayat-level Phase I rollout data (Matzat, 2025), aggregated to a district coverage share.

## Findings

- The pooled post-Jio specification shows no significant average effect.
- The Class 8 to 9 transition rate rises significantly in 2019-20 only (0.035, p < 0.01), about three years after Jio's launch. The effect is concentrated among Scheduled Caste students and appears for both boys and girls when the post-period starts in 2019. Total enrolment shows no measurable effect in any specification. The effect is modest: about 2.3 percentage points between a low-exposure and a high-exposure district.
- Transition-rate results are sensitive to implausible values from small Class 8 and 9 denominators. The main specification trims transition rates to \[0.5, 1.2\], and untrimmed results are reported in the appendix.
- The 2019-20 result survives a joint pre-trend test, a pre-Jio placebo test, a balanced panel, dropping nightlights, dropping 2020-21 (COVID), and excluding Andhra Pradesh, Telangana and Delhi.

## Limitations

- Estimates are intent-to-treat effects of fibre exposure, not the effect of internet use itself.
- The transition-rate effect appears in a single year (2019-20), which is weaker evidence than a sustained effect.
- A negative effect on Scheduled Tribe enrolment is robust across specifications but unexplained.

## Code and files

- `dissertation.pdf`: the full dissertation.
- `01_main_regressions.do`: Stata do-file for the main results (pooled difference-in-differences, event studies, heterogeneity and robustness checks).
- `regression_log.txt`: Stata log from the main regression run.

Data preparation was done in Python. Those scripts are not included in this repo.

## Data availability

Raw data are not included. Sources: UDISE+ and DISE (Government of India), Census of India 2011, SHRUG (nightlights), and BharatNet Phase I data (Matzat, 2025).
