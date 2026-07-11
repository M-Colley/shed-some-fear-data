# --- Portable working-directory setup -------------------------------------
# Sets the working directory to the folder that contains this script, whether
# it is run interactively in RStudio or non-interactively via `Rscript game.R`.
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
# --------------------------------------------------------------------------

library(colleyRstats)
colleyRstats::colleyRstats_setup()

library(performance)
library(scales)
library(patchwork)
library(ggsignif)
library(stargazer)
library(reporttools)
library(xtable)
library(equatiomatic)
library(ARTool)
library(dplyr)
library(tidyr)
library(readxl)
library(wesanderson)

# Ensure the figure output directory exists (ggsave does not create it).
dir.create("plots", showWarnings = FALSE, recursive = TRUE)

# Figure device: cairo_pdf embeds fonts nicely, but is unavailable on R builds
# without cairo (e.g. some headless Linux). Fall back to the base pdf device
# there so the analysis still runs. Used in the ggsave() calls below.
plot_device <- if (isTRUE(capabilities("cairo"))) cairo_pdf else "pdf"


main_df <- read_xlsx(path = "game-data.xlsx", sheet = "Results", progress = TRUE)

main_df <- as.data.frame(main_df)
names(main_df)


# Make sure the subject column is a factor
main_df$GazeMouse <- as.factor(main_df$GazeMouse)
main_df$Days <- as.factor(main_df$Days)
main_df$ID <- as.factor(main_df$ID)

levels(main_df$ID)

# perceived competence
# Competence_veryGood	Competence_good	Competence_goodAfterTime	Competence_satisfied	Competence_skilled	Competence_notGood
main_df$Competence_notGood_reversed <- 8 - main_df$Competence_notGood


main_df$competence <- rowSums(main_df[, c("Competence_veryGood", "Competence_good", "Competence_goodAfterTime", "Competence_satisfied", "Competence_skilled", "Competence_notGood_reversed")]) / 6.0

# Visual appeal
# Visuals_styl	Visuals_2lookFeel	Visuals_aesthetics
main_df$visual_appeal <- rowSums(main_df[, c("Visuals_styl", "Visuals_2lookFeel", "Visuals_aesthetics")]) / 3.0


# enjoyment
# Enjoyment_enjoyed	Enjoyment_liked	Enjoyment_boring --> weg woher kam das	Enjoyment_fun	Enjoyment_entertaining	Enjoyment_6goodTime

main_df$enjoyment <- rowSums(main_df[, c("Enjoyment_enjoyed", "Enjoyment_liked", "Enjoyment_fun", "Enjoyment_entertaining", "Enjoyment_6goodTime")]) / 5.0


# Digital eye strain
# all, external symptoms, internal symptoms, VR-specific symptoms
# DESBefore_burn	DESBefore_irritated	DESBefore_dry	DESBefore_strain	DESBefore_ache
# DESBefore_tearing	DESBefore_blurred	DESBefore_double	DESBefore_soreness	DESBefore_watering
# DESBefore_hot	DESBefore_foreignBody	DESBefore_blinking	DESBefore_redness	DESBefore_heavy	DESBefore_light	DESBefore_neck	DESBefore_worsenSight	DESBefore_coloredHalos	DESBefore_shoulder	DESBefore_concedntrating

main_df$external_before <- rowSums(main_df[, c("DESBefore_burn", "DESBefore_irritated", "DESBefore_tearing", "DESBefore_watering", "DESBefore_hot")]) / 5.0
main_df$internal_before <- rowSums(main_df[, c("DESBefore_strain", "DESBefore_ache", "DESBefore_blurred", "DESBefore_double", "DESBefore_soreness")]) / 5.0
# main_df$vr_before <- rowSums(main_df[, c("DESBefore_blurred", "DESBefore_double", "DESBefore_light", "")]) / 2.0
# main_df$all_des_before <- external_before + internal_before

