# KL-divergence report

The report is grouped by quant type. Each table compares the calibration corpora for that quant on one test text.
Rows are sorted by Mean KLD: the lower it is, the closer the quant stays to the unquantized model.

## How to read the tables

- **Mean KLD**: average divergence from the reference logits, followed by its error margin (±).
- **99% KLD**: divergence on the worst 1% of tokens. Lower is better.
- **Same top p**: how often the quant picks the same most likely token as the reference. Higher is better.
- **PPL(Q)/PPL(base)**: perplexity of the quant divided by that of the reference. Closer to 1 is better.
- **Diff. to best**: Mean KLD of the row minus Mean KLD of the first row.
- **Margin sum**: error margin of the row plus error margin of the first row.
- **vs. best**: the verdict, explained below.

### Verdict

Every row is compared only with the first row of its table (the best one), not with its neighbors.

- **best**: the lowest Mean KLD in the table.
- **tie**: Diff. to best is not larger than Margin sum. The ranges value ± margin of the two rows overlap,
  so the measurement cannot tell them apart: the order between them may be chance.
- **worse**: Diff. to best is larger than Margin sum. The gap is bigger than the measurement uncertainty.

Example: best = 0.0914 ± 0.0016 and row = 0.0927 ± 0.0016. Diff. to best is 0.0013, Margin sum is 0.0032,
so the row is a tie. A row at 0.0960 ± 0.0017 would have Diff. 0.0046 > Margin sum 0.0033, so it is worse.

## IQ1_S

### Test: arcc

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Trist_v5 | 1.365714 ± 0.012372 | 6.170335 | 61.484 ± 0.427 | 3.858686 | — | — | best |
| 2 | Dampf_v2tm | 1.399163 ± 0.012514 | 6.174548 | 60.023 ± 0.430 | 3.996091 | 0.033449 | 0.024886 | worse |
| 3 | Dampf_v3 | 1.456247 ± 0.012952 | 6.407557 | 59.016 ± 0.431 | 4.220802 | 0.090533 | 0.025324 | worse |
| 4 | Dampf_v2 | 1.461879 ± 0.012976 | 6.412151 | 58.770 ± 0.432 | 4.266651 | 0.096165 | 0.025348 | worse |
| 5 | Trist_v4 | 1.510986 ± 0.013121 | 6.413166 | 57.847 ± 0.433 | 4.462393 | 0.145272 | 0.025493 | worse |
| 6 | Bart_v5 | 1.558598 ± 0.013633 | 6.674938 | 56.209 ± 0.435 | 4.701805 | 0.192884 | 0.026005 | worse |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Trist_v5 | 1.554733 ± 0.012631 | 7.394778 | 57.347 ± 0.387 | 4.674265 | — | — | best |
| 2 | Dampf_v2tm | 1.597508 ± 0.012719 | 7.587856 | 56.085 ± 0.388 | 4.843666 | 0.042775 | 0.025350 | worse |
| 3 | Dampf_v2 | 1.642155 ± 0.012670 | 7.510605 | 54.963 ± 0.389 | 5.107090 | 0.087422 | 0.025301 | worse |
| 4 | Dampf_v3 | 1.644933 ± 0.012788 | 7.599030 | 55.172 ± 0.389 | 5.097460 | 0.090200 | 0.025419 | worse |
| 5 | Trist_v4 | 1.681032 ± 0.012815 | 7.628042 | 54.271 ± 0.390 | 5.273731 | 0.126299 | 0.025446 | worse |
| 6 | Bart_v5 | 1.716587 ± 0.013358 | 7.740772 | 53.548 ± 0.390 | 5.532048 | 0.161854 | 0.025989 | worse |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Trist_v4 | 1.839391 ± 0.012024 | 7.367573 | 44.081 ± 0.389 | 5.865849 | — | — | best |
| 2 | Dampf_v2tm | 1.853928 ± 0.012270 | 7.566437 | 44.326 ± 0.389 | 5.929036 | 0.014537 | 0.024294 | tie |
| 3 | Dampf_v3 | 1.865307 ± 0.012151 | 7.378886 | 43.830 ± 0.388 | 5.965323 | 0.025916 | 0.024175 | worse |
| 4 | Trist_v5 | 1.875635 ± 0.012274 | 7.522774 | 43.321 ± 0.388 | 5.999230 | 0.036244 | 0.024298 | worse |
| 5 | Bart_v5 | 1.879561 ± 0.012812 | 7.785815 | 43.523 ± 0.388 | 6.119007 | 0.040170 | 0.024836 | worse |
| 6 | Dampf_v2 | 1.884251 ± 0.012218 | 7.483574 | 43.634 ± 0.388 | 6.039302 | 0.044860 | 0.024242 | worse |

