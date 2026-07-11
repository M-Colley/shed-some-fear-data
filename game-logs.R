# --- Portable working-directory setup -------------------------------------
# Sets the working directory to the folder that contains this script (which
# must also contain the ./Logfiles directory), whether run interactively in
# RStudio or non-interactively via `Rscript game-logs.R`.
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


library(stringr)
library(lubridate)


# Get the files names
dirsGame = dir(path = "./Logfiles", pattern="*MouseLogger", recursive = FALSE, full.names = TRUE)
dirsEyeGaze = dir(path = "./Logfiles", pattern="*UnitEye", recursive = FALSE, full.names = TRUE)

main_Game <- read.csv(paste0(paste0(dirsGame[1], "/"), list.files(dirsGame[1], pattern = "*.csv", recursive = TRUE)[1]), sep = ";", row.names = NULL)
main_Game$Day <- as.integer(0)
main_Game$Time.Stamp.Only.Days <- as.Date(strptime("2022.12.14 17:58:27:517", format = "%Y.%m.%d %H:%M:%OS"))
main_Game <- main_Game[0,]



for (g in dirsGame) {
  print(g)
  filesGame = list.files(path = g, recursive = TRUE, )
  
  # define the correct path
  filesGame <- paste0(paste0(g, "/"), filesGame)
  
  main_Game_intern = do.call(rbind, lapply(filesGame, function(x) read.csv(x, stringsAsFactors = FALSE, sep = ";")))
  
  
  main_Game_intern$Subject.ID <- as.factor(main_Game_intern$Subject.ID)
  main_Game_intern$Input.Method <- as.factor(main_Game_intern$Input.Method)
  main_Game_intern$Level <- as.factor(main_Game_intern$Level)
  main_Game_intern$Time.Stamp <- strptime(main_Game_intern$Time.Stamp, format = "%Y.%m.%d %H:%M:%OS")
  main_Game_intern$Time.Stamp.Only.Days <- as.Date(main_Game_intern$Time.Stamp)
  
  first_Day <- main_Game_intern |> arrange(Time.Stamp.Only.Days) |>  filter(row_number()==1)
  
  # 1 + so that is does not start with Day 0
  main_Game_intern <- main_Game_intern |> arrange(Time.Stamp.Only.Days) |> mutate(Day=1 + floor(difftime(Time.Stamp.Only.Days, first_Day$Time.Stamp.Only.Days, units = "days")))
  
  main_Game<- rbind(main_Game, main_Game_intern)
}








main_EyeGaze <- read.csv(paste0(paste0(dirsEyeGaze[1], "/"), list.files(dirsEyeGaze[1], pattern = "*.csv", recursive = TRUE)[1]), sep = ";", row.names = NULL)
main_EyeGaze$Subject.ID <- as.character("")
main_EyeGaze$Input.Method <- as.character("")
main_EyeGaze$Time.Stamp.Only.Days <- as.Date(strptime("13.12.2022 17:58:27:517", format = "%d.%m.%Y %H:%M:%OS"))
main_EyeGaze$Day <- as.integer(0)
main_EyeGaze <- main_EyeGaze[0,]



for (g in dirsEyeGaze) {
  print(g)
  filesEyeGaze = list.files(path = g, recursive = TRUE, )
  
  # Use basename(g): dir(..., full.names = TRUE) returns paths like
  # "./Logfiles/P05_WebcamVersion_UnitEye", so without basename() the
  # Subject.ID kept the "./Logfiles/" prefix. That silently disabled the
  # participant-exclusion list and the C21 first-day cleanup below (leaving an
  # unbalanced design that ARTool rejects). basename() restores the bare IDs.
  Subject.ID <- sub("\\_.*", "", basename(g))
  Input.Method <- str_match(g, "_\\s*(.*?)\\s*_")[,2]
  
  # define the correct path
  filesEyeGaze <- paste0(paste0(g, "/"), filesEyeGaze)
  
  main_EyeGaze_intern = do.call(rbind, lapply(filesEyeGaze, function(x) read.csv(x, stringsAsFactors = FALSE, sep = ";")))
  
  main_EyeGaze_intern$Subject.ID <- Subject.ID
  main_EyeGaze_intern$Input.Method <- Input.Method
  main_EyeGaze_intern$Timestamp.With.Milliseconds <- strptime(main_EyeGaze_intern$Timestamp.With.Milliseconds, format = "%d.%m.%Y %H:%M:%OS")
  main_EyeGaze_intern$Time.Stamp.Only.Days <- as.Date(main_EyeGaze_intern$Timestamp.With.Milliseconds)
  
  
  # P05 has 6 entries, first was just trying -> delete
  #print(main_EyeGaze_intern$Subject.ID[1] )
  if(main_EyeGaze_intern$Subject.ID[1] == "P05"){
    print("changing the intern")
    print(nrow(main_EyeGaze_intern))
    main_EyeGaze_intern <- subset(main_EyeGaze_intern, Time.Stamp.Only.Days != "2022-12-08")
    print(nrow(main_EyeGaze_intern))
  }
  
  first_Day_Gaze <- main_EyeGaze_intern |> arrange(Time.Stamp.Only.Days) |>  filter(row_number()==1)
  
  # 1 + so that is does not start with Day 0
  main_EyeGaze_intern <- main_EyeGaze_intern |> arrange(Time.Stamp.Only.Days) |> mutate(Day=1 + floor(difftime(Time.Stamp.Only.Days, first_Day_Gaze$Time.Stamp.Only.Days, units = "days")))
  
  main_EyeGaze<- rbind(main_EyeGaze, main_EyeGaze_intern)
}