main_df$external_after <- rowSums(main_df[, c("DESAfter_burn", "DESAfter_irritated", "DESAfter_tearing", "DESAfter_watering", "DESAfter_hot")]) / 5.0
main_df$internal_after <- rowSums(main_df[, c("DESAfter_strain", "DESAfter_ache", "DESAfter_blurred", "DESAfter_double", "DESAfter_soreness")]) / 5.0


main_df$internal_diff <- main_df$internal_after - main_df$internal_before
main_df$external_diff <- main_df$external_after - main_df$external_before

main_df$dryEye_before <- main_df[, c("DESBefore_dry")]
main_df$dryEye_after <- main_df[, c("DESAfter_dry")]


main_df$dryEye_diff <- main_df$dryEye_after - main_df$dryEye_before

main_df |>
  group_by(ID) |>
  count() |>
  print(n = 22)

# "P23" hat zwei mal Days = 3
main_df <- subset(main_df, ID %!in% c("P10", "P22", "P20", "P23"))
main_df |>
  group_by(ID) |>
  count()


main_df$ID <- as.character(main_df$ID)
main_df$ID <- as.factor(main_df$ID)


levels(main_df$ID)


vars <- main_df[, c("visual_appeal", "enjoyment", "competence", "internal_diff", "external_diff", "dryEye_diff")]
group <- main_df[, c("GazeMouse")]

## display default statistics, only use a subset of observations, grouped analysis
tableContinuous(vars = vars, group = group, prec = 2, cap = "Table of scores.", lab = "tab:_descr_stat")


### DES internal ####
checkAssumptionsForAnova(data = main_df, y = "internal_diff", factors = c("GazeMouse", "Days"))

reportMeanAndSD(data = main_df, iv = "GazeMouse", dv = "internal_diff")

main_df |> ggplot() +
  aes(x = Days, y = internal_diff, fill = GazeMouse, colour = GazeMouse, group = GazeMouse) +
  scale_colour_manual(values = wes_palette("Cavalcanti1", n = 5)) +
  ylab("Internal DES") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.75, 0.84)) +
  xlab("Day") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "point", size = 4.0, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linetype = "dashed", linewidth = 1, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linewidth = 2) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .5, position = position_dodge(width = 0.1)) # 95 % mean_cl_normal is 95% confidence intervals
ggsave("plots/internal_diff_repetition_gaze.pdf", width = 12, height = 9, device = plot_device)


modelArt <- art(internal_diff ~ GazeMouse * Days + Error(ID / Days), data = main_df) |> anova()
modelArt
reportART(modelArt, dv = "differences in internal ocular symptoms")


rFromNPAV(pvalue = 0.004, N = 90)
rFromNPAV(pvalue = 0.756, N = 90)
rFromNPAV(pvalue = 0.92, N = 90)

# anova_test(data = main_df, dv = internal_diff, wid = ID, within = c(Days), between = GazeMouse)


### DES external ####

checkAssumptionsForAnova(data = main_df, y = "external_diff", factors = c("GazeMouse", "Days"))

reportMeanAndSD(data = main_df, iv = "GazeMouse", dv = "external_diff")

modelArt <- art(external_diff ~ GazeMouse * Days + Error(ID / Days), data = main_df) |> anova()
modelArt
reportART(modelArt, dv = "difference in external ocular symptoms")

rFromNPAV(pvalue = 0.44, N = 90)
rFromNPAV(pvalue = 0.80, N = 90)
rFromNPAV(pvalue = 0.66, N = 90)

# anova_test(data = main_df, dv = external_diff, wid = ID, within = c(Days), between = GazeMouse)
# test <- main_df[44:45,]


### DES Dry Eye ###

checkAssumptionsForAnova(data = main_df, y = "dryEye_diff", factors = c("GazeMouse", "Days"))
# model <- np.anova(formel = dryEye_diff ~ GazeMouse * Days + Error(ID/Days), data = main_df, method = 0, compact = T)
# model

