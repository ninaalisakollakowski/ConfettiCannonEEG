function [allTaskData, totWin] = al_cpOddballEEGConditions(taskParam, design)
%AL_CPODDBALLEEGCONDITIONS This function runs the instructions and all
% experimental blocks of the changepoint-vs.-oddball EEG version
%
%   Blocks are grouped by condition (as in Nassar et al., 2019):
%       cBal 1: changepoint blocks first, then oddball blocks
%       cBal 2: oddball blocks first, then changepoint blocks
%   With design.runConditions, a single condition can be run (e.g., if
%   children are tested in two sessions; see risk mitigation in proposal).
%
%   Input
%       taskParam: Task-parameter-object instance
%       design: Structure with design parameters
%
%   Output
%       allTaskData: Structure with all task-data-object instances
%       totWin: Total number of hits

% Screen background
Screen('FillRect', taskParam.display.window.onScreen, taskParam.colors.background);

% Block list
% ----------

blockConditions = al_cpOddballEEGBlockList(taskParam.subject.cBal, design);
nBlocks = numel(blockConditions);
startsWithBlock = taskParam.subject.startsWithBlock;

% General instructions
% --------------------

if taskParam.gParam.runIntro && startsWithBlock == 1
    al_cpOddballEEGInstructions(taskParam, 'general', design);
end

% Settings of experimental blocks
% -------------------------------

taskParam.trialflow.shot = 'static';
taskParam.trialflow.colors = 'dark';
taskParam.trialflow.shieldAppearance = 'lines';
taskParam.trialflow.cannon = 'hide cannon';
taskParam.trialflow.confetti = 'show confetti cloud';
taskParam.trialflow.saveData = 'true';
taskParam.trialflow.saveEtData = 'true';
taskParam.trialflow.exp = 'exp';
taskParam.cannon = taskParam.cannon.al_staticConfettiCloud(taskParam.trialflow.colors, taskParam.display);

% Total number of hits and data of all blocks
totWin = 0;
allTaskData = struct();

% Marker: start of experimental part
al_sendTrigger(taskParam, nan, blockConditions{startsWithBlock}, nan, 'experimentStart');

% Loop over blocks
% ----------------

for b = startsWithBlock:nBlocks

    condition = blockConditions{b};
    taskParam.trialflow.condition = condition;

    % Condition-specific instructions and practice before first block of
    % a condition
    isFirstBlockOfCondition = b == 1 || ~isequal(blockConditions{b-1}, condition);
    if taskParam.gParam.runIntro && design.runConditionIntro && isFirstBlockOfCondition
        al_cpOddballEEGInstructions(taskParam, condition, design);
        taskParam.trialflow.exp = 'exp'; % instructions use local copy, but be explicit
    end

    % Task data
    taskData = al_cpOddballEEGGenerateBlock(taskParam, condition, taskParam.gParam.trials, design);
    taskData.block(:) = b;
    file_name_suffix = sprintf('_b%i', b);

    % Reminder of current condition
    al_indicateCPOddball(taskParam, condition);

    % Reset prediction spot
    taskParam.circle.rotAngle = taskParam.circle.initialRotAngle;

    % Marker: block start
    al_sendTrigger(taskParam, nan, condition, b, 'blockStart');

    % Run trials
    data = al_cpOddballEEGLoop(taskParam, condition, taskData, taskParam.gParam.trials, file_name_suffix);

    % Marker: block end
    al_sendTrigger(taskParam, nan, condition, b, 'blockEnd');

    % Store data
    allTaskData.(sprintf('%sBlock%d', condition, b)) = saveobj(data);
    totWin = totWin + nansum(data.hit);

    % Break before next block
    if b < nBlocks
        txt = sprintf(taskParam.instructionText.blockBreak, b, nBlocks);
        al_bigScreen(taskParam, ' ', txt, true);
    end
end

% Marker: end of experimental part
al_sendTrigger(taskParam, nan, condition, nan, 'experimentEnd');

end