## IQ2_XXS

### Test: arcc

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2 | 0.296486 ± 0.003887 | 2.036403 | 81.899 ± 0.338 | 1.318730 | — | — | best |
| 2 | Dampf_v2tm | 0.303802 ± 0.003878 | 2.028728 | 82.138 ± 0.336 | 1.331049 | 0.007316 | 0.007765 | tie |
| 3 | Dampf_v3 | 0.305997 ± 0.004016 | 2.201036 | 81.622 ± 0.340 | 1.330411 | 0.009511 | 0.007903 | worse |
| 4 | Trist_v4 | 0.309633 ± 0.004008 | 2.037406 | 81.853 ± 0.338 | 1.333831 | 0.013147 | 0.007895 | worse |
| 5 | Trist_v5 | 0.314708 ± 0.004037 | 2.137593 | 81.484 ± 0.341 | 1.346096 | 0.018222 | 0.007924 | worse |
| 6 | Bart_v5 | 0.318188 ± 0.004252 | 2.129076 | 81.361 ± 0.341 | 1.357122 | 0.021702 | 0.008139 | worse |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2 | 0.399439 ± 0.004920 | 2.970507 | 77.672 ± 0.326 | 1.469257 | — | — | best |
| 2 | Dampf_v3 | 0.402441 ± 0.004889 | 2.845003 | 77.506 ± 0.327 | 1.478868 | 0.003002 | 0.009809 | tie |
| 3 | Dampf_v2tm | 0.404919 ± 0.004885 | 2.927221 | 77.475 ± 0.327 | 1.481239 | 0.005480 | 0.009805 | tie |
| 4 | Trist_v4 | 0.405560 ± 0.004799 | 2.838730 | 77.433 ± 0.327 | 1.479766 | 0.006121 | 0.009719 | tie |
| 5 | Trist_v5 | 0.416288 ± 0.004976 | 2.927880 | 77.672 ± 0.326 | 1.504690 | 0.016849 | 0.009896 | worse |
| 6 | Bart_v5 | 0.421785 ± 0.005254 | 3.080447 | 77.341 ± 0.328 | 1.508086 | 0.022346 | 0.010174 | worse |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Trist_v4 | 0.609853 ± 0.005937 | 3.669904 | 65.362 ± 0.372 | 1.716662 | — | — | best |
| 2 | Dampf_v3 | 0.614407 ± 0.006053 | 3.761358 | 65.502 ± 0.372 | 1.723138 | 0.004554 | 0.011990 | tie |
| 3 | Dampf_v2 | 0.619723 ± 0.006138 | 3.716078 | 65.153 ± 0.373 | 1.727013 | 0.009870 | 0.012075 | tie |
| 4 | Dampf_v2tm | 0.626341 ± 0.006208 | 3.866469 | 65.165 ± 0.373 | 1.740001 | 0.016488 | 0.012145 | worse |
| 5 | Trist_v5 | 0.633596 ± 0.006142 | 3.832219 | 65.165 ± 0.373 | 1.755583 | 0.023743 | 0.012079 | worse |
| 6 | Bart_v5 | 0.645744 ± 0.006299 | 4.000181 | 64.675 ± 0.374 | 1.796903 | 0.035891 | 0.012236 | worse |