# reportNPAV(model = model, dv = "difference in dry eyes")
reportMeanAndSD(data = main_df, iv = "GazeMouse", dv = "dryEye_diff")


main_df |> ggplot() +
  aes(x = Days, y = dryEye_diff, fill = GazeMouse, colour = GazeMouse, group = GazeMouse) +
  scale_colour_manual(values = wes_palette("Cavalcanti1", n = 5)) +
  ylab("Dry Eye") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.75, 0.84)) +
  xlab("Day") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "point", size = 4.0, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linetype = "dashed", linewidth = 1, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linewidth = 2) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .5, position = position_dodge(width = 0.1)) # 95 % mean_cl_normal is 95% confidence intervals
ggsave("plots/dryEye_diff.pdf", width = 12, height = 9, device = plot_device)


modelArt <- art(dryEye_diff ~ GazeMouse * Days + Error(ID / Days), data = main_df) |> anova()
modelArt

reportART(modelArt, dv = "difference in dry eyes")
reportMeanAndSD(data = main_df, iv = "Days", dv = "dryEye_diff")
reportDunnTestTable(data = main_df, iv = "Days", dv = "dryEye_diff", orderByP = TRUE)

rFromNPAV(pvalue = 0.00059, N = 90)
rFromNPAV(pvalue = 0.089, N = 90)
rFromNPAV(pvalue = 0.50, N = 90)

#### competence ####

checkAssumptionsForAnova(data = main_df, y = "competence", factors = c("GazeMouse", "Days"))


reportMeanAndSD(data = main_df, iv = "GazeMouse", dv = "competence")

# anova_test(data = main_df, dv = competence, wid = ID, within = c(Days), between = c(GazeMouse))
# aov(formula = competence ~ GazeMouse * Days + Error(ID/Days), data = main_df) |> report()


main_df |> ggplot() +
  aes(x = Days, y = competence, fill = GazeMouse, colour = GazeMouse, group = GazeMouse) +
  scale_colour_manual(values = wes_palette("Cavalcanti1", n = 5)) +
  ylab("Competence") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.25, 0.86)) +
  xlab("Days") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "point", size = 4.0, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linetype = "dashed", linewidth = 1, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linewidth = 2) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .5, position = position_dodge(width = 0.1)) # 95 % mean_cl_normal is 95% confidence intervals
ggsave("plots/competence_days_interaction.pdf", width = 12, height = 9, device = plot_device)


modelArt <- art(competence ~ GazeMouse * Days + Error(ID / Days), data = main_df) |> anova()
modelArt
reportART(modelArt, dv = "competence")

rFromNPAV(pvalue = 0.175, N = 90)
rFromNPAV(pvalue = 0.000037, N = 90)
rFromNPAV(pvalue = 0.0063, N = 90)


# anova_test(data = main_df, dv = competence, wid = ID, within = c(Days), between = GazeMouse)


#### visual_appeal ####
checkAssumptionsForAnova(data = main_df, y = "visual_appeal", factors = c("GazeMouse", "Days"))

reportMeanAndSD(data = main_df, iv = "GazeMouse", dv = "visual_appeal")

main_df |> ggplot() +
  aes(x = Days, y = visual_appeal, fill = GazeMouse, colour = GazeMouse, group = GazeMouse) +
  scale_colour_manual(values = wes_palette("Cavalcanti1", n = 5)) +
  ylab("Visual Appeal") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.75, 0.84)) +
  xlab("Repetition") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "point", size = 4.0, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linetype = "dashed", linewidth = 1, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linewidth = 2) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .5, position = position_dodge(width = 0.1)) # 95 % mean_cl_normal is 95% confidence intervals
ggsave("plots/visual_appeal.pdf", width = 12, height = 9, device = plot_device)


modelArt <- art(visual_appeal ~ GazeMouse * Days + Error(ID / Days), data = main_df) |> anova()
modelArt
reportART(modelArt, dv = "visual appeal")

