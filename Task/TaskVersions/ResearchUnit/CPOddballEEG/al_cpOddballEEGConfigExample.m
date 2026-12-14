% Changepoint-vs.-Oddball EEG Version: Configuration Example
%
% Copy this script OUTSIDE of the git repository, adjust the local
% settings, and run it. All parameters that are not specified here are
% set to the defaults in RunCPOddballEEGVersion.

config = struct();

% Design (project proposal: 2 x changepoint, 2 x oddball, 60 trials each)
config.trialsExp = 60;
config.nBlocksPerCondition = 2;
config.runConditions = 'both'; % 'changepoint' or 'oddball' for two-session design
config.haz = 0.26; % with safe = 3: empirical changepoint rate ~0.14 (excl. first trial of block)
config.oddballProb = 0.26; % with safe = 3: empirical oddball rate ~0.14
config.concentration = 12;
config.driftConc = 30;
config.useCatchTrials = true;

% Instructions and practice
config.runIntro = true;
config.runConditionIntro = true;
config.practTrialsVis = 10;
config.practTrialsHid = 20;
config.condPractTrialsVis = 10;
config.condPractTrialsHid = 20;
config.practiceTrialCriterionNTrials = 2; % practice repeated if more trials than this ...
config.practiceTrialCriterionEstErr = 9; % ... have an estimation error >= this value (degrees)
config.cannonPractCriterion = 2; % cannon-mean practice: correct estimates required per round (max. practTrialsHid / cannonPractNumOutcomes)
config.cannonPractNumOutcomes = 5; % cannon-mean practice: shots per estimate
config.cannonPractFailCrit = 3; % maximum repetitions of practice blocks
config.formalAddress = false; % false: "du" (children); true: "Sie" (adult sample)

% Display (adjust to lab set-up)
config.ptbScreen = []; % [] = last Psychtoolbox screen (Windows: 2 = DISPLAY2; Linux/macOS: 1 = second monitor)
config.windowRect = []; % [] = full screen; Linux with one X screen across two monitors: e.g., [1920 0 3840 1080]
config.distance2screen = 700; % mm
config.screenWidthInMM = 309.40;
config.dataDirectory = '~/Dropbox/AdaptiveLearning/DataDirectory';
config.printTiming = false;

% EEG triggers (BrainVision Recorder) -- currently placeholders
config.sendTrigger = false;
config.printTrigger = true; % print trigger codes in command window
config.triggerDevice = 'none'; % later: 'triggerbox' or 'parallel'
config.triggerSerialPort = 'COM3'; % TODO: check in lab (TriggerBox)
config.triggerPulseDuration = 0.005;
config.sampleRate = 1000;

% Run task
RunCPOddballEEGVersion(config);
