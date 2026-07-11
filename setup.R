# =============================================================================
# setup.R  --  Install every R package needed to reproduce the analyses in
#              "Shed Some Fear" (CHI '24, https://doi.org/10.1145/3613904.3641909)
#
# Run this ONCE before running run_all.R / game.R / game-logs.R:
#   - In RStudio:  open this file and click "Source"
#   - In a shell:  Rscript setup.R
# =============================================================================

# Packages loaded by game.R and game-logs.R plus their run-time dependencies.
# All are available from CRAN (including 'colleyRstats', Mark Colley's helper
# package: https://github.com/M-Colley/colleyRstats).
required <- c(
  # analysis + reporting helpers
  "colleyRstats",   # checkAssumptionsForAnova(), reportART(), rFromNPAV(), ...
  "ARTool",         # aligned rank transform (non-parametric factorial ANOVA)
  "rstatix",        # REQUIRED by colleyRstats::checkAssumptionsForAnova()
                    #   (only a *Suggests* of colleyRstats, so not auto-installed)
  "report",         # report::report_participants()
  "reporttools",    # tableContinuous() descriptive tables
  "effectsize",     # effect sizes used by the reporting helpers
  # data wrangling / IO
  "readxl", "dplyr", "tidyr", "stringr", "lubridate",
  # plotting
  "ggplot2", "ggsignif", "patchwork", "scales", "wesanderson", "Hmisc",
  # tables / misc used across the scripts
  "xtable", "stargazer", "performance", "equatiomatic",
  # post-hoc test backend used by reportDunnTestTable()
  "dunn.test", "FSA"
)

installed <- rownames(installed.packages())
missing   <- setdiff(required, installed)

if (length(missing)) {
  message("Installing ", length(missing), " missing package(s): ",
          paste(missing, collapse = ", "))
  install.packages(missing, repos = "https://cloud.r-project.org")
} else {
  message("All required packages are already installed.")
}

# Report what could not be loaded (if any) so problems surface early.
invisible(lapply(required, function(p) {
  ok <- requireNamespace(p, quietly = TRUE)
  message(sprintf("  [%s] %s", ifelse(ok, "OK ", "!! "), p))
}))

message("\nSetup complete. R version used for the paper: 4.3.2 (Dec 2023).\n",
        "Next: source('run_all.R') or open game.R in RStudio.")
