# Shed Some Fear — Data & Analysis Code

Data and R analysis scripts for the CHI '24 paper:

> ## Effects of a Gaze-Based 2D Platform Game on User Enjoyment, Perceived Competence, and Digital Eye Strain

[![DOI](https://img.shields.io/badge/DOI-10.1145%2F3613904.3641909-blue)](https://doi.org/10.1145/3613904.3641909)
[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey)](https://creativecommons.org/licenses/by/4.0/)
[![R ≥ 4.2](https://img.shields.io/badge/R-%E2%89%A5%204.2-276DC3)](https://www.r-project.org/)

### Authors

| Author | Affiliation | Contact |
|---|---|---|
| **Mark Colley** | Institute of Media Informatics, Ulm University, Germany · Cornell University, New York, USA | mark.colley@uni-ulm.de · [ORCID 0000-0001-5207-5029](https://orcid.org/0000-0001-5207-5029) |
| **Beate Wanner** | Institute of Media Informatics, Ulm University, Germany | beate.wanner@uni-ulm.de |
| **Max Rädler** | Institute of Media Informatics, Ulm University, Germany | max.raedler@uni-ulm.de |
| **Marcel Rötzer** | Institute of Media Informatics, Ulm University, Germany | marcel.roetzer@uni-ulm.de |
| **Julian Frommel** | Utrecht University, The Netherlands | j.frommel@uu.nl |
| **Teresa Hirzle** | University of Copenhagen, Denmark | tehi@di.ku.dk |
| **Pascal Jansen** | Institute of Media Informatics, Ulm University, Germany | pascal.jansen@uni-ulm.de |
| **Enrico Rukzio** | Institute of Media Informatics, Ulm University, Germany | enrico.rukzio@uni-ulm.de |

**Published in:** *Proceedings of the CHI Conference on Human Factors in Computing
Systems (CHI '24), May 11–16, 2024, Honolulu, HI, USA.* ACM.
DOI: [10.1145/3613904.3641909](https://doi.org/10.1145/3613904.3641909) ·
© 2024 the authors, licensed under CC-BY 4.0.

---

## About

*"Shed Some Fear"* is a 2D platform game controlled with **eye gaze + keyboard**
or **mouse + keyboard**. In a five-day, longitudinal, between-subjects study
(**N = 17**), the two input methods were compared with respect to **player
enjoyment**, **perceived competence**, and **digital eye strain (DES)**.

This repository contains the **study data** and the **R scripts** that produce
every statistical result and figure reported in the paper.

| Script | Analyses | Data |
|---|---|---|
| `game.R` | Questionnaires: competence, enjoyment, visual appeal, DES (internal / external / dry-eye), demographics, final survey | `game-*.xlsx` |
| `game-logs.R` | Behavioural telemetry: max coins, player↔bat companion distance, blink rate, playing duration, distance to monitor | `Logfiles/` |

> ### 🔒 Privacy note
> Participant identifiers in this release have been **pseudonymised** to neutral
> codes `P01`…`P24`. The original codes encoded personal information; they have
> been replaced throughout the data **and** the scripts' hard-coded exclusion
> lists (the two must match, or the analysis breaks). Note that the two `P18`/`P19`
> records are almost certainly the same participant recorded under two codes.

---

## Quick start

**Requirements:** [R](https://www.r-project.org/) ≥ 4.2 (the paper used 4.3.2).
[RStudio](https://posit.co/download/rstudio-desktop/) recommended, not required.

```r
# 1. Install all dependencies (once), from this folder:
Rscript setup.R          # or open setup.R in RStudio and click "Source"

# 2. Run both analyses:
Rscript run_all.R        # or open run_all.R in RStudio and click "Source"
```

Or run them individually: `Rscript game.R` / `Rscript game-logs.R`. Statistical
results print to the console (APA-formatted LaTeX snippets); `game.R` writes its
five figures to `plots/`. The scripts locate their own folder automatically, so
they work both in RStudio and via `Rscript`.

All packages are on CRAN, including
**[`colleyRstats`](https://github.com/M-Colley/colleyRstats)** (analysis/reporting
helpers) and **[`ARTool`](https://cran.r-project.org/package=ARTool)** (the aligned
rank transform used for the non-parametric factorial ANOVAs).

---

## Contents

```
game-data.xlsx          questionnaire data, per session   (sheet "Results")
game-demographic.xlsx   demographics                      (sheet "demo")
game-final.xlsx         end-of-study survey               (sheet "final")
Logfiles/               per-participant in-game telemetry (CSV)
game.R, game-logs.R     analysis scripts
setup.R, run_all.R      install dependencies / run everything
CODEBOOK.md             variable-by-variable data dictionary
CITATION.cff            machine-readable citation
```

See **[CODEBOOK.md](CODEBOOK.md)** for every column and derived variable.

---

## Results → paper

| Result (paper section) | Statistic |
|---|---|
| Internal DES higher with gaze (§5.5.1) | ART, *F*(1,16) = 11.12, *p* = .004 |
| Competence increases over days (§5.3) | ART, *F*(4,64) = 7.75, *p* < .001 |
| Competence gaze × day interaction (§5.3) | ART, *F*(4,64) = 3.95, *p* = .006 |
| Dry-eye effect of day (§5.5.3) | ART, *F*(4,64) = 5.65, *p* < .001 |
| Companion distance higher with gaze (§5.6) | ART, *F*(1,12) = 7.62, *p* = .017 |
| Enjoyment, visual appeal, external DES | no significant effects |

---

## Citation

If you use this data or code, please cite the paper (see [CITATION.cff](CITATION.cff)):

```bibtex
@inproceedings{colley2024shedsomefear,
  author    = {Colley, Mark and Wanner, Beate and R{\"a}dler, Max and R{\"o}tzer, Marcel
               and Frommel, Julian and Hirzle, Teresa and Jansen, Pascal and Rukzio, Enrico},
  title     = {Effects of a Gaze-Based 2D Platform Game on User Enjoyment,
               Perceived Competence, and Digital Eye Strain},
  booktitle = {Proceedings of the CHI Conference on Human Factors in Computing Systems (CHI '24)},
  year      = {2024},
  publisher = {Association for Computing Machinery},
  doi       = {10.1145/3613904.3641909}
}
```

## License

Released under **CC-BY 4.0**, consistent with the paper.

## Contact

Mark Colley — mark.colley@uni-ulm.de · [ORCID 0000-0001-5207-5029](https://orcid.org/0000-0001-5207-5029)
