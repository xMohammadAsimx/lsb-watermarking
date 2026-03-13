% This fucntion extracts our watermakr bits from the injected image

function [wmBits, wmText, allCopies] = extract(stegoImg, info, verbose)
    
    % safety checks
    if nargin < 3
        verbose = true;
    end

    % check data type just in case if float image
    if ~isa(stegoImg, 'uint8')
        error('Stego image needs to be uint8');
    end

    % only using one channel, I followed similar approach as in inject(), assuming red for RGB
    if ndims(stegoImg) == 3
        y = stegoImg(:,:,1);
    else
        y = stegoImg;
    end

    % getting everything we need from the struct to extract
    k = info.bitsPerPixel;
    
    replicas = info.replicas;
    wmLen = info.wmLengthBits;
    
    payloadLen = info.payloadLengthBits;
    indices = info.indices(:);  % make sure it's a column

    % how many pixels were actually used so that we can read accordingly
    nPixelsUsed = ceil(payloadLen / k);

    % flattening the image to read
    imgVec = y(:);  % already uint8
    bits = zeros(payloadLen, 1, 'uint8');

    bitPos = 1;
    for p = 1:nPixelsUsed
        idx = indices(p);  % which pixel
        pix = imgVec(idx); % take the pixel value

        % taking k bits from it that are starting from bit 1 = LSB
        for b = 1:k
            if bitPos > payloadLen
                break;
            end
            bits(bitPos) = bitget(pix, b);  % read LSB-first
            bitPos = bitPos + 1;
        end

        % safe check if we go over
        if bitPos > payloadLen
            break;
        end
    end

    % chop into repetition columns
    allCopies = reshape(bits(1 : wmLen * replicas), wmLen, replicas);

    % Collapse into one using majority vote
    wmBits = majority_vote(allCopies);

    % optionally decode as text
    
    if info.isText
        wmText = bits_to_text(wmBits);
    else
        wmText = [];
    end

    % print something if verbose is passed
    if verbose
        fprintf('(Extracting) strategy = %s, reps = %d, bits/pixel = %d\n', info.strategy, info.replicas, info.bitsPerPixel);
    end
end
