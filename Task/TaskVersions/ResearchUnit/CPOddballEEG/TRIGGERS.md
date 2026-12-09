# Changepoint-vs.-Oddball EEG Version (children) – Overview and EEG Triggers

Project: *Mechanisms of sub-optimal Bayesian behaviour in children* (Kollakowski, Lehnen, Liu; RU 5389).
Based on the common confetti-cannon version and on Nassar, Bruckner & Frank (2019, eLife).

## Running the task

1. Add the repository (with subfolders) to the MATLAB path; Psychtoolbox-3 is required.
2. Copy `al_cpOddballEEGConfigExample.m` outside the repository, adjust local settings, run it.
3. Dialog: ID (5 digits), age, gender, group (1 = child, 2 = adult), cBal (1 = changepoint first, 2 = oddball first), startsWithBlock.

## Design

| | Changepoint condition | Oddball condition |
|---|---|---|
| Cannon aim | stable, occasionally re-sampled uniformly (changepoint) | slow von-Mises random walk (`driftConc` = 30) |
| Surprising event | changepoint, `haz` = 0.26 on eligible trials (≈ 0.14 of all trials, excl. first trial of block) | oddball: outcome uniform on the circle, `oddballProb` = 0.26 on eligible trials (≈ 0.14 of all trials); aim unchanged |
| Outcomes | von Mises around aim (`concentration`) | von Mises around aim (`concentration`) |

* Default: 2 blocks per condition × 60 trials, grouped by condition (cBal).
* Before each condition: explanation of the generative process ("cannon turns" vs. "gust of wind"), practice with visible cannon, practice with hidden cannon.
* `runConditions = 'changepoint'` / `'oddball'` runs only one condition (two-session option from the proposal).
* After each changepoint/oddball, 3 trials without a new event (`safe` = 3). Therefore the per-trial probabilities (0.26) are higher than the resulting rates (≈ 0.14, about 8 events per 60-trial block).
* Outcome phase as in Nassar et al. (2019): fixation 500 ms + 0–500 ms jitter, outcome 500 ms, then fixation 0.7 s + 0–0.6 s jitter (mean 1 s) until the shield. Trial structure otherwise as in the common version.
* Catch trials (cannon visible during prediction, p = 0.1) are on by default; never on changepoint/oddball trials.

## Trigger codes

Defined in one place: `al_cpOddballEEGTriggerCodes.m`. Codes are logged per trial in `taskData.triggers` (columns: 1 onset, 2 response onset, 3 response logged, 4 fix 1, 5 outcome, 6 fix 2, 7 shield, 8 fix 3).

| Code | Event |
|---|---|
| 1 | trial onset (prediction phase) |
| 2 | response onset (first mouse movement) |
| 3 | response logged (click) |
| 4 | fixation 1 (after prediction) |
| 5 | fixation 2 (after outcome) |
| 6 | fixation 3 (white dot, blink period) |
| **50** | **CP condition: outcome, regular** |
| **51** | **CP condition: outcome, changepoint** |
| 52 | CP condition: outcome, regular, catch trial |
| 53 | CP condition: outcome, changepoint, catch trial (should not occur) |
| **60** | **Oddball condition: outcome, regular** |
| **61** | **Oddball condition: outcome, oddball** |
| 62 | Oddball condition: outcome, regular, catch trial |
| 63 | Oddball condition: outcome, oddball, catch trial (should not occur) |
| 70 / 71 | CP condition: shield, miss / hit |
| 80 / 81 | Oddball condition: shield, miss / hit |
| 111–119 | start of changepoint block (110 + block number) |
| 121–129 | start of oddball block (120 + block number) |
| 131–139 | end of block (130 + block number) |
| 200 / 201 | start / end of experimental part |
| 255 | undefined |

Outcome code = base (50 CP / 60 oddball) + 1 × event + 2 × catch trial.
EEG triggers are only sent during experimental blocks (`trialflow.exp = 'exp'`), not during instructions and practice.

## Hardware (placeholder)

`al_cpOddballEEGWriteTrigger.m` writes to the EEG. Set `config.triggerDevice`:

* `'none'` – nothing is sent (default; use `printTrigger = true` to check codes in the command window)
* `'triggerbox'` – Brain Products TriggerBox via virtual serial port (`config.triggerSerialPort`), code → wait `triggerPulseDuration` → 0
* `'parallel'` – TODO

**To do in the lab:** choose device, check port, verify trigger timing (photodiode), check markers in BrainVision Recorder.