## IQ3_S

### Test: arcc

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v3 | 0.044416 ± 0.000657 | 0.312759 | 92.211 ± 0.235 | 1.042389 | — | — | best |
| 2 | Dampf_v2 | 0.044715 ± 0.000719 | 0.322303 | 92.426 ± 0.232 | 1.042536 | 0.000299 | 0.001376 | tie |
| 3 | Dampf_v2tm | 0.044904 ± 0.000666 | 0.318096 | 92.280 ± 0.234 | 1.044099 | 0.000488 | 0.001323 | tie |
| 4 | Trist_v5 | 0.045244 ± 0.000695 | 0.309509 | 92.541 ± 0.230 | 1.043686 | 0.000828 | 0.001352 | tie |
| 5 | Bart_v5 | 0.045350 ± 0.000700 | 0.312459 | 92.411 ± 0.232 | 1.042826 | 0.000934 | 0.001357 | tie |
| 6 | Trist_v4 | 0.045584 ± 0.000719 | 0.313449 | 92.295 ± 0.234 | 1.044984 | 0.001168 | 0.001376 | tie |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v3 | 0.051177 ± 0.000817 | 0.360654 | 91.366 ± 0.220 | 1.037738 | — | — | best |
| 2 | Dampf_v2 | 0.051281 ± 0.000803 | 0.355036 | 91.471 ± 0.219 | 1.037547 | 0.000104 | 0.001620 | tie |
| 3 | Bart_v5 | 0.051602 ± 0.000808 | 0.360621 | 91.415 ± 0.219 | 1.043976 | 0.000425 | 0.001625 | tie |
| 4 | Dampf_v2tm | 0.051777 ± 0.000881 | 0.370460 | 91.379 ± 0.220 | 1.041438 | 0.000600 | 0.001698 | tie |
| 5 | Trist_v4 | 0.051791 ± 0.000789 | 0.365278 | 91.373 ± 0.220 | 1.038915 | 0.000614 | 0.001606 | tie |
| 6 | Trist_v5 | 0.052482 ± 0.000823 | 0.376260 | 91.434 ± 0.219 | 1.042496 | 0.001305 | 0.001640 | tie |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2tm | 0.091434 ± 0.001579 | 0.698562 | 86.164 ± 0.270 | 1.080769 | — | — | best |
| 2 | Trist_v4 | 0.092494 ± 0.001649 | 0.688849 | 85.993 ± 0.272 | 1.077933 | 0.001060 | 0.003228 | tie |
| 3 | Dampf_v3 | 0.092679 ± 0.001645 | 0.730329 | 85.950 ± 0.272 | 1.082434 | 0.001245 | 0.003224 | tie |
| 4 | Trist_v5 | 0.093203 ± 0.001737 | 0.693994 | 85.815 ± 0.273 | 1.072590 | 0.001769 | 0.003316 | tie |
| 5 | Dampf_v2 | 0.093431 ± 0.001700 | 0.727168 | 86.134 ± 0.271 | 1.081358 | 0.001997 | 0.003279 | tie |
| 6 | Bart_v5 | 0.095983 ± 0.001659 | 0.751995 | 85.778 ± 0.273 | 1.086579 | 0.004549 | 0.003238 | worse |

## Q4_K_M

