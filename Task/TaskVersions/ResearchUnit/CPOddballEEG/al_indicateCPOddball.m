function al_indicateCPOddball(taskParam, condition)
%AL_INDICATECPODDBALL This function reminds participants of the current
% condition (changepoint vs. oddball) before each block
%
%   Input
%       taskParam: Task-parameter-object instance
%       condition: 'changepoint' or 'oddball'
%
%   Output
%       None

if isequal(condition, 'changepoint')
    header = taskParam.instructionText.changepointBlockHeader;
    txt = taskParam.instructionText.changepointBlock;
elseif isequal(condition, 'oddball')
    header = taskParam.instructionText.oddballBlockHeader;
    txt = taskParam.instructionText.oddballBlock;
else
    error('Condition "%s" unknown', condition)
end

feedback = false; % instruction mode
al_bigScreen(taskParam, header, txt, feedback);

end
