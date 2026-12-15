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
| 1 | Dampf_v2 | 1.529648 ± 0.011408 | 6.397306 | 60.562 ± 0.395 | 4.356566 | — | — | best |
| 2 | Trist_v5 | 1.593228 ± 0.011137 | 6.208700 | 57.542 ± 0.400 | 4.668772 | 0.063580 | 0.022545 | worse |
| 3 | Dampf_v2tm | 1.608161 ± 0.011306 | 6.413608 | 59.980 ± 0.396 | 4.748706 | 0.078513 | 0.022714 | worse |
| 4 | Bart_v5 | 1.663813 ± 0.011497 | 6.483051 | 55.686 ± 0.402 | 5.104579 | 0.134165 | 0.022905 | worse |
| 5 | Trist_v4 | 1.696989 ± 0.011192 | 6.408795 | 57.680 ± 0.399 | 5.193698 | 0.167341 | 0.022600 | worse |
| 6 | Dampf_v3 | 1.750511 ± 0.011326 | 6.503280 | 54.078 ± 0.403 | 5.539080 | 0.220863 | 0.022734 | worse |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2 | 1.622867 ± 0.011349 | 6.887532 | 57.120 ± 0.387 | 4.956549 | — | — | best |
| 2 | Dampf_v2tm | 1.658362 ± 0.011282 | 6.838258 | 57.077 ± 0.387 | 5.170938 | 0.035495 | 0.022631 | worse |
| 3 | Trist_v5 | 1.670990 ± 0.011312 | 6.828746 | 56.336 ± 0.388 | 5.273117 | 0.048123 | 0.022661 | worse |
| 4 | Bart_v5 | 1.722014 ± 0.011612 | 7.205104 | 54.528 ± 0.390 | 5.660381 | 0.099147 | 0.022961 | worse |
| 5 | Trist_v4 | 1.735237 ± 0.011063 | 6.823428 | 54.767 ± 0.390 | 5.584607 | 0.112370 | 0.022412 | worse |
| 6 | Dampf_v3 | 1.796227 ± 0.011001 | 6.958004 | 50.502 ± 0.391 | 5.957432 | 0.173360 | 0.022350 | worse |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Trist_v4 | 1.839288 ± 0.012030 | 7.368909 | 44.081 ± 0.389 | 5.865068 | — | — | best |
| 2 | Dampf_v2tm | 1.853556 ± 0.012273 | 7.591213 | 44.314 ± 0.389 | 5.928247 | 0.014268 | 0.024303 | tie |
| 3 | Dampf_v3 | 1.864922 ± 0.012152 | 7.407183 | 43.842 ± 0.388 | 5.964529 | 0.025634 | 0.024182 | worse |
| 4 | Trist_v5 | 1.875148 ± 0.012289 | 7.451523 | 43.303 ± 0.388 | 5.998432 | 0.035860 | 0.024319 | worse |
| 5 | Bart_v5 | 1.879401 ± 0.012821 | 7.771330 | 43.468 ± 0.388 | 6.118192 | 0.040113 | 0.024851 | worse |
| 6 | Dampf_v2 | 1.883931 ± 0.012224 | 7.493790 | 43.615 ± 0.388 | 6.038498 | 0.044643 | 0.024254 | worse |

## IQ2_XXS

