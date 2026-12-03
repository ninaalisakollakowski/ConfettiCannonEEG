function triggerID = al_cpOddballEEGGetTrigger(taskParam, taskData, condition, trial, Tevent)
%AL_CPODDBALLEEGGETTRIGGER This function returns the trigger code of the
% current event in the changepoint-vs.-oddball EEG version
%
%   The function only determines the code. Sending is done in
%   al_sendTrigger, which calls al_cpOddballEEGWriteTrigger.
%
%   Input
%       taskParam: Task-parameter-object instance
%       taskData: Task-data-object instance (can be nan for block events)
%       condition: Current condition ('changepoint' or 'oddball'); for
%                  responses within al_mouseLoop, this can also be a
%                  practice condition. Then, trialflow.condition is used.
%       trial: Current trial (for block events: current block number)
%       Tevent: Event type
%
%   Output
%       triggerID: Trigger code

codes = al_cpOddballEEGTriggerCodes();

% Determine condition type: changepoint vs. oddball
if isequal(condition, 'oddball') || isequal(condition, 'changepoint')
    condType = condition;
else
    condType = taskParam.trialflow.condition;
end
isOddballCond = isequal(condType, 'oddball');

switch Tevent

    case 'trialOnset'
        triggerID = codes.trialOnset;

    case 'responseOnset'
        triggerID = codes.responseOnset;

    case 'responseLogged'
        triggerID = codes.responseLogged;

    case 'fix1'
        triggerID = codes.fix1;

    case 'fix2'
        triggerID = codes.fix2;

    case 'fix3'
        triggerID = codes.fix3;

    case 'outcome'

        isCatch = taskData.catchTrial(trial) == 1;
        if isOddballCond
            isEvent = taskData.oddball(trial) == 1;
            triggerID = codes.outcomeOddballBase + isEvent + 2*isCatch;
        else
            isEvent = taskData.cp(trial) == 1;
            triggerID = codes.outcomeChangepointBase + isEvent + 2*isCatch;
        end

    case 'shield'

        isHit = taskData.hit(trial) == 1;
        if isOddballCond
            triggerID = codes.shieldOddballBase + isHit;
        else
            triggerID = codes.shieldChangepointBase + isHit;
        end

    case 'blockStart'

        if isOddballCond
            triggerID = codes.blockStartOddballBase + trial;
        else
            triggerID = codes.blockStartChangepointBase + trial;
        end

    case 'blockEnd'
        triggerID = codes.blockEndBase + trial;

    case 'experimentStart'
        triggerID = codes.experimentStart;

    case 'experimentEnd'
        triggerID = codes.experimentEnd;

    otherwise
        triggerID = codes.undefined;
end

% Make sure that trigger fits into 8 bit
if triggerID < 1 || triggerID > 255
    triggerID = codes.undefined;
end

end
