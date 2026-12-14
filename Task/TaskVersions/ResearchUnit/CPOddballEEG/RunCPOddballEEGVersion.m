function allTaskData = RunCPOddballEEGVersion(config, unitTest)
%RUNCPODDBALLEEGVERSION This function runs the changepoint-vs.-oddball
% EEG version of the confetti-cannon task
%
%   Project: "Mechanisms of sub-optimal Bayesian behaviour in children"
%   (Kollakowski, Lehnen, Liu; RU 5389). The task is based on the common
%   confetti-cannon version of the research unit and adds an oddball
%   condition as in Nassar, Bruckner, & Frank (2019, eLife):
%
%       Changepoint condition: The cannon aim is stable and is
%       occasionally re-sampled (changepoints; hazard rate).
%
%       Oddball condition: The cannon aim follows a slow random walk.
%       Occasionally, the confetti lands at a random location (oddball),
%       which does not change the cannon aim.
%
%   Default design: 2 changepoint blocks and 2 oddball blocks with 60
%   trials each, grouped by condition, order counterbalanced (cBal).
%   EEG triggers for BrainVision Recorder: see TRIGGERS.md and
%   al_cpOddballEEGTriggerCodes. The hardware connection is a placeholder
%   (al_cpOddballEEGWriteTrigger) and will be implemented in the lab.
%
%   Input
%       config: Structure with local configuration parameters
%               (see al_cpOddballEEGConfigExample)
%       unitTest: Unit-test-object instance (optional)
%
%   Output
%       allTaskData: Structure with data of all experimental blocks

KbName('UnifyKeyNames')

% Default configuration
% ---------------------

defaults = struct();

% Design
defaults.trialsExp = 60; % trials per block
defaults.nBlocksPerCondition = 2; % blocks per condition
defaults.runConditions = 'both'; % 'both', 'changepoint', or 'oddball' (two-session design)
defaults.haz = 0.26; % hazard rate on eligible trials; with safe = 3: empirical changepoint rate ~0.14 (excl. first trial of block)
defaults.oddballProb = 0.26; % oddball probability on eligible trials; with safe = 3: empirical oddball rate ~0.14
defaults.concentration = 12; % concentration (precision) of confetti shots
defaults.driftConc = 30; % concentration of cannon drift in oddball condition
defaults.safe = 3; % minimum number of trials between changepoints/oddballs
defaults.useCatchTrials = true; % cannon occasionally visible
defaults.catchTrialProb = 0.1; % probability of catch trial

% Instructions and practice
% Values as in the children's lab version (Zixin-Liu-1/child_commonConfetti_Tobii,
% branch uninstructedPilot): practTrialsVis 10, practTrialsHid 20,
% cannonPractCriterion 4, cannonPractNumOutcomes 5, cannonPractFailCrit 3,
% practiceTrialCriterionNTrials 2, practiceTrialCriterionEstErr 9.
% Deviation: cannonPractCriterion = 2 (decision 14.12.2026).
% Condition practice (new in this version) uses the same numbers of trials
% as the general practice with visible and hidden cannon.
defaults.runIntro = true; % run instructions and practice
defaults.runConditionIntro = true; % condition-specific introduction and practice
defaults.practTrialsVis = 10; % general practice with visible cannon (max 20)
defaults.practTrialsHid = 20; % cannon-mean practice (multiple of cannonPractNumOutcomes)
defaults.condPractTrialsVis = 10; % condition practice with visible cannon (= practTrialsVis)
defaults.condPractTrialsHid = 20; % condition practice with hidden cannon (= practTrialsHid)
defaults.practiceTrialCriterionNTrials = 2; % visible-cannon practice: repeated if more trials than this exceed the error threshold
defaults.practiceTrialCriterionEstErr = 9; % visible-cannon practice: estimation-error threshold (degrees)
defaults.cannonPractCriterion = 2; % cannon-mean practice: correct estimates required per round (here: 2 of 4)
defaults.cannonPractNumOutcomes = 5; % cannon-mean practice: shots per estimate
defaults.cannonPractFailCrit = 3; % maximum number of repetitions of practice blocks
defaults.formalAddress = false; % false: "du" (children), true: "Sie" (adults)

% Timing (outcome phase as in Nassar et al., 2019; see timingParam below)
defaults.baselineFixLength = 0.25;