### Test: arcc

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Bart_v5 | 0.417260 ± 0.004469 | 2.576139 | 78.778 ± 0.331 | 1.467897 | — | — | best |
| 2 | Dampf_v3 | 0.450852 ± 0.004310 | 2.505963 | 78.601 ± 0.332 | 1.513044 | 0.033592 | 0.008779 | worse |
| 3 | Trist_v4 | 0.453925 ± 0.004362 | 2.541965 | 78.412 ± 0.333 | 1.513979 | 0.036665 | 0.008831 | worse |
| 4 | Dampf_v2 | 0.470862 ± 0.004452 | 2.620925 | 78.516 ± 0.332 | 1.543026 | 0.053602 | 0.008921 | worse |
| 5 | Trist_v5 | 0.471639 ± 0.004522 | 2.518800 | 77.922 ± 0.335 | 1.558801 | 0.054379 | 0.008991 | worse |
| 6 | Dampf_v2tm | 0.472066 ± 0.004504 | 2.584929 | 78.327 ± 0.333 | 1.544861 | 0.054806 | 0.008973 | worse |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Bart_v5 | 0.479457 ± 0.005212 | 3.131323 | 76.912 ± 0.330 | 1.597604 | — | — | best |
| 2 | Dampf_v3 | 0.505169 ± 0.004983 | 3.145542 | 77.188 ± 0.328 | 1.640268 | 0.025712 | 0.010195 | worse |
| 3 | Trist_v4 | 0.513976 ± 0.005105 | 3.242992 | 77.243 ± 0.328 | 1.650583 | 0.034519 | 0.010317 | worse |
| 4 | Dampf_v2tm | 0.519244 ± 0.005111 | 3.184781 | 76.752 ± 0.331 | 1.668458 | 0.039787 | 0.010323 | worse |
| 5 | Trist_v5 | 0.524512 ± 0.005192 | 3.096078 | 76.495 ± 0.332 | 1.680275 | 0.045055 | 0.010404 | worse |
| 6 | Dampf_v2 | 0.527852 ± 0.005118 | 3.172807 | 76.397 ± 0.332 | 1.676845 | 0.048395 | 0.010330 | worse |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Trist_v4 | 0.609750 ± 0.005993 | 3.652539 | 65.245 ± 0.373 | 1.716433 | — | — | best |
| 2 | Dampf_v3 | 0.614227 ± 0.006124 | 3.714865 | 65.404 ± 0.372 | 1.722908 | 0.004477 | 0.012117 | tie |
| 3 | Dampf_v2 | 0.619643 ± 0.006204 | 3.744099 | 65.031 ± 0.373 | 1.726783 | 0.009893 | 0.012197 | tie |
| 4 | Dampf_v2tm | 0.626120 ± 0.006258 | 3.880218 | 65.104 ± 0.373 | 1.739769 | 0.016370 | 0.012251 | worse |
| 5 | Trist_v5 | 0.633592 ± 0.006209 | 3.837101 | 65.043 ± 0.373 | 1.755349 | 0.023842 | 0.012202 | worse |
| 6 | Bart_v5 | 0.645747 ± 0.006334 | 3.991218 | 64.559 ± 0.374 | 1.796663 | 0.035997 | 0.012327 | worse |

## IQ3_S

### Test: arcc

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Bart_v5 | 0.058456 ± 0.000951 | 0.429871 | 92.124 ± 0.218 | 1.054761 | — | — | best |
| 2 | Trist_v5 | 0.060989 ± 0.000909 | 0.416200 | 92.124 ± 0.218 | 1.057622 | 0.002533 | 0.001860 | worse |
| 3 | Dampf_v2 | 0.061753 ± 0.000893 | 0.458288 | 92.052 ± 0.219 | 1.057919 | 0.003297 | 0.001844 | worse |
| 4 | Dampf_v2tm | 0.062385 ± 0.000908 | 0.461580 | 92.052 ± 0.219 | 1.058251 | 0.003929 | 0.001859 | worse |
| 5 | Trist_v4 | 0.065898 ± 0.000964 | 0.484968 | 91.882 ± 0.221 | 1.064917 | 0.007442 | 0.001915 | worse |
| 6 | Dampf_v3 | 0.067277 ± 0.001009 | 0.475701 | 91.948 ± 0.220 | 1.065686 | 0.008821 | 0.001960 | worse |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Bart_v5 | 0.067703 ± 0.001058 | 0.522717 | 90.594 ± 0.229 | 1.062842 | — | — | best |
| 2 | Trist_v5 | 0.068799 ± 0.001082 | 0.515937 | 90.570 ± 0.229 | 1.062867 | 0.001096 | 0.002140 | tie |
| 3 | Dampf_v2 | 0.071112 ± 0.001142 | 0.551001 | 90.466 ± 0.230 | 1.067199 | 0.003409 | 0.002200 | worse |
| 4 | Dampf_v2tm | 0.071863 ± 0.001222 | 0.565403 | 90.472 ± 0.230 | 1.067533 | 0.004160 | 0.002280 | worse |
| 5 | Trist_v4 | 0.073417 ± 0.001149 | 0.548937 | 90.435 ± 0.230 | 1.072443 | 0.005714 | 0.002207 | worse |
| 6 | Dampf_v3 | 0.076141 ± 0.001242 | 0.584756 | 90.441 ± 0.230 | 1.074186 | 0.008438 | 0.002300 | worse |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2tm | 0.091262 ± 0.001688 | 0.692864 | 86.164 ± 0.270 | 1.080625 | — | — | best |
| 2 | Trist_v4 | 0.091985 ± 0.001709 | 0.683183 | 86.011 ± 0.272 | 1.077789 | 0.000723 | 0.003397 | tie |
| 3 | Dampf_v3 | 0.092184 ± 0.001691 | 0.705918 | 85.870 ± 0.273 | 1.082290 | 0.000922 | 0.003379 | tie |
| 4 | Trist_v5 | 0.092605 ± 0.001775 | 0.695526 | 85.938 ± 0.272 | 1.072447 | 0.001343 | 0.003463 | tie |
| 5 | Dampf_v2 | 0.092930 ± 0.001729 | 0.716493 | 86.097 ± 0.271 | 1.081214 | 0.001668 | 0.003417 | tie |
| 6 | Bart_v5 | 0.095704 ± 0.001734 | 0.732644 | 85.797 ± 0.273 | 1.086434 | 0.004442 | 0.003422 | worse |

