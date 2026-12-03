function al_cpOddballEEGInstructions(taskParam, part, design)
%AL_CPODDBALLEEGINSTRUCTIONS This function runs the instructions and
% practice blocks of the changepoint-vs.-oddball EEG version
%
%   part = 'general': General introduction (cannon, confetti, bucket,
%       visible-cannon practice, reduced bucket, cannon-mean practice).
%       Based on the common confetti-cannon instructions.
%
%   part = 'changepoint' or 'oddball': Condition-specific introduction
%       (as in Nassar et al., 2019, each condition is preceded by an
%       explicit description of the generative process and practice with
%       a visible cannon), followed by practice with a hidden cannon.
%
%   Input
%       taskParam: Task-parameter-object instance
%       part: 'general', 'changepoint', or 'oddball'
%       design: Structure with design parameters
%
%   Output
%       None

% Shortcut for instruction text
txt = taskParam.instructionText;

% Practice: no EEG triggers are sent (only during trialflow.exp = 'exp')
taskParam.trialflow.saveEtData = 'false';

% Set text size and font
Screen('TextSize', taskParam.display.window.onScreen, taskParam.strings.textSize);
Screen('TextFont', taskParam.display.window.onScreen, 'Arial');

switch part
    case 'general'
        generalIntroduction(taskParam, txt);
    case {'changepoint', 'oddball'}
        conditionIntroduction(taskParam, txt, part, design);
    otherwise
        error('Instruction part "%s" unknown', part)
end

end


function generalIntroduction(taskParam, txt)
%GENERALINTRODUCTION General introduction of the cannon task

% Adjust trialflow
taskParam.trialflow.cannon = 'show cannon';
taskParam.trialflow.currentTickmarks = 'hide';
taskParam.trialflow.push = 'practiceNoPush';
taskParam.trialflow.shot = 'animate cannonball';
taskParam.trialflow.colors = 'colorful';
taskParam.trialflow.exp = 'pract';
taskParam.trialflow.saveData = 'false';
taskParam.trialflow.condition = 'practice';

% 1. Welcome
% ----------

al_indicateCondition(taskParam, txt.welcome);
Screen('FillRect', taskParam.display.window.onScreen, taskParam.colors.background);

% 2. Introduce the cannon
% -----------------------

nTrials = 4;
taskData = al_taskDataMain(nTrials, taskParam.gParam.taskType);
taskData.catchTrial(1:nTrials) = 0;
taskData.initiationRTs(1:nTrials) = nan;
taskData.initialTendency(1:nTrials) = nan;
taskData.block(1:nTrials) = 1;
taskData.allShieldSize(1:nTrials) = rad2deg(2*sqrt(1/12));
taskData.shieldType(1:nTrials) = 1;
taskData.distMean = [300, 240, 300, 65];
taskData.outcome = taskData.distMean;
taskData.pred(1:nTrials) = nan;
taskData.nParticles(1:nTrials) = taskParam.cannon.nParticles;
taskData.greenCaught(1:nTrials) = nan;
taskData.redCaught(1:nTrials) = nan;
for t = 1:nTrials
    taskData.dotCol(t).rgb = uint8(round(rand(3, taskParam.cannon.nParticles)*255));
end
taskParam.unitTest.pred = [300, 0, 300, 0];

currTrial = 1;
taskParam = al_introduceCannon(taskParam, taskData, currTrial, txt.introduceCannon);

% 3. Introduce confetti
% ---------------------

currTrial = 2;
[taskData, taskParam] = al_introduceConfetti(taskParam, taskData, currTrial, txt.introduceConfetti);

% 4. Introduce prediction spot and catch confetti
% -----------------------------------------------

taskParam.trialflow.currentTickmarks = 'show';
currTrial = 3;

while 1
    [taskData, taskParam, xyExp, dotSize] = al_introduceSpot(taskParam, taskData, currTrial, txt.introduceSpot);

    % Repeat if confetti was missed
    if abs(taskData.predErr(currTrial)) >= taskParam.gParam.practiceTrialCriterionEstErr
        al_bigScreen(taskParam, txt.noCatchHeader, txt.noCatch, false);
    else
        break
    end
end

% 5. Introduce shield
% -------------------

win = true;
al_introduceShield(taskParam, taskData, win, currTrial, txt.introduceShield, xyExp, taskData.dotCol(currTrial).rgb, dotSize);

% 6. Introduce practice
% ---------------------

al_bigScreen(taskParam, '', txt.introducePracticeSession, true);

% 7. Practice with visible cannon
% -------------------------------

al_bigScreen(taskParam, txt.firstPracticeHeader, txt.firstPractice, false);

condition = 'practice';
taskData = load('visCannonPracticeHamburg.mat');
taskData = taskData.taskData;
taskData.saveAsStruct = true;
taskParam.trialflow.exp = 'practVis';
taskParam.trialflow.saveData = 'true';
taskParam.trialflow.shieldAppearance = 'full';
taskParam.circle.rotAngle = 0;
taskParam.unitTest.pred = zeros(20,1);

