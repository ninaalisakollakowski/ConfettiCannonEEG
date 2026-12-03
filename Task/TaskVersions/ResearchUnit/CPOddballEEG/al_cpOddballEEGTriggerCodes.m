function codes = al_cpOddballEEGTriggerCodes()
%AL_CPODDBALLEEGTRIGGERCODES This function defines all EEG trigger codes
% of the changepoint-vs.-oddball EEG version of the confetti-cannon task
%
%   All codes are defined here and nowhere else, so that the trigger
%   scheme can be changed in one place. Codes are in the range 1-255
%   (8 bit). In BrainVision Recorder, they appear as stimulus markers
%   (e.g., code 51 -> "S 51").
%
%   Overview (see also TRIGGERS.md in this folder)
%
%     Trial events (both conditions)
%        1  trial onset (prediction phase starts)
%        2  response onset (first mouse movement)
%        3  response logged (prediction confirmed with mouse click)
%        4  fixation 1 (after prediction, before outcome)
%        5  fixation 2 (after outcome, before shield)
%        6  fixation 3 (after shield; white fixation dot = blink period)
%
%     Outcome onset (central event for P3 analyses)
%       50  changepoint condition: regular outcome
%       51  changepoint condition: changepoint
%       52  changepoint condition: regular outcome, catch trial
%       53  changepoint condition: changepoint, catch trial (should not occur)
%       60  oddball condition: regular outcome
%       61  oddball condition: oddball
%       62  oddball condition: regular outcome, catch trial
%       63  oddball condition: oddball, catch trial (should not occur)
%
%     Shield (feedback) onset
%       70  changepoint condition: miss
%       71  changepoint condition: hit
%       80  oddball condition: miss
%       81  oddball condition: hit
%
%     Block and session markers
%      111-119  start of changepoint block (110 + block number)
%      121-129  start of oddball block (120 + block number)
%      131-139  end of block (130 + block number)
%      200  start of experimental part
%      201  end of experimental part
%      255  undefined event
%
%   Output
%       codes: Structure with trigger codes

% Trial events
codes.trialOnset = 1;
codes.responseOnset = 2;
codes.responseLogged = 3;
codes.fix1 = 4;
codes.fix2 = 5;
codes.fix3 = 6;

% Outcome: base code + event (changepoint/oddball) + 2 * catch trial
codes.outcomeChangepointBase = 50;
codes.outcomeOddballBase = 60;

% Shield: base code + hit
codes.shieldChangepointBase = 70;
codes.shieldOddballBase = 80;

% Blocks: base code + block number
codes.blockStartChangepointBase = 110;
codes.blockStartOddballBase = 120;
codes.blockEndBase = 130;

% Session
codes.experimentStart = 200;
codes.experimentEnd = 201;

% Undefined
codes.undefined = 255;

end
