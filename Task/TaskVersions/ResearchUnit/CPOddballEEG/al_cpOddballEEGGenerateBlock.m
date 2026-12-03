function taskData = al_cpOddballEEGGenerateBlock(taskParam, condition, nTrials, design, minEvents)
%AL_CPODDBALLEEGGENERATEBLOCK This function generates the outcomes of one
% block of the changepoint or oddball condition
%
%   Changepoint condition: Stable cannon aim that is occasionally
%   re-sampled (hazard rate design.haz; first trial counts as changepoint).
%
%   Oddball condition: Cannon aim follows a random walk
%   (gParam.driftConc). Occasionally, outcomes are oddballs that are
%   sampled uniformly across the circle (design.oddballProb).
%
%   Input
%       taskParam: Task-parameter-object instance
%       condition: 'changepoint' or 'oddball'
%       nTrials: Number of trials
%       design: Structure with design parameters (see RunCPOddballEEGVersion)
%       minEvents: Minimum number of changepoints/oddballs (optional;
%                  useful for short practice blocks). Default: 0
%
%   Output
%       taskData: Task-data-object instance

if ~exist('minEvents', 'var') || isempty(minEvents)
    minEvents = 0;
end

% One block per call: only first trial starts a new block
taskParam.gParam.blockIndices = 1;

% Re-generate until minimum number of events is reached
% (changepoint on first trial does not count)
nAttempts = 0;
while true

    taskData = al_taskDataMain(nTrials, taskParam.gParam.taskType);

    if isequal(condition, 'changepoint')
        taskData = taskData.al_cannonData(taskParam, design.haz, design.concentration, design.safe);
        nEvents = sum(taskData.cp(2:end));
    elseif isequal(condition, 'oddball')
        taskData = taskData.al_oddballData(taskParam, design.oddballProb, design.concentration, design.safe);
        nEvents = sum(taskData.oddball);
    else
        error('Condition "%s" unknown', condition)
    end

    nAttempts = nAttempts + 1;
    if nEvents >= minEvents || nAttempts >= 1000
        break
    end
end

% Generate confetti (particle colors etc.)
taskData = taskData.al_confettiData(taskParam);

% Condition-specific variables that are not set by the generating functions
if isequal(condition, 'changepoint')
    taskData.oddball(:) = 0;
    taskData.driftConc(:) = nan;
end

end