b = 1;
totalFail = 0;
while 1

    file_name_suffix = sprintf('_b%i', b);
    taskData = al_cpOddballEEGLoop(taskParam, condition, taskData, taskParam.gParam.practTrialsVis, file_name_suffix);

    % Repeat if bucket was too often placed far away from cannon aim
    repeatBlock = sum(abs(taskData.estErr) >= taskParam.gParam.practiceTrialCriterionEstErr);
    if (repeatBlock > taskParam.gParam.practiceTrialCriterionNTrials) && taskParam.unitTest.run == false
        WaitSecs(0.5)
        totalFail = totalFail + 1;
        if totalFail == taskParam.gParam.cannonPractFailCrit
            break
        end
        al_bigScreen(taskParam, txt.practiceBlockFailHeader, txt.practiceBlockFail, true);
    else
        break
    end
    b = b + 1;
end

% 8. Reduce shield
% ----------------

al_bigScreen(taskParam, txt.reduceShieldHeader, txt.reduceShield, false);

demoData = struct();
demoData.allShieldSize = [20, 30, 15, 50, 10];
demoData.pred = [40, 190, 80, 1, 340];
taskParam.trialflow.colors = 'dark';
taskParam.cannon = taskParam.cannon.al_staticConfettiCloud(taskParam.trialflow.colors, taskParam.display);
al_introduceReducedShield(taskParam, demoData, 5)

% 9. Cannon-mean practice (several shots, then estimate cannon aim)
% ------------------------------------------------------------------

al_bigScreen(taskParam, txt.secondPracticeHeader, txt.secondPractice, false);

nTrials = taskParam.gParam.practTrialsHid;
haz = 0;
concentration = 12;
taskParam.trialflow.exp = 'cannonPract1';

b = 1;
totalFail = 0;
while 1

    file_name_suffix = sprintf('_b%i', b);

    % Generate outcomes: new cannon aim every cannonPractNumOutcomes trials
    taskData = al_taskDataMain(nTrials, taskParam.gParam.taskType);
    nRep = nTrials/taskParam.gParam.cannonPractNumOutcomes;
    taskParam.gParam.blockIndices = linspace(1, nTrials+1, nRep+1);
    taskParam.gParam.catchTrialProb = 0.0;
    taskData = taskData.al_cannonData(taskParam, haz, concentration, taskParam.gParam.safe);
    taskData = taskData.al_confettiData(taskParam);

    testPassed = al_cannonPractice(taskParam, taskData, nTrials, file_name_suffix);

    if (sum(testPassed) < taskParam.gParam.cannonPractCriterion) && taskParam.unitTest.run == false
        WaitSecs(0.5)
        totalFail = totalFail + 1;
        if totalFail == taskParam.gParam.cannonPractFailCrit
            break
        end
        al_bigScreen(taskParam, txt.practiceBlockFailHeader, txt.cannonPracticeFail, true);
    else
        break
    end
    b = b + 1;
end

KbReleaseWait();

end


function conditionIntroduction(taskParam, txt, condition, design)
%CONDITIONINTRODUCTION Condition-specific introduction and practice

% Condition-specific text and labels
if isequal(condition, 'changepoint')
    introHeader = txt.changepointIntroHeader;
    introTxt = txt.changepointIntro;
    hiddenTxt = txt.changepointHiddenPractice;
    label = 'Changepoint';
else
    introHeader = txt.oddballIntroHeader;
    introTxt = txt.oddballIntro;
    hiddenTxt = txt.oddballHiddenPractice;
    label = 'Oddball';
end

% Display settings as in experimental blocks
taskParam.trialflow.condition = condition;
taskParam.trialflow.colors = 'dark';
taskParam.trialflow.shot = 'static';
taskParam.trialflow.shieldAppearance = 'lines';
taskParam.trialflow.confetti = 'show confetti cloud';
taskParam.trialflow.saveData = 'true';
taskParam.cannon = taskParam.cannon.al_staticConfettiCloud(taskParam.trialflow.colors, taskParam.display);
taskParam.circle.rotAngle = 0;

% Minimum number of changepoints/oddballs in practice blocks
minEvents = 2;

% 1. Explain generative process and practice with visible cannon
% ---------------------------------------------------------------

al_bigScreen(taskParam, introHeader, introTxt, false);

taskParam.trialflow.cannon = 'show cannon';
taskParam.trialflow.exp = 'practVis';
taskParam.gParam.useCatchTrials = false; % cannon is visible anyway
taskData = al_cpOddballEEGGenerateBlock(taskParam, condition, design.condPractTrialsVis, design, minEvents);
taskData.block(:) = 0;
taskParam.unitTest.pred = zeros(design.condPractTrialsVis, 1);
al_cpOddballEEGLoop(taskParam, ['practice' label 'Vis'], taskData, design.condPractTrialsVis, '_p1');

% 2. Practice with hidden cannon
% ------------------------------

al_bigScreen(taskParam, txt.hiddenPracticeHeader, hiddenTxt, false);

taskParam.trialflow.cannon = 'hide cannon';
taskParam.trialflow.exp = 'practHid';
taskParam.gParam.useCatchTrials = design.useCatchTrials;
taskData = al_cpOddballEEGGenerateBlock(taskParam, condition, design.condPractTrialsHid, design, minEvents);
taskData.block(:) = 0;
taskParam.unitTest.pred = zeros(design.condPractTrialsHid, 1);
al_cpOddballEEGLoop(taskParam, ['practice' label 'Hid'], taskData, design.condPractTrialsHid, '_p2');

% 3. Start of experimental blocks of this condition
% -------------------------------------------------

al_bigScreen(taskParam, txt.startTaskHeader, txt.startTask, false);

end