## Q4_K_M

### Test: arcc

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Trist_v5 | 0.011651 ± 0.000208 | 0.092047 | 96.242 ± 0.154 | 1.011264 | — | — | best |
| 2 | Dampf_v2 | 0.011935 ± 0.000207 | 0.096664 | 96.307 ± 0.152 | 1.010818 | 0.000284 | 0.000415 | tie |
| 3 | Bart_v5 | 0.011979 ± 0.000221 | 0.093369 | 96.137 ± 0.156 | 1.009936 | 0.000328 | 0.000429 | tie |
| 4 | Dampf_v2tm | 0.012154 ± 0.000207 | 0.100696 | 96.222 ± 0.154 | 1.011403 | 0.000503 | 0.000415 | worse |
| 5 | Dampf_v3 | 0.012205 ± 0.000206 | 0.105475 | 96.150 ± 0.156 | 1.013116 | 0.000554 | 0.000414 | worse |
| 6 | Trist_v4 | 0.012347 ± 0.000217 | 0.101587 | 96.176 ± 0.155 | 1.012959 | 0.000696 | 0.000425 | worse |

### Test: mmlu

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Bart_v5 | 0.014633 ± 0.000364 | 0.112317 | 95.527 ± 0.162 | 1.010651 | — | — | best |
| 2 | Trist_v5 | 0.014823 ± 0.000370 | 0.117693 | 95.441 ± 0.163 | 1.011077 | 0.000190 | 0.000734 | tie |
| 3 | Dampf_v2tm | 0.014882 ± 0.000367 | 0.117874 | 95.362 ± 0.165 | 1.008377 | 0.000249 | 0.000731 | tie |
| 4 | Dampf_v2 | 0.015059 ± 0.000422 | 0.116176 | 95.331 ± 0.165 | 1.009741 | 0.000426 | 0.000786 | tie |
| 5 | Trist_v4 | 0.015101 ± 0.000438 | 0.117930 | 95.551 ± 0.161 | 1.011631 | 0.000468 | 0.000802 | tie |
| 6 | Dampf_v3 | 0.015370 ± 0.000433 | 0.115507 | 95.380 ± 0.164 | 1.009872 | 0.000737 | 0.000797 | tie |

### Test: wiki

| # | Corpus | Mean KLD | 99% KLD | Same top p (%) | PPL(Q)/PPL(base) | Diff. to best | Margin sum | vs. best |
|---|---|---|---|---|---|---|---|---|
| 1 | Dampf_v2tm | 0.022160 ± 0.000778 | 0.155967 | 92.794 ± 0.202 | 1.012779 | — | — | best |
| 2 | Dampf_v3 | 0.022218 ± 0.000831 | 0.149747 | 93.137 ± 0.198 | 1.014031 | 0.000058 | 0.001609 | tie |
| 3 | Bart_v5 | 0.022360 ± 0.000520 | 0.172456 | 92.978 ± 0.200 | 1.021491 | 0.000200 | 0.001298 | tie |
| 4 | Trist_v4 | 0.022431 ± 0.000907 | 0.156597 | 92.917 ± 0.201 | 1.015669 | 0.000271 | 0.001685 | tie |
| 5 | Dampf_v2 | 0.022432 ± 0.000762 | 0.155003 | 93.021 ± 0.199 | 1.011757 | 0.000272 | 0.001540 | tie |
| 6 | Trist_v5 | 0.022574 ± 0.000699 | 0.156138 | 92.892 ± 0.201 | 1.013629 | 0.000414 | 0.001477 | tie |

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
| Bart_v5 | 3.00 | 5 | 7 | 12 |
| Dampf_v2tm | 3.17 | 2 | 4 | 12 |
| Trist_v5 | 3.42 | 1 | 5 | 12 |
| Dampf_v2 | 3.58 | 2 | 7 | 12 |
| Trist_v4 | 3.75 | 2 | 5 | 12 |
| Dampf_v3 | 4.08 | 0 | 4 | 12 |
