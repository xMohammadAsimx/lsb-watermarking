% This function decides the final bit based on majority rule across
% replicas

function majority = majority_vote(allCopies)

    % if the input isn't already uint8
    allCopies = uint8(allCopies);

    % to find out how many replicas wetre dealing with
    numReplicas = size(allCopies, 2);

    % Adding up the 1s in each row i.e. across each bit position
    bitTotals = sum(allCopies, 2);

    % Applying the majority rule
    % if more than half or exactly half are 1s, then output 1, otherwise, it's a 0
    threshold = ceil(numReplicas / 2);
    majority = uint8(bitTotals >= threshold);
    
end
