# Codebook / Data Dictionary

Variables in the data files for *"Effects of a Gaze-Based 2D Platform Game on
User Enjoyment, Perceived Competence, and Digital Eye Strain"* (CHI '24).

All questionnaire items were collected with **LimeSurvey**. Likert items use
**7-point** scales unless noted. `results-survey845478 (1).xlsx` is the raw
export; the `game-*.xlsx` files are cleaned per-questionnaire extracts used by
the scripts.

---

## `game-data.xlsx` — sheet `Results` (per play session)

One row per participant × day (before/after questionnaire around one session).

| Column | Meaning |
|---|---|
| `id`, `submitdate`, `lastpage`, `startlanguage`, `seed`, `startdate`, `datestamp` | LimeSurvey administrative fields (not used in analysis) |
| `ID` | Participant code (self-generated; **see the anonymisation note in the README**) |
| `GazeMouse` | Interaction condition: eye gaze vs. mouse (between-subjects) |
| `Days` | Study day (1–5) |
| `DESBefore_*` / `DESAfter_*` | Digital-eye-strain symptom rating **before** / **after** the session (1 = "Nothing at all" … 7 = "Very severe"). 21 symptoms per timepoint — see mapping below. |
| `PlayGame` | Marker item between the before/after blocks |
| `Enjoyment_enjoyed`, `Enjoyment_liked`, `Enjoyment_fun`, `Enjoyment_entertaining`, `Enjoyment_6goodTime` | Enjoyment scale (PXI, Vanden Abeele et al. 2016) |
| `Enjoyment_boring` | Reverse-worded item, **not used** (dropped during cleaning) |
| `Visuals_styl`, `Visuals_2lookFeel`, `Visuals_aesthetics` | Audiovisual appeal (Abeele et al. 2020) |
| `Competence_veryGood`, `Competence_good`, `Competence_goodAfterTime`, `Competence_satisfied`, `Competence_skilled`, `Competence_notGood` | Perceived competence (IMI subscale). `Competence_notGood` is **reverse-scored** (`8 - x`) in `game.R`. |

### DES symptom → subscale mapping (used in `game.R`)

* **Internal** ocular symptoms = mean of `strain`, `ache`, `blurred`, `double`, `soreness`
* **External** ocular symptoms = mean of `burn`, `irritated`, `tearing`, `watering`, `hot`
* **Dry eye** = single item `dry`
* Analysed as **difference** scores: `after − before`.
* Remaining logged items (`foreignBody`, `blinking`, `redness`, `heavy`, `light`, `neck`, `worsenSight`, `coloredHalos`, `shoulder`, `concedntrating`) were collected but not aggregated.

> Note: the raw column name `concedntrating` is a typo of "concentrating"; kept as-is so the scripts match the data.

---

## `game-demographic.xlsx` — sheet `demo` (once per participant)

| Column | Meaning |
|---|---|
| `ParticipantID` | Participant code (joins to `ID` in `game-data.xlsx`) |
| `age` | Age in years |
| `gender` | A1 = woman, A2 = man |
| `education` | A2 = middle school, A3 = high school, A4 = college |
| `job` | A2 = student, A3 = employee, A4 = self-employed |
| `screentime` | Self-reported daily screen time (hours) |
| `games` | Video-game play frequency (daily / working days / weekends / weekly / monthly / rarely) |
| `jumpnrun` | Jump-'n'-Run play frequency (same scale) |
| `funGames` | Overall video-game enjoyment (1 = not at all … 5 = love them) |
| administrative fields | `id`, `submitdate`, `lastpage`, `startlanguage`, `seed`, `startdate`, `datestamp` |

---

## `game-final.xlsx` — sheet `final` (once, end of study)

| Column | Meaning |
|---|---|
| `ID`, `GazeMouse` | Participant code and condition |
| `eyeQuality` | Self-rated quality of the eye-tracking experience |
| `Like`, `Dislike`, `Advice`, `Help` | Open-text feedback (qualitative) |

---

## `Logfiles/` — in-game telemetry (CSV, `;`-separated)

Each participant folder contains two logger outputs. Folder naming:
`<ID>_<MouseVersion|WebcamVersion>_<MouseLogger|UnitEye>`.

### `*_MouseLogger/…/*.csv` — game state, logged at 50 Hz
Columns: `Subject ID`, `Input Method`, `Time Stamp`, `Level`, `Time Since Start`,
`Gaze Point X/Y (Tobii/Mouse)`, `Head Pos X/Y/Z`, `Head Rotation X/Y/Z`,
`Player Pos X/Y`, `Bat Pos Webcam X/Y`, `Bat Pos X/Y (Tobii/Mouse)`, `Coins`,
`Player Health`.

Used in `game-logs.R` to derive **max coins** and **companion distance**
(Euclidean distance between the player and the gaze-controlled bat; the bat
position column used depends on the input method).

### `*_UnitEye/…/*.csv` — webcam eye-tracker stream
Columns: `X/Y Filtered Pixel`, `X/Y Filtered Normalized`, `X/Y Raw Normalized`,
`Distance to Camera in mm`, `Eye Aspect Ratio`, `Blinking`,
`Timestamp With Milliseconds`, `Unix Timestamp In Milliseconds`, `AOI List`,
`Additional Notes`.

Used to derive **blink count / frequency**, **playing duration**, and
**mean distance to monitor**.

---

## Derived variables (computed in `game.R`)

| Variable | Definition |
|---|---|
| `competence` | mean of the 6 competence items (with `notGood` reversed) |
| `visual_appeal` | mean of the 3 visuals items |
| `enjoyment` | mean of the 5 enjoyment items |
| `internal_before` / `internal_after` / `internal_diff` | internal DES subscale before / after / (after − before) |
| `external_before` / `external_after` / `external_diff` | external DES subscale before / after / difference |
| `dryEye_before` / `dryEye_after` / `dryEye_diff` | dry-eye item before / after / difference |

## Derived variables (computed in `game-logs.R`)

| Variable | Definition |
|---|---|
| `maxCoins` | maximum coins reached per participant × day |
| `meanCompanionDistance` | mean player↔bat Euclidean distance per participant × day |
| `sumBlinking`, `blinkingFreq` | blink count and blinks per second |
| `playingDuration`, `playingDurationInMin` | session duration (s and min) |
| `meanDistanceToMonitorMM` | mean webcam-measured distance to the screen (mm) |
