classdef al_cpOddballEEGUnitTests < matlab.unittest.TestCase
    %AL_CPODDBALLEEGUNITTESTS Unit tests for the changepoint-vs.-oddball
    % EEG version (outcome generation and trigger codes)
    %
    %   Run with: results = runtests('al_cpOddballEEGUnitTests')
    %   No Psychtoolbox window is required.

    properties
        taskParam
    end

    methods (TestMethodSetup)
        function createTaskParam(testCase)
            % Minimal task-parameter object for outcome generation

            gParam = al_gparam();
            gParam.taskType = 'HamburgCPOddballEEG';
            gParam.blockIndices = 1;
            gParam.driftConc = 30;
            gParam.useCatchTrials = true;
            gParam.catchTrialProb = 0.1;

            trialflow = al_trialflow();
            trialflow.shield = 'variableWithSD';
            trialflow.shieldType = 'constant';
            trialflow.distMean = 'fixed';
            trialflow.variability = 'stable';
            trialflow.exp = 'exp';
            trialflow.condition = 'changepoint';

            taskParam = al_objectClass();
            taskParam.gParam = gParam;
            taskParam.trialflow = trialflow;
            taskParam.circle = al_circle([0 0 1920 1080]);
            testCase.taskParam = taskParam;
            rng(1)
        end
    end

    methods (Test)

        function testOddballGeneration(testCase)
            % Oddballs occur at approximately the specified rate, never on
            % the first trial, never within "safe" trials, and never as
            % catch trials; no changepoints in oddball condition

            nTrials = 5000;
            safe = 3;
            oddballProb = 0.14;
            taskData = al_taskDataMain(nTrials, 'HamburgCPOddballEEG');
            taskData = taskData.al_oddballData(testCase.taskParam, oddballProb, 12, safe);

            testCase.verifyEqual(taskData.oddball(1), 0);
            testCase.verifyEqual(sum(taskData.cp), 0);
            testCase.verifyEqual(sum(taskData.catchTrial(taskData.oddball == 1)), 0);

            % Minimum distance between oddballs
            idx = find(taskData.oddball == 1);
            testCase.verifyGreaterThan(min(diff(idx)), safe);

            % Empirical rate (reduced by safe trials)
            expectedRate = oddballProb / (1 + safe*oddballProb);
            testCase.verifyEqual(mean(taskData.oddball), expectedRate, 'AbsTol', 0.02);

            % Outcomes and cannon aim in valid range
            testCase.verifyGreaterThanOrEqual(min([taskData.outcome; taskData.distMean]), 0);
            testCase.verifyLessThan(max([taskData.outcome; taskData.distMean]), 360);

            % Cannon aim drifts slowly (no jumps)
            aimChange = abs(al_diff(taskData.distMean(2:end), taskData.distMean(1:end-1)));
            testCase.verifyLessThan(max(aimChange), 90);
        end

        function testChangepointGeneration(testCase)
            % First trial is a changepoint; cannon aim constant between
            % changepoints

            taskData = al_taskDataMain(500, 'HamburgCPOddballEEG');
            taskData = taskData.al_cannonData(testCase.taskParam, 0.125, 12, 3);

            testCase.verifyEqual(taskData.cp(1), 1);
            noCP = find(taskData.cp(2:end) == 0) + 1;
            testCase.verifyEqual(taskData.distMean(noCP), taskData.distMean(noCP-1));
        end

        function testTriggerCodes(testCase)
            % Outcome and shield codes depend on condition, event, catch
            % trial, and hit

            taskData = al_taskDataMain(4, 'HamburgCPOddballEEG');
            taskData.cp = [1; 0; 0; 0];
            taskData.oddball = [0; 1; 0; 0];
            taskData.catchTrial = [0; 0; 1; 0];
            taskData.hit = [1; 0; 1; 0];
            tp = testCase.taskParam;

            getT = @(cond, trial, ev) al_cpOddballEEGGetTrigger(tp, taskData, cond, trial, ev);

            testCase.verifyEqual(getT('changepoint', 1, 'outcome'), 51);
            testCase.verifyEqual(getT('changepoint', 4, 'outcome'), 50);
            testCase.verifyEqual(getT('changepoint', 3, 'outcome'), 52);
            testCase.verifyEqual(getT('oddball', 2, 'outcome'), 61);
            testCase.verifyEqual(getT('oddball', 4, 'outcome'), 60);
            testCase.verifyEqual(getT('oddball', 3, 'outcome'), 62);
            testCase.verifyEqual(getT('changepoint', 1, 'shield'), 71);
            testCase.verifyEqual(getT('oddball', 2, 'shield'), 80);
            testCase.verifyEqual(getT('changepoint', 2, 'blockStart'), 112);
            testCase.verifyEqual(getT('oddball', 3, 'blockStart'), 123);
            testCase.verifyEqual(getT('oddball', 3, 'blockEnd'), 133);
            testCase.verifyEqual(getT('oddball', 1, 'fix2'), 5);
            testCase.verifyEqual(getT('practiceChangepointHid', 1, 'trialOnset'), 1);
        end

        function testBlockList(testCase)
            design.nBlocksPerCondition = 2;
            design.runConditions = 'both';
            testCase.verifyEqual(al_cpOddballEEGBlockList(1, design), {'changepoint', 'changepoint', 'oddball', 'oddball'});
            testCase.verifyEqual(al_cpOddballEEGBlockList(2, design), {'oddball', 'oddball', 'changepoint', 'changepoint'});
            design.runConditions = 'oddball';
            testCase.verifyEqual(al_cpOddballEEGBlockList(1, design), {'oddball', 'oddball'});
        end
    end
end