main_EyeGaze$Subject.ID <- as.factor(main_EyeGaze$Subject.ID)
main_EyeGaze$Input.Method <- as.factor(main_EyeGaze$Input.Method)
main_EyeGaze$Day <- as.factor(main_EyeGaze$Day)


main_Game$Day <- as.factor(main_Game$Day)


# Function to calculate Euclidean distance
euclidean_distance <- function(v1, v2) {
  return(sqrt(sum((v1 - v2)^2)))
}




main_Game <- main_Game |>
  rowwise() |>
  mutate(selected_x = ifelse(Input.Method == 'Mouse', Bat.Pos.X..Tobii.Mouse., Bat.Pos.Webcam.X),
         selected_y = ifelse(Input.Method == 'Mouse', Bat.Pos.Y..Tobii.Mouse., Bat.Pos.Webcam.Y),
         distance_companion_player = euclidean_distance(c(Player.Pos.X, Player.Pos.Y), c(selected_x, selected_y))) |>
  ungroup()


main_Game_reduced <- main_Game |> group_by(Subject.ID, Day, Input.Method) |> summarise(maxCoins = max(Coins), meanCompanionDistance = mean(distance_companion_player))







main_Game_reduced$Day <- as.character(main_Game_reduced$Day)

# participant V did not play in 5 consecutive days
main_Game_reduced$Day[main_Game_reduced$Day == "4" & main_Game_reduced$Subject.ID == "P24"] <- "3"
main_Game_reduced$Day[main_Game_reduced$Day == "6" & main_Game_reduced$Subject.ID == "P24"] <- "4"
main_Game_reduced$Day[main_Game_reduced$Day == "7" & main_Game_reduced$Subject.ID == "P24"] <- "5"

main_Game_reduced$Day <- as.factor(main_Game_reduced$Day)
levels(main_Game_reduced$Day)


main_Game_reduced <- subset(main_Game_reduced, Subject.ID %!in% c("P03", "P14", "P20"))
main_Game_reduced |> group_by(Subject.ID) |> count()

# all fine
# (diagnostic printout; reframe() replaces summarise() so it also runs on dplyr >= 1.1,
#  which no longer allows summarise() to return more than one row per group)
main_Game_reduced |> group_by(Subject.ID) |> reframe(Days = Day) |> print(n=80)

main_Game_reduced <- as.data.frame(main_Game_reduced)



# P08 --> has weird order
# check: P13, P19, P05, P06
# has to be reverse

# this would be to set the coin in relation to previous day
# for (rowNumber in nrow(main_Game_reduced):1) {
#   
#   day <- as.numeric(main_Game_reduced[rowNumber,"Day"])
#   id <-  as.character(main_Game_reduced[rowNumber,"Subject.ID"])
#   #print(day)
#   #print(id)
#   
#   if(day == 1){
#     next
#   }
# 
#   maxCoinPreviousDay <- main_Game_reduced |> filter(Subject.ID == id) |> filter(Day == (day - 1)) |> pull(maxCoins)
#   main_Game_reduced[rowNumber,"maxCoins"] <- main_Game_reduced[rowNumber,"maxCoins"] - maxCoinPreviousDay
# }


#### maxCoins ####
checkAssumptionsForAnova(data = main_Game_reduced, y = "maxCoins", factors = c("Input.Method", "Day"))


modelART <- art(formula = maxCoins ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Game_reduced) |> anova()
reportART(modelART, dv = "maxCoins")


main_Game_reduced |> ggplot() +
  
  aes(x = Day, y = maxCoins, colour = Input.Method, group = Input.Method) +
  scale_colour_manual(values=wes_palette("Cavalcanti1", n=11, type = "continuous")) + 
  ylab("Max Coins") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.2, 0.68)) +
  xlab("") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "line", linewidth = 1) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .1)
#ggsave("max_coins_interaction.pdf", width = 12, height = 9, device = cairo_pdf)