% Display and input
defaults.language = 'German';
defaults.sentenceLength = 100;
defaults.textSize = 35;
defaults.headerSize = 50;
defaults.vSpacing = 1;
defaults.ptbScreen = []; % Psychtoolbox screen number; [] = max(Screen('Screens')), usually the second monitor (see al_cpOddballEEGOpenWindow)
defaults.windowRect = []; % [] = full screen; or [left top right bottom], e.g., Linux with one X screen across two monitors: [1920 0 3840 1080]
defaults.s = []; % key codes: [] = determined with KbName on the current operating system
defaults.enter = []; % (fixed codes differ: Return is 13 on Windows, 37 on Linux, 40 on macOS)
defaults.five = [];
defaults.defaultParticles = false;
defaults.debug = false;
defaults.showConfettiThreshold = false;
defaults.printTiming = false;
defaults.hidePtbCursor = true;
defaults.dataDirectory = '~/Dropbox/AdaptiveLearning/DataDirectory';
defaults.useDegreesVisualAngle = true;
defaults.distance2screen = 700;
defaults.screenWidthInMM = 309.40;
defaults.rotationRadPixel = 140;
defaults.rotationRadDeg = 2.5;
defaults.noPtbWarnings = false;
defaults.predSpotCircleTolerance = 2;

% EEG triggers (BrainVision Recorder)
defaults.sendTrigger = false; % send triggers to EEG
defaults.printTrigger = true; % print triggers in command window (for checking)
defaults.triggerDevice = 'none'; % 'none' (placeholder), 'triggerbox', 'parallel'
defaults.triggerSerialPort = 'COM3'; % TriggerBox: virtual serial port (TODO: check in lab)
defaults.triggerPort = hex2dec('E050'); % parallel port address (TODO: check in lab)
defaults.triggerPulseDuration = 0.005; % s
defaults.sampleRate = 1000; % EEG sampling rate (Hz)

% Merge defaults and user configuration
if ~exist('config', 'var') || isempty(config)
    config = struct();
end
fn = fieldnames(defaults);
for f = 1:numel(fn)
    if ~isfield(config, fn{f})
        config.(fn{f}) = defaults.(fn{f});
    end
end

% Check if unit test is requested
if ~exist('unitTest', 'var') || isempty(unitTest)
    unitTest = al_unitTest();
end

% Different outcome sequences for every participant
if ~unitTest.run
    rng('shuffle')
else
    rng(1)
end

% Check input
if config.practTrialsVis > 20
    error('practTrialsVis max 20 (because pre-defined)')
end
if mod(config.practTrialsHid, config.cannonPractNumOutcomes) ~= 0
    error('practTrialsHid must be a multiple of cannonPractNumOutcomes')
end
nCannonEstimates = config.practTrialsHid / config.cannonPractNumOutcomes;
if config.cannonPractCriterion > nCannonEstimates
    error(['cannonPractCriterion (%d) is larger than the number of cannon estimates per practice round ' ...
        '(practTrialsHid / cannonPractNumOutcomes = %d / %d = %d). The practice could never be passed. ' ...
        'Increase practTrialsHid or reduce cannonPractCriterion in your config.'], ...
        config.cannonPractCriterion, config.practTrialsHid, config.cannonPractNumOutcomes, nCannonEstimates)
end
if ~isequal(config.language, 'German')
    error('Currently, only German instructions are implemented')
end

% Psychtoolbox screen and window
if isempty(config.ptbScreen)
    ptbScreen = max(Screen('Screens'));
else
    ptbScreen = config.ptbScreen;
end
if config.debug && isempty(config.windowRect)
    config.windowRect = [50 50 1330 770]; % small window for debugging
end

% Design structure (passed to conditions function)
design = struct();
design.nBlocksPerCondition = config.nBlocksPerCondition;
design.runConditions = config.runConditions;
design.haz = config.haz;
design.oddballProb = config.oddballProb;
design.concentration = config.concentration;
design.safe = config.safe;
design.useCatchTrials = config.useCatchTrials;
design.condPractTrialsVis = config.condPractTrialsVis;
design.condPractTrialsHid = config.condPractTrialsHid;
design.runConditionIntro = config.runConditionIntro;

if isequal(config.runConditions, 'both')
    nBlocks = 2 * config.nBlocksPerCondition;
else
    nBlocks = config.nBlocksPerCondition;
end

