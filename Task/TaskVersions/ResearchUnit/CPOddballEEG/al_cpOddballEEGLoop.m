function taskData = al_cpOddballEEGLoop(taskParam, condition, taskData, trial, file_name_suffix)
%AL_CPODDBALLEEGLOOP This function runs the trials of the
% changepoint-vs.-oddball EEG version of the confetti-cannon task
%
%   The trial structure and timing are identical to the common
%   confetti-cannon version (al_confettiLoop), so that EEG data of the
%   changepoint condition can be compared to other projects of the
%   research unit. Differences: condition-specific EEG triggers
%   (see al_cpOddballEEGTriggerCodes) and child-friendly feedback texts.
%
%   Trial sequence (static version)
%       jittered ITI -> baseline fixation -> prediction (self-paced)
%       -> fixation 1 -> OUTCOME -> fixation 2 -> shield (feedback)
%       -> fixation 3 (white dot; blinks allowed) -> fixed ITI
%
%   Input
%       taskParam: Task-parameter-object instance
%       condition: Condition label stored in data (e.g., 'changepoint',
%                  'oddball', 'practiceChangepoint')
%       taskData: Task-data-object instance
%       trial: Number of trials
%       file_name_suffix: Suffix of saved files
%
%   Output
%       taskData: Task-data-object instance


% Check if file name suffix is provided
if ~exist('file_name_suffix', 'var') || isempty(file_name_suffix)
    file_name_suffix = '';
end

% Save name
taskData.savename = sprintf('cpOddballEEG_%s_%s_g%d_%s%s', taskParam.trialflow.exp, condition, taskParam.subject.group, taskParam.subject.ID, file_name_suffix);

% Wait until keys released
KbReleaseWait();

% Set text size and font
Screen('TextSize', taskParam.display.window.onScreen, taskParam.strings.textSize);
Screen('TextFont', taskParam.display.window.onScreen, 'Arial');
Screen('FillRect', taskParam.display.window.onScreen, taskParam.colors.background);

% Initialize and start eye-tracker (optional)
if taskParam.gParam.eyeTracker
    taskParam.eyeTracker = taskParam.eyeTracker.initializeEyeLink(taskParam, file_name_suffix);
    taskParam = taskParam.eyeTracker.startRecording(taskParam);
end

% Not a passive-viewing version
taskData.passiveViewingCondition = false;

% Store commit hash
taskData.commitHash = taskParam.gParam.commitHash;

if taskParam.gParam.eyeTracker && taskParam.gParam.onlineSaccades
    eyeused = Eyelink('EyeAvailable');
end

% Experimental trials vs. practice (determines jitter and durations)
isExpTiming = isequal(taskParam.trialflow.exp, 'exp') || isequal(taskParam.trialflow.exp, 'practHid');

% Cycle over trials
% -----------------