rFromNPAV(pvalue = 0.62, N = 90)
rFromNPAV(pvalue = 0.78, N = 90)
rFromNPAV(pvalue = 0.84, N = 90)

#### enjoyment ####
checkAssumptionsForAnova(data = main_df, y = "enjoyment", factors = c("GazeMouse", "Days"))


reportMeanAndSD(data = main_df, iv = "GazeMouse", dv = "enjoyment")
main_df |> ggplot() +
  aes(x = Days, y = enjoyment, fill = GazeMouse, colour = GazeMouse, group = GazeMouse) +
  scale_colour_manual(values = wes_palette("Cavalcanti1", n = 5)) +
  ylab("Enjoyment") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.75, 0.84)) +
  xlab("Repetition") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "point", size = 4.0, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linetype = "dashed", linewidth = 1, aes(group = 1)) +
  stat_summary(fun = mean, geom = "line", linewidth = 2) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .5, position = position_dodge(width = 0.1)) # 95 % mean_cl_normal is 95% confidence intervals
ggsave("plots/user_enjoyment.pdf", width = 12, height = 9, device = plot_device)


modelArt <- art(enjoyment ~ GazeMouse * Days + Error(ID / Days), data = main_df) |> anova()
modelArt
reportART(modelArt, dv = "user enjoyment")

rFromNPAV(pvalue = 0.18, N = 90)
rFromNPAV(pvalue = 0.56, N = 90)
rFromNPAV(pvalue = 0.30, N = 90)


#### Demographic ####


demo_df <- read_xlsx(path = "game-demographic.xlsx", sheet = "demo", progress = TRUE)
demo_df <- as.data.frame(demo_df)
names(demo_df)

# only take those who finished all trials
demo_df <- subset(demo_df, ParticipantID %in% levels(main_df$ID))
demo_df$ParticipantID <- as.factor(demo_df$ParticipantID)

report::report_participants(demo_df)
# remove duplicates based on ParticipantID
demo_df <- demo_df[!duplicated(demo_df$ParticipantID), ]

mean(demo_df$age)
sd(demo_df$age)

range(demo_df$age)

# A1 Female, A2 male
table(demo_df$gender)


# A2 Middle school, A3 high school, A4 college
table(demo_df$education)


# A2 student, A3 employee, A4 self-employed
table(demo_df$job)


# hours per day
mean(demo_df$screentime)
sd(demo_df$screentime)

# we = weekends
table(demo_df$games)

table(demo_df$jumpnrun)


mean(demo_df$funGames)
sd(demo_df$funGames)


merge_data <- main_df[, c("ID", "GazeMouse")]
demo_df <- left_join(demo_df, merge_data, by = c("ParticipantID" = "ID"))
demo_df <- demo_df |> distinct(ParticipantID, .keep_all = TRUE)


kruskal.test(x = demo_df$age, g = demo_df$GazeMouse)
kruskal.test(x = demo_df$screentime, g = demo_df$GazeMouse)
kruskal.test(x = demo_df$funGames, g = demo_df$GazeMouse)

# A1 Female, A2 male
demo_df |>
  group_by(GazeMouse) |>
  count(gender)

fisher.test(x = demo_df$gender, y = demo_df$GazeMouse)
chisq.test(x = demo_df$gender, y = demo_df$GazeMouse)


#### FINAL ####
final_df <- read_xlsx(path = "game-final.xlsx", sheet = "final", progress = TRUE)
final_df <- as.data.frame(final_df)
names(final_df)


final_df <- subset(final_df, ID %in% levels(main_df$ID))


final_df$ID <- as.factor(final_df$ID)
final_df$eyeQuality <- as.numeric(final_df$eyeQuality)


mean(final_df$eyeQuality, na.rm = TRUE)
sd(final_df$eyeQuality, na.rm = TRUE)
