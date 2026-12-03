function blockConditions = al_cpOddballEEGBlockList(cBal, design)
%AL_CPODDBALLEEGBLOCKLIST This function returns the condition of each block
%
%   Input
%       cBal: Counterbalancing (1: changepoint first; 2: oddball first)
%       design: Structure with fields nBlocksPerCondition and
%               runConditions ('both', 'changepoint', or 'oddball')
%
%   Output
%       blockConditions: Cell array with condition of each block

if cBal == 1
    order = {'changepoint', 'oddball'};
elseif cBal == 2
    order = {'oddball', 'changepoint'};
else
    error('cBal must be 1 or 2')
end

% Optionally only run one condition (e.g., two-session design)
if ~isequal(design.runConditions, 'both')
    if ~ismember(design.runConditions, {'changepoint', 'oddball'})
        error('runConditions must be ''both'', ''changepoint'', or ''oddball''')
    end
    order = {design.runConditions};
end

blockConditions = {};
for c = 1:numel(order)
    blockConditions = [blockConditions, repmat(order(c), 1, design.nBlocksPerCondition)]; %#ok<AGROW>
end

end