% Other parameters
nParticles = 40;
confettiStd = 4;
confettiAnimationStd = 2;
confettiEndMean = 100;
confettiEndStd = 4;
imageRectPixel = [0 0 60 200];
predSpotDiamDeg = 0.45;
fixSpotDiamDeg = 0.45;
circleWidthDeg = 0.2;
tickLengthPredDeg = 0.9;
tickLengthOutcDeg = 0.7;
tickLengthShieldDeg = 1.1;
particleSizeDeg = 0.1;
confettiStdDeg = 0.08;
imageRectDeg = [0 0 1.1 3.7];

% ---------------------------------------------------
% Create object instance with general task parameters
% ---------------------------------------------------

gParam = al_gparam();
gParam.taskType = 'HamburgCPOddballEEG';
if unitTest.run
    gParam.trials = 20;
else
    gParam.trials = config.trialsExp;
end
gParam.nBlocks = nBlocks;
gParam.blockIndices = 1; % each block is generated separately
gParam.practTrialsVis = config.practTrialsVis;
gParam.practTrialsHid = config.practTrialsHid;
gParam.passiveViewing = false;
gParam.runIntro = config.runIntro;
gParam.baselineArousal = false;
gParam.askSubjInfo = true;
gParam.useCatchTrials = config.useCatchTrials;
gParam.catchTrialProb = config.catchTrialProb;
gParam.practiceTrialCriterionNTrials = config.practiceTrialCriterionNTrials;
gParam.practiceTrialCriterionEstErr = config.practiceTrialCriterionEstErr;
gParam.cannonPractCriterion = config.cannonPractCriterion;
gParam.cannonPractNumOutcomes = config.cannonPractNumOutcomes;
gParam.cannonPractFailCrit = config.cannonPractFailCrit;
gParam.debug = config.debug;
gParam.showConfettiThreshold = config.showConfettiThreshold;
gParam.printTiming = config.printTiming;
gParam.printTrigger = config.printTrigger;
gParam.concentration = config.concentration;
gParam.haz = config.haz;
gParam.oddballProb = config.oddballProb;
gParam.driftConc = config.driftConc;
gParam.safe = config.safe;
gParam.rewMag = 0.1;
gParam.dataDirectory = config.dataDirectory;
gParam.meg = false;
gParam.eyeTracker = false; % no eye tracking in this study (flag is checked by shared functions)
gParam.sendTrigger = config.sendTrigger;
gParam.scanner = false;
gParam.uke = false;
gParam.joy = nan;
gParam.screenNumber = ptbScreen + 1; % shared code convention: screenNumber - 1 = Psychtoolbox screen
gParam.customInstructions = true; % texts from al_cpOddballEEGInstructionText
gParam.language = config.language;
gParam.commitHash = al_getGitCommitHash();

% Save directory
cd(gParam.dataDirectory);

% -------------------------------------
% Create object instance for trial flow
% -------------------------------------

trialflow = al_trialflow();
trialflow.confetti = 'show confetti cloud';
trialflow.cannonball_start = 'center';
trialflow.cannon = 'hide cannon';
trialflow.background = 'noPicture';
trialflow.currentTickmarks = 'show';
trialflow.cannonType = 'confetti';
trialflow.reward = 'standard';
trialflow.shield = 'variableWithSD';
trialflow.shieldType = 'constant';
trialflow.input = 'mouse';
trialflow.colors = 'colorful';
trialflow.distMean = 'fixed'; % changepoint condition (drift of oddball condition is handled in al_oddballData)
trialflow.variability = 'stable';

% ---------------------------------------------
% Create object instance with cannon parameters
% ---------------------------------------------

cannon = al_cannon(config.defaultParticles);
cannon.nParticles = nParticles;
cannon.confettiStd = confettiStd;
cannon.confettiAnimationStd = confettiAnimationStd;
cannon.nFrames = 50;
cannon.confettiEndMean = confettiEndMean;
cannon.confettiEndStd = confettiEndStd;

% Colors
colors = al_colors(nParticles);

% Keys
keys = al_keys();
keys = al_kbdev(keys);
% Key codes via KbName, so that keys work on Windows, Linux, and macOS
% (a fixed code such as 37 is Return on Linux but LeftArrow on Windows)
if isempty(config.s)
    keys.s = KbName('s');
else
    keys.s = config.s;
end
if isempty(config.enter)
    keys.enter = KbName('Return');
else
    keys.enter = config.enter;
