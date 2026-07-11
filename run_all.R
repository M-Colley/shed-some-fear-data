# =============================================================================
# run_all.R  --  Reproduce every result and figure from
#   Colley et al. (2024) "Effects of a Gaze-Based 2D Platform Game on User
#   Enjoyment, Perceived Competence, and Digital Eye Strain." CHI '24.
#   https://doi.org/10.1145/3613904.3641909
#
# Prerequisite: run setup.R once to install the required packages.
#
#   - In RStudio:  open this file and click "Source"
#   - In a shell:  Rscript run_all.R
#
# Outputs:
#   * Statistical results are printed to the console (APA-formatted LaTeX
#     snippets from the colleyRstats reporting helpers).
#   * Figures are written to ./plots/ as PDFs.
# =============================================================================

# Make the working directory the folder that contains this script, whether run
# interactively (RStudio) or non-interactively (Rscript).
local({
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  script_dir <- if (length(file_arg)) {
    dirname(normalizePath(sub("^--file=", "", file_arg)))
  } else if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
    dirname(normalizePath(rstudioapi::getActiveDocumentContext()$path))
  } else {
    getwd()
  }
  setwd(script_dir)
})

# Make sure the figure output directory exists (ggsave does not create it).
dir.create("plots", showWarnings = FALSE, recursive = TRUE)

# Make sure the telemetry logs are extracted (game-logs.R reads ./Logfiles).
if (!dir.exists("Logfiles") || length(list.dirs("Logfiles", recursive = FALSE)) == 0) {
  if (file.exists("Logfiles.zip")) {
    message("Unzipping Logfiles.zip (~140 MB) ...")
    utils::unzip("Logfiles.zip")
  } else {
    stop("./Logfiles not found and Logfiles.zip missing - see README, Quick start step 2.")
  }
}

message("== 1/2  Questionnaire analysis (game.R) ==")
source("game.R", echo = FALSE)

message("== 2/2  Behavioural log analysis (game-logs.R) ==")
message("   (parses ~140 MB of per-session logs in ./Logfiles - this can take a minute)")
source("game-logs.R", echo = FALSE)

message("\nDone. See ./plots for the generated figures.")
