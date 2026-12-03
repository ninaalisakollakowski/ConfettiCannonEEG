function al_cpOddballEEGWriteTrigger(taskParam, triggerID)
%AL_CPODDBALLEEGWRITETRIGGER This function writes a trigger to the EEG
% (BrainVision Recorder)
%
%   PLACEHOLDER: The concrete hardware connection to BrainVision Recorder
%   in the KOKU lab will be implemented later. Currently, the following
%   devices are prepared (taskParam.triggers.device):
%
%       'none':       Nothing is sent (default; for testing without EEG).
%       'triggerbox': Brain Products TriggerBox (virtual serial port).
%                     The port is opened in RunCPOddballEEGVersion
%                     (config.triggerSerialPort, e.g., 'COM3'). After the
%                     pulse duration, the port is reset to 0.
%                     TODO: verify COM port, pulse duration, and timing
%                     with a photodiode in the lab.
%       'parallel':   Parallel port (e.g., io64/inpoutx64 on Windows).
%                     TODO: implement once lab set-up is known.
%
%   Triggers are only sent during the experimental blocks
%   (trialflow.exp = 'exp'), not during instructions and practice.
%
%   Input
%       taskParam: Task-parameter-object instance
%       triggerID: Trigger code (1-255)
%
%   Output
%       None

% Only send triggers during experimental blocks
if ~isequal(taskParam.trialflow.exp, 'exp')
    return
end

switch taskParam.triggers.device

    case 'none'

        % Placeholder: no trigger is sent
        return

    case 'triggerbox'

        % Brain Products TriggerBox: write code, wait, reset to 0
        IOPort('Write', taskParam.triggers.session, uint8(triggerID), 0);
        WaitSecs(taskParam.triggers.pulseDuration);
        IOPort('Write', taskParam.triggers.session, uint8(0), 0);

    case 'parallel'

        % TODO: Implement parallel-port triggers once the lab set-up is
        % known, for example:
        %   io64(taskParam.triggers.session, taskParam.triggers.port, triggerID);
        %   WaitSecs(taskParam.triggers.pulseDuration);
        %   io64(taskParam.triggers.session, taskParam.triggers.port, 0);
        error('Parallel-port triggers are not implemented yet (placeholder)')

    otherwise
        error('Trigger device "%s" unknown', taskParam.triggers.device)
end

end