end
if isempty(config.five)
    keys.five = KbName('5%');
else
    keys.five = config.five;
end

% ---------------------------------------------
% Create object instance with timing parameters
% Outcome phase adapted to Nassar et al. (2019): short fixation before
% the outcome (Nassar: 500 ms; here 500 ms + 0-500 ms jitter so that the
% outcome onset is not predictable) and outcome shown for 500 ms without
% jitter. The common version used longer durations for pupillometry.
% Fixation before shield (0.7 s + 0-0.6 s jitter, mean 1 s) matches the
% 1000 ms of Nassar et al. (2019) on average.
% ---------------------------------------------

timingParam = al_timing();
timingParam.baselineFixLength = config.baselineFixLength;
timingParam.cannonBallAnimation = 0.9;
timingParam.fixCrossOutcome = 0.5;
timingParam.fixCrossShield = 0.7;
timingParam.fixedITI = 1.0;
timingParam.jitterFixCrossOutcome = 0.5;
timingParam.jitterFixCrossShield = 0.6;
timingParam.outcomeLength = 0.5;
timingParam.jitterOutcome = 0;
timingParam.shieldLength = 0.65;
timingParam.jitterShield = 0.15;
timingParam.jitterITI = 0.5;
timingParam.ref = GetSecs();

% Strings
strings = al_strings();
strings.txtPressEnter = 'Weiter mit Enter';
strings.sentenceLength = config.sentenceLength;
strings.textSize = config.textSize;
strings.headerSize = config.headerSize;
strings.vSpacing = config.vSpacing;

% ----------
% User input
% ----------

subject = al_subject();

ID = '99999'; % 5 digits
age = '9';
gender = 'f'; % m/f/d
group = '1'; % 1 = children, 2 = adults
cBal = '1'; % 1 = changepoint first, 2 = oddball first
startsWithBlock = '1';

if unitTest.run
    subject.ID = ID;
    subject.age = str2double(age);
    subject.gender = gender;
    subject.group = str2double(group);
    subject.cBal = str2double(cBal);
    subject.startsWithBlock = str2double(startsWithBlock);
    subject.date = date;
else
    prompt = {'ID:', 'Age:', 'Gender (m/f/d):', 'Group (1 = Kind, 2 = Erwachsen):', 'cBal (1 = CP zuerst, 2 = Oddball zuerst):', 'startsWithBlock:'};
    defaultanswer = {ID, age, gender, group, cBal, startsWithBlock};
    subjInfo = inputdlg(prompt, 'SubjInfo', 1, defaultanswer);
    if isempty(subjInfo)
        error('Input dialog cancelled')
    end

    subject.ID = subjInfo{1};
    subject.age = str2double(subjInfo{2});
    subject.gender = subjInfo{3};
    subject.group = str2double(subjInfo{4});
    subject.cBal = str2double(subjInfo{5});
    subject.startsWithBlock = str2double(subjInfo{6});
    subject.date = date;

    % Check input (also: no existing files for this ID and remaining blocks)
    for b = subject.startsWithBlock:nBlocks
        checkString = dir(sprintf('cpOddballEEG_exp_*_%s_b%i*', subject.ID, b));
        subject.checkID(checkString, 5);
    end
    subject.checkGender();
    subject.checkGroup();
    subject.checkCBal(2);
    subject.checkStartsWithBlock(nBlocks);
end

% Instruction texts: "du" for children unless specified otherwise
instructionText = al_cpOddballEEGInstructionText(config.formalAddress);

% ------------------
% Display properties
% ------------------

display = al_display();
if config.noPtbWarnings
    display.screen_warnings();
end
% Screen size from Psychtoolbox (works on Windows, Linux, macOS and with
% several monitors); needed before opening for degrees visual angle
if isempty(config.windowRect)
    display.screensize = Screen('Rect', ptbScreen);
else
    display.screensize = [0, 0, RectWidth(config.windowRect), RectHeight(config.windowRect)];
end
display.distance2screen = config.distance2screen;
display.screenWidthInMM = config.screenWidthInMM;
display.useDegreesVisualAngle = config.useDegreesVisualAngle;

if display.useDegreesVisualAngle
    display.imageRect(3) = display.deg2pix(imageRectDeg(3));
    display.imageRect(4) = display.deg2pix(imageRectDeg(4));
else
    display.imageRect = imageRectPixel;
end