#### Companion Distance ####
checkAssumptionsForAnova(data = main_Game_reduced, y = "meanCompanionDistance", factors = c("Input.Method", "Day"))


modelART <- art(formula = meanCompanionDistance ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Game_reduced) |> anova()
reportART(modelART, dv = "meanCompanionDistance")

rFromNPAV(pvalue = 0.017, N = 90)
reportMeanAndSD(data =main_Game_reduced, iv = "Input.Method", dv = "meanCompanionDistance")

main_Game_reduced |> ggplot() +
  
  aes(x = Day, y = meanCompanionDistance, colour = Input.Method, group = Input.Method) +
  scale_colour_manual(values=wes_palette("Cavalcanti1", n=11, type = "continuous")) + 
  ylab("Mean Companion Distance") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.2, 0.68)) +
  xlab("") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "line", linewidth = 1) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .1)
#ggsave("meanCompanionDistance_interaction.pdf", width = 12, height = 9, device = cairo_pdf)










main_Eyegaze_reduced <- main_EyeGaze |> group_by(Subject.ID, Day, Input.Method) |> summarise(sumBlinking = sum(Blinking == "True"), meanDistanceToMonitorMM = mean(Distance.to.Camera.in.mm), playingDuration = max(Timestamp.With.Milliseconds) - min(Timestamp.With.Milliseconds))
# is in seconds, make it to as number to calculate
main_Eyegaze_reduced$playingDuration <- as.numeric(main_Eyegaze_reduced$playingDuration)
main_Eyegaze_reduced$playingDurationInMin <- main_Eyegaze_reduced$playingDuration / 60

# 
min(main_Eyegaze_reduced$playingDurationInMin)



main_Eyegaze_reduced <- subset(main_Eyegaze_reduced, Subject.ID %!in% c("P03", "P11", "P12", "P20", "P21"))
main_Eyegaze_reduced |> group_by(Subject.ID) |> count()


main_Eyegaze_reduced$Day <- as.character(main_Eyegaze_reduced$Day)

# participant V did not play in 5 consecutive days
main_Eyegaze_reduced$Day[main_Eyegaze_reduced$Day == "4" & main_Eyegaze_reduced$Subject.ID == "P24"] <- "3"
main_Eyegaze_reduced$Day[main_Eyegaze_reduced$Day == "6" & main_Eyegaze_reduced$Subject.ID == "P24"] <- "4"
main_Eyegaze_reduced$Day[main_Eyegaze_reduced$Day == "7" & main_Eyegaze_reduced$Subject.ID == "P24"] <- "5"

main_Eyegaze_reduced$Day[main_Eyegaze_reduced$Day == "4" & main_Eyegaze_reduced$Subject.ID == "P14"] <- "3"
main_Eyegaze_reduced$Day[main_Eyegaze_reduced$Day == "8" & main_Eyegaze_reduced$Subject.ID == "P14"] <- "4"
main_Eyegaze_reduced$Day[main_Eyegaze_reduced$Day == "13" & main_Eyegaze_reduced$Subject.ID == "P14"] <- "5"


main_Eyegaze_reduced$Day <- as.factor(main_Eyegaze_reduced$Day)

main_Eyegaze_reduced  <- as.data.frame(main_Eyegaze_reduced)



# all fine
#main_Eyegaze_reduced |> group_by(Subject.ID) |> print() |> summarise(Days = Day) |> print(n=80)

main_Eyegaze_reduced$blinkingFreq <- main_Eyegaze_reduced$sumBlinking / main_Eyegaze_reduced$playingDuration


#### sumBlinking #### 
checkAssumptionsForAnova(data = main_Eyegaze_reduced, y = "sumBlinking", factors = c("Input.Method", "Day"))



#model <- np.anova(formel = sumBlinking ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Eyegaze_reduced, method = 0, compact = T)
#model
#reportNPAV(model, dv ="sumBlinking")
reportMeanAndSD(data =main_Eyegaze_reduced, iv = "Input.Method", dv = "sumBlinking")

modelART <- art(formula = sumBlinking ~ Input.Method * Day + Error(Subject.ID/Day), data = main_Eyegaze_reduced) |> anova()
modelART
reportART(modelART, dv = "sumBlinking")

levels(main_Eyegaze_reduced$Input.Method)

rFromNPAV(pvalue = 0.92, N = 90)
rFromNPAV(pvalue = 0.69, N = 90)
rFromNPAV(pvalue = 0.68, N = 90)


main_Eyegaze_reduced |> ggplot() +
  
  aes(x = Day, y = sumBlinking, colour = Input.Method, group = Input.Method) +
  scale_colour_manual(values=wes_palette("Cavalcanti1", n=11, type = "continuous")) + 
  ylab("Sum Blinking") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.9, 0.68), legend.text = element_text(size = 10)) +
  xlab("") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "line", linewidth = 1) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .1)