for i = 1:trial

    % Trial number on eye-tracker display (optional)
    if taskParam.gParam.eyeTracker
        Eyelink('command', 'record_status_message "TRIAL %d/%d"', i, trial);
        Eyelink('message', 'TRIALID %d', i);
    end

    % Save constant variables on each trial
    taskData.currTrial(i) = i;
    taskData.age(i) = taskParam.subject.age;
    taskData.ID{i} = taskParam.subject.ID;
    taskData.gender{i} = taskParam.subject.gender;
    taskData.date{i} = taskParam.subject.date;
    taskData.cBal(i) = taskParam.subject.cBal;
    taskData.rew(i) = taskParam.subject.rew;
    taskData.group(i) = taskParam.subject.group;
    taskData.confettiStd(i) = taskParam.cannon.confettiStd;
    taskData.cond{i} = condition;
    taskData.passiveViewing(i) = false;

    % Timestamp for measuring jitter duration for validation purposes
    jitTest = GetSecs();

    % Jitters
    if isExpTiming
        taskData.actJitterOnset(i) = rand * taskParam.timingParam.jitterITI;
        taskData.actJitterFixCrossOutcome(i) = rand * taskParam.timingParam.jitterFixCrossOutcome;
        taskData.actJitterOutcome(i) = rand * taskParam.timingParam.jitterOutcome;
        taskData.actJitterFixCrossShield(i) = rand * taskParam.timingParam.jitterFixCrossShield;
        taskData.actJitterShield(i) = rand * taskParam.timingParam.jitterShield;
    else
        taskData.actJitterOnset(i) = rand * taskParam.timingParam.jitterITIPract;
        taskData.actJitterFixCrossOutcome(i) = rand * taskParam.timingParam.jitterFixCrossOutcomePract;
        taskData.actJitterOutcome(i) = rand * taskParam.timingParam.jitterOutcomePract;
        taskData.actJitterFixCrossShield(i) = rand * taskParam.timingParam.jitterFixCrossShieldPract;
        taskData.actJitterShield(i) = rand * taskParam.timingParam.jitterShieldPract;
    end

    % Onset jitter
    % ------------

    WaitSecs(taskData.actJitterOnset(i));

    if taskParam.gParam.printTiming
        fprintf('\nTrial %.0f:\nJitter duration: %.5f\n', i, GetSecs() - jitTest)
    end

    % Baseline period
    % ---------------

    al_fixationPhase(taskParam)
    Screen('DrawingFinished', taskParam.display.window.onScreen);
    taskData.timestampBaseline(i) = GetSecs() - taskParam.timingParam.ref;
    timestamp = GetSecs() + 0.001;
    Screen('Flip', taskParam.display.window.onScreen, timestamp);
    WaitSecs(taskParam.timingParam.baselineFixLength);

    if taskParam.gParam.printTiming
        baselineTiming = GetSecs() - taskParam.timingParam.ref;
        fprintf('Baseline duration: %.5f\n', baselineTiming - taskData.timestampBaseline(i))
    end

    % Trial-onset trigger
    taskData.triggers(i,1) = al_sendTrigger(taskParam, taskData, condition, i, 'trialOnset');
    taskData.timestampOnset(i) = GetSecs() - taskParam.timingParam.ref;

    % Timestamp prediction phase onset for RT
    initRT_Timestamp = GetSecs();

    % Self-paced prediction phase
    % ---------------------------
    % (al_mouseLoop sends response-onset and response-logged triggers)

    SetMouse(taskParam.display.screensize(3)/2, taskParam.display.screensize(4)/2, taskParam.display.window.onScreen)
    [taskData, taskParam] = al_mouseLoop(taskParam, taskData, condition, i, initRT_Timestamp);
    taskData.timestampPrediction(i) = GetSecs() - taskParam.timingParam.ref;

    if taskParam.gParam.printTiming
        fprintf('Initiation RT: %.5f\n', taskData.initiationRTs(i))
        fprintf('RT: %.5f\n', taskData.RT(i))
    end

    % Reference for flip timing
    timestamp = GetSecs();

    % Prediction error & estimation error
    taskData.predErr(i) = al_diff(taskData.outcome(i), taskData.pred(i));
    taskData.estErr(i) = al_diff(taskData.distMean(i), taskData.pred(i));

    % Record hit
    if abs(taskData.predErr(i)) <= taskData.allShieldSize(i)/2
        taskData.hit(i) = 1;
    else
        taskData.hit(i) = 0;
    end

    % Record belief update
    if i > 1
        taskData.UP(i) = al_diff(taskData.pred(i), taskData.pred(i-1));
    end

    % Optionally, show confetti animation (practice with visible cannon)
    if isequal(taskParam.trialflow.shot, 'animate cannonball')
        background = false;
        taskData = al_confetti(taskParam, taskData, i, background, timestamp);
        if taskParam.gParam.printTiming
            shotTiming = GetSecs() - taskParam.timingParam.ref;
            fprintf('Shot duration: %.5f\n', shotTiming - taskData.timestampPrediction(i))
        end
    end

    % Performance
    if taskData.hit(i) == 1
        taskData.perf(i) = taskParam.gParam.rewMag;
    else
        taskData.perf(i) = 0;
    end
    taskData.accPerf(i) = nansum(taskData.perf);

    % Fixation 1 (static version)
    % ---------------------------

    if isequal(taskParam.trialflow.shot, 'static')

        al_fixationPhase(taskParam)
        timestamp = timestamp + 0.001;
        Screen('DrawingFinished', taskParam.display.window.onScreen);
        Screen('Flip', taskParam.display.window.onScreen, timestamp);

        taskData.triggers(i,4) = al_sendTrigger(taskParam, taskData, condition, i, 'fix1');
        taskData.timestampFixCross1(i) = GetSecs() - taskParam.timingParam.ref;
    end

    % Outcome (static version)
    % ------------------------

    if isequal(taskParam.trialflow.shot, 'static')

        al_drawCircle(taskParam)
        Screen('DrawDots', taskParam.display.window.onScreen, taskParam.cannon.xyMatrixRing, taskParam.cannon.sCloud, taskParam.cannon.colvectCloud, [taskParam.display.window.centerX, taskParam.display.window.centerY], 1);
        al_drawFixPoint(taskParam)
        al_tickMark(taskParam, taskData.pred(i), 'pred');
        taskParam = al_confettiOutcome(taskParam, taskData, i);
        Screen('DrawingFinished', taskParam.display.window.onScreen);

        if isExpTiming
            fixCrossOutcome = taskParam.timingParam.fixCrossOutcome;
        else
            fixCrossOutcome = taskParam.timingParam.fixCrossOutcomePract;
        end
        timestamp = timestamp + fixCrossOutcome + taskData.actJitterFixCrossOutcome(i);
        Screen('Flip', taskParam.display.window.onScreen, timestamp);

        % Outcome trigger (changepoint/oddball/regular, catch trial)
        taskData.triggers(i,5) = al_sendTrigger(taskParam, taskData, condition, i, 'outcome');
        taskData.timestampOutcome(i) = GetSecs() - taskParam.timingParam.ref;

        if taskParam.gParam.printTiming
            fprintf('Fixation-cross 1 duration: %.5f\n', taskData.timestampOutcome(i) - taskData.timestampFixCross1(i))
        end
    end

    % Fixation 2 (static version)
    % ---------------------------

    if isequal(taskParam.trialflow.shot, 'static')

        al_fixationPhase(taskParam)
        Screen('DrawingFinished', taskParam.display.window.onScreen);
        timestamp = timestamp + taskParam.timingParam.outcomeLength + taskData.actJitterOutcome(i);
        Screen('Flip', taskParam.display.window.onScreen, timestamp);

        taskData.triggers(i,6) = al_sendTrigger(taskParam, taskData, condition, i, 'fix2');
        taskData.timestampFixCross2(i) = GetSecs() - taskParam.timingParam.ref;

        if taskParam.gParam.printTiming
            fprintf('Outcome duration: %.5f\n', taskData.timestampFixCross2(i) - taskData.timestampOutcome(i))
        end
    end

    % Shield
    % ------

    al_drawCircle(taskParam)
    Screen('DrawDots', taskParam.display.window.onScreen, taskParam.cannon.xyMatrixRing, taskParam.cannon.sCloud, taskParam.cannon.colvectCloud, [taskParam.display.window.centerX, taskParam.display.window.centerY], 1);
    al_drawFixPoint(taskParam)

    if isequal(taskParam.trialflow.shot, 'static')
        al_shield(taskParam, taskData.allShieldSize(i), taskData.pred(i), taskData.shieldType(i))
        regenerateParticles = false;
        al_confettiOutcome(taskParam, taskData, i, regenerateParticles);
    end

    Screen('DrawingFinished', taskParam.display.window.onScreen);
    timestamp = timestamp + taskParam.timingParam.fixCrossShield + taskData.actJitterFixCrossShield(i);
    Screen('Flip', taskParam.display.window.onScreen, timestamp);

    % Shield trigger (hit vs. miss)
    taskData.triggers(i,7) = al_sendTrigger(taskParam, taskData, condition, i, 'shield');
    taskData.timestampShield(i) = GetSecs() - taskParam.timingParam.ref;

    if taskParam.gParam.printTiming && isequal(taskParam.trialflow.shot, 'static')
        fprintf('Fixation-cross 2 duration: %.5f\n', taskData.timestampShield(i) - taskData.timestampFixCross2(i))
    end

    if taskParam.gParam.eyeTracker && taskParam.gParam.onlineSaccades
        taskData.sacc(i) = taskParam.eyeTracker.checkSaccade(eyeused, taskParam.display.zero);
    end

    % Fixation 3: white dot, blinks allowed (static version)
    % ------------------------------------------------------

    if isequal(taskParam.trialflow.shot, 'static')

        al_fixationPhase(taskParam, [222,222,222])
        Screen('DrawingFinished', taskParam.display.window.onScreen);
        timestamp = timestamp + taskParam.timingParam.shieldLength + taskData.actJitterShield(i);
        Screen('Flip', taskParam.display.window.onScreen, timestamp);

        taskData.triggers(i,8) = al_sendTrigger(taskParam, taskData, condition, i, 'fix3');
        taskData.timestampFixCross3(i) = GetSecs() - taskParam.timingParam.ref;

        if taskParam.gParam.printTiming
            fprintf('Shield duration: %.5f\n', taskData.timestampFixCross3(i) - taskData.timestampShield(i))
        end
    end

    % Fixed inter-trial interval
    WaitSecs(taskParam.timingParam.fixedITI);

    % Offset timestamp
    taskData.timestampOffset(i) = GetSecs() - taskParam.timingParam.ref;
    if taskParam.gParam.printTiming
        if isequal(taskParam.trialflow.shot, 'static')
            fprintf('Fixation-cross 3 duration: %.5f\n', taskData.timestampOffset(i) - taskData.timestampFixCross3(i))
        else
            fprintf('Shield duration: %.5f\n', taskData.timestampOffset(i) - taskData.timestampShield(i))
        end
    end
end

% Add stimulus values
taskData.rotationRad = taskParam.circle.rotationRad;

% Save data and give feedback
% ---------------------------

if ~taskParam.unitTest.run

    % Save Eyelink data
    if taskParam.gParam.eyeTracker && isequal(taskParam.trialflow.saveEtData, 'true')
        et_path = pwd;
        et_file_name = [taskParam.eyeTracker.et_file_name, '.edf'];
        al_saveEyelinkData(et_path, et_file_name)
        Eyelink('StopRecording');
    end

    % Save behavioral data
    if isequal(taskParam.trialflow.saveData, 'true')
        al_saveData(taskData)
    end

    % Feedback
    currPoints = nansum(taskData.hit);
    header = taskParam.instructionText.blockFeedbackHeader;
    txt = sprintf(taskParam.instructionText.blockFeedback, currPoints);
    feedback = true;
    al_bigScreen(taskParam, header, txt, feedback);

    KbReleaseWait();
end
end
