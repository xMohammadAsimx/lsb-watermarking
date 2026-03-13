% In this function we extract the watermark using majority voting that were
% repeated across bits, and assuming that watermark was embedded with
% repitition strategy

function [wm_bits, wmText] = recover_majority(stegoImg, info, verbose)

    if nargin < 3
        verbose = true;  % our default to noisy mode
    end

    % we take all the repeated bit copies and weell sort them out next
    [~, ~, copiesMatrix] = extract(stegoImg, info, false);  % skip verbose output here, since we don't need

    % decide on final bits using majority rule
    wm_bits = majority_vote(copiesMatrix);

    % if the watermark was originally text, we decode it back
    if info.isText
        wmText = bits_to_text(wm_bits);
    
    else
        wmText = [];  % caller will just use the bits
    end

    % we report success
    if verbose
        fprintf('(recover_majority) done, Used %d replicas for majority voting.\n', info.replicas);
    end
end