#### Blinking Freq #### 
checkAssumptionsForAnova(data = main_Eyegaze_reduced, y = "blinkingFreq", factors = c("Input.Method", "Day"))



#model <- np.anova(formel = blinkingFreq ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Eyegaze_reduced, method = 0, compact = T)
#model
#reportNPAV(model, dv ="blinkingFreq")
reportMeanAndSD(data =main_Eyegaze_reduced, iv = "Input.Method", dv = "blinkingFreq")

modelART <- art(formula = blinkingFreq ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Eyegaze_reduced) |> anova()
reportART(modelART, dv = "blinkingFreq")




main_Eyegaze_reduced |> ggplot() +
  
  aes(x = Day, y = blinkingFreq, colour = Input.Method, group = Input.Method) +
  scale_colour_manual(values=wes_palette("Cavalcanti1", n=11, type = "continuous")) + 
  ylab("Freq. Blinking") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.9, 0.68), legend.text = element_text(size = 10)) +
  xlab("") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "line", linewidth = 1) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .1)



#### playingDuration #### 
checkAssumptionsForAnova(data = main_Eyegaze_reduced, y = "playingDuration", factors = c("Input.Method", "Day"))



#model <- np.anova(formel = playingDuration ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Eyegaze_reduced, method = 0, compact = T)
#model
#reportNPAV(model, dv ="playingDuration")
reportMeanAndSD(data =main_Eyegaze_reduced, iv = "Input.Method", dv = "playingDuration")

main_Eyegaze_reduced |> group_by(Input.Method, Day) |> summarise(duration = paste(round(mean(playingDuration), 2), round(sd(playingDuration), 2), sep = ' ± '))  |> pivot_wider(names_from = Day, values_from = c(duration)) |> xtable(caption = "Table of mean and sd values for play duration per day in s.", label = "tab:mean_sd_duration") |> print(include.rownames=FALSE)


modelART <- art(formula = playingDuration ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Eyegaze_reduced) |> anova()
modelART
reportART(modelART, dv = "playingDuration")


rFromNPAV(pvalue = 0.22, N = 90)
rFromNPAV(pvalue = 0.45, N = 90)
rFromNPAV(pvalue = 0.15, N = 90)

main_Eyegaze_reduced |> ggplot() +
  
  aes(x = Day, y = playingDuration, colour = Input.Method, group = Input.Method) +
  scale_colour_manual(values=wes_palette("Cavalcanti1", n=11, type = "continuous")) + 
  ylab("Playing Duration") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.9, 0.68), legend.text = element_text(size = 10)) +
  xlab("") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "line", linewidth = 1) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .1)




#### meanDistanceToMonitorMM #### 
checkAssumptionsForAnova(data = main_Eyegaze_reduced, y = "meanDistanceToMonitorMM", factors = c("Input.Method", "Day"))


#model <- np.anova(formel = meanDistanceToMonitorMM ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Eyegaze_reduced, method = 0, compact = T)
#model

#reportNPAV(model, dv = "meanDistanceToMonitorMM")

modelART <- art(formula = meanDistanceToMonitorMM ~ Input.Method * Day + Error(Subject.ID/(Day)), data = main_Eyegaze_reduced) |> anova()
modelART
reportART(modelART, dv = "meanDistanceToMonitorMM")

rFromNPAV(pvalue = 0.089, N = 90)
rFromNPAV(pvalue = 0.43, N = 90)
rFromNPAV(pvalue = 0.71, N = 90)

reportMeanAndSD(data =main_Eyegaze_reduced, iv = "Input.Method", dv = "meanDistanceToMonitorMM")

main_Eyegaze_reduced |> ggplot() +
  
  aes(x = Day, y = meanDistanceToMonitorMM, colour = Input.Method, group = Input.Method) +
  scale_colour_manual(values=wes_palette("Cavalcanti1", n=11, type = "continuous")) + 
  ylab("Distance to Mon. (mm)") +
  theme(legend.title = element_blank(), legend.background = element_blank(), legend.position = c(0.17, 0.14), legend.text = element_text(size = 10)) +
  xlab("") +
  stat_summary(fun = mean, geom = "point", size = 4.0) +
  stat_summary(fun = mean, geom = "line", linewidth = 1) +
  stat_summary(fun.data = "mean_cl_normal", geom = "errorbar", width = .1)




main_Eyegaze_reduced |> group_by(Input.Method, Day) |> summarise(distance = paste(round(mean(meanDistanceToMonitorMM), 2), round(sd(meanDistanceToMonitorMM), 2), sep = ' ± '))  |> pivot_wider(names_from = Day, values_from = c(distance)) |> xtable(caption = "Table of mean and sd values for distance to the monitor per day in mm.", label = "tab:distance") |> print(include.rownames=FALSE)