display = al_cpOddballEEGOpenWindow(display, ptbScreen, config.windowRect, display.backgroundCol);
display = display.createRects();
display = display.createTextures(trialflow.cannonType);

if config.hidePtbCursor
    HideCursor(ptbScreen);
end
ListenChar(2);

% ---------------------------------------------
% Create object instance with circle parameters
% ---------------------------------------------

circle = al_circle(display.windowRect);
circle.predSpotCircleTolerance = config.predSpotCircleTolerance;

if display.useDegreesVisualAngle
    circle.rotationRad = display.deg2pix(config.rotationRadDeg);
    circle.predSpotDiam = display.deg2pix(predSpotDiamDeg);
    circle.fixSpotDiam = display.deg2pix(fixSpotDiamDeg);
    circle.circleWidth = display.deg2pix(circleWidthDeg);
    circle.tickLengthPred = display.deg2pix(tickLengthPredDeg);
    circle.tickLengthOutc = display.deg2pix(tickLengthOutcDeg);
    circle.tickLengthShield = display.deg2pix(tickLengthShieldDeg);
    circle = circle.getShieldOffset();
else
    circle.rotationRad = config.rotationRadPixel;
end
circle = circle.computeCircleProps();

if display.useDegreesVisualAngle
    cannon.particleSize = display.deg2pix(particleSizeDeg);
    cannon.confettiStd = display.deg2pix(confettiStdDeg);
    cannon = cannon.al_staticConfettiCloud(trialflow.colors, display);
else
    cannon = cannon.al_staticConfettiCloud(trialflow.colors);
end

% ----------------------------------------------
% Create object instance with trigger parameters
% ----------------------------------------------

triggers = al_triggers();
triggers.sampleRate = config.sampleRate;
triggers.port = config.triggerPort;
triggers.pulseDuration = config.triggerPulseDuration;
triggers.device = config.triggerDevice;

if config.sendTrigger && isequal(config.triggerDevice, 'triggerbox')

    % Brain Products TriggerBox: open virtual serial port and reset to 0
    % TODO: verify port settings in the lab
    [triggers.session, errmsg] = IOPort('OpenSerialPort', config.triggerSerialPort);
    if triggers.session < 0
        error('Could not open trigger port %s: %s', config.triggerSerialPort, errmsg)
    end
    IOPort('Write', triggers.session, uint8(0), 0);

elseif config.sendTrigger && isequal(config.triggerDevice, 'parallel')

    % TODO: initialize parallel port (e.g., triggers.session = io64;)
    error('Parallel-port triggers are not implemented yet (placeholder)')
end

% ---------------------------------------
% Put all object instances in task object
% ---------------------------------------

taskParam = al_objectClass();
taskParam.gParam = gParam;
taskParam.strings = strings;
taskParam.trialflow = trialflow;
taskParam.cannon = cannon;
taskParam.circle = circle;
taskParam.colors = colors;
taskParam.keys = keys;
taskParam.timingParam = timingParam;
taskParam.display = display;
taskParam.subject = subject;
taskParam.unitTest = unitTest;
taskParam.triggers = triggers;
taskParam.instructionText = instructionText;

% Background color: fixed value of research unit (see common version)
colors = colors.computeBackgroundColor(taskParam);
fprintf('\n\nComputed background RGB: %i %i %i', colors.background(1), colors.background(2), colors.background(3));
taskParam.colors.background = [137 137 137];
fprintf('\nUsed background RGB: %i %i %i\n', taskParam.colors.background(1), taskParam.colors.background(2), taskParam.colors.background(3));
Screen('FillRect', display.window.onScreen, taskParam.colors.background);
Screen('Flip', taskParam.display.window.onScreen);

% --------
% Run task
% --------

[allTaskData, totWin] = al_cpOddballEEGConditions(taskParam, design);

% -----------
% End of task
% -----------

al_bigScreen(taskParam, instructionText.endHeader, sprintf(instructionText.endTxt, totWin), true, true);

% Close trigger port
if config.sendTrigger && isequal(config.triggerDevice, 'triggerbox')
    IOPort('Close', triggers.session);
end

ListenChar();
ShowCursor;
Screen('CloseAll');

experimentLength = GetSecs() - timingParam.ref;
t = seconds(experimentLength);
t.Format = 'hh:mm:ss.SSS';
fprintf('Total time: %s', evalc('disp(t)'))

end