### Test: arcc

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2tm | 0.010551 ± 0.000324 | 0.082352 | 96.094 ± 0.170 | 1.005023 | — | — | best |
| 2 | Dampf_v2 | 0.010582 ± 0.000289 | 0.081831 | 96.186 ± 0.168 | 1.004869 | 0.000031 | 0.000613 | tie |
| 3 | Bart_v5 | 0.010606 ± 0.000342 | 0.078956 | 96.109 ± 0.170 | 1.005782 | 0.000055 | 0.000666 | tie |
| 4 | Trist_v5 | 0.010677 ± 0.000320 | 0.077433 | 95.932 ± 0.173 | 1.005753 | 0.000126 | 0.000644 | tie |
| 5 | Trist_v4 | 0.010753 ± 0.000331 | 0.081192 | 96.209 ± 0.167 | 1.004203 | 0.000202 | 0.000655 | tie |
| 6 | Dampf_v3 | 0.010988 ± 0.000405 | 0.080850 | 96.094 ± 0.170 | 1.004389 | 0.000437 | 0.000729 | tie |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2tm | 0.012236 ± 0.000332 | 0.089539 | 95.558 ± 0.161 | 1.007145 | — | — | best |
| 2 | Dampf_v2 | 0.012405 ± 0.000364 | 0.088526 | 95.423 ± 0.164 | 1.008513 | 0.000169 | 0.000696 | tie |
| 3 | Trist_v5 | 0.012407 ± 0.000417 | 0.087734 | 95.429 ± 0.163 | 1.009384 | 0.000171 | 0.000749 | tie |
| 4 | Dampf_v3 | 0.012410 ± 0.000329 | 0.087484 | 95.717 ± 0.158 | 1.007420 | 0.000174 | 0.000661 | tie |
| 5 | Trist_v4 | 0.012468 ± 0.000334 | 0.091964 | 95.607 ± 0.160 | 1.007370 | 0.000232 | 0.000666 | tie |
| 6 | Bart_v5 | 0.012875 ± 0.000638 | 0.090731 | 95.509 ± 0.162 | 1.009475 | 0.000639 | 0.000970 | tie |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2tm | 0.022765 ± 0.000819 | 0.165175 | 92.849 ± 0.202 | 1.012914 | — | — | best |
| 2 | Dampf_v2 | 0.023005 ± 0.000748 | 0.159636 | 92.972 ± 0.200 | 1.011892 | 0.000240 | 0.001567 | tie |
| 3 | Dampf_v3 | 0.023139 ± 0.000962 | 0.157317 | 93.021 ± 0.199 | 1.014166 | 0.000374 | 0.001781 | tie |
| 4 | Bart_v5 | 0.023182 ± 0.000592 | 0.177410 | 92.960 ± 0.200 | 1.021627 | 0.000417 | 0.001411 | tie |
| 5 | Trist_v5 | 0.023210 ± 0.000684 | 0.156708 | 92.800 ± 0.202 | 1.013764 | 0.000445 | 0.001503 | tie |
| 6 | Trist_v4 | 0.023235 ± 0.001002 | 0.161879 | 92.966 ± 0.200 | 1.015805 | 0.000470 | 0.001821 | tie |

## Summary

One line per corpus, counting all the tables above (one per test text and quant type).

- **Average rank**: the mean of the positions (#) the corpus got in those tables. 1.00 would mean
  first everywhere. It only looks at the order, not at the size of the gaps: second place by 0.1% counts
  the same as second place by 10%, even when the gap is within the error margins.
- **Best**: in how many tables the corpus came first.
- **Best or tie**: in how many tables it was best or tied with the best, that is, not measurably worse.
  This column is more reliable than Average rank for choosing a corpus.
- **Results**: how many tables include the corpus.

| Corpus | Average rank | Best | Best or tie | Results |
|---|---|---|---|---|
| Dampf_v2tm | 2.17 | 4 | 9 | 12 |
| Dampf_v2 | 2.75 | 2 | 9 | 12 |
| Dampf_v3 | 2.92 | 2 | 8 | 12 |
| Trist_v5 | 3.92 | 2 | 8 | 12 |
| Trist_v4 | 4.08 | 2 | 9 | 12 |
| Bart_v5 | 5.17 | 0 | 5 | 12 |
