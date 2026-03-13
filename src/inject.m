% This function is written to inject a watermark using the LSB replacement
% approach

function [stegoImg, info] = inject(cover_Img, message, strategy, replicas, bits_Per_Pixel, seed, verbose)
    
    if nargin < 3 || isempty(strategy)
        strategy = 'sequential'; 
    end
    if nargin < 4 || isempty(replicas)
        replicas = 1;            
    end
    
    if nargin < 5 || isempty(bits_Per_Pixel)
        bits_Per_Pixel = 1;        
    end
    
    if nargin < 6 || isempty(seed)
        seed = 12345;            
    end
    
    if nargin < 7 || isempty(verbose)
      verbose = true;          
    end

    % to validate our inputs
    if ~isa(cover_Img, 'uint8')
        error('coverImg must be uint8'); 
    end
    if bits_Per_Pixel < 1 || bits_Per_Pixel > 8
        error('bitsPerPixel must be between 1 and 8');
    end

    if ndims(cover_Img) == 3
        y = cover_Img(:,:,1);  % we will be using only red channel for watermark
    else
        y = cover_Img; % otherwise we are assuming its a grayscale
    end

   
    % convert our message to bits (LSB-first)
    if ischar(message) || isstring(message)
        isText = true;
        wmBits = text_to_bits(char(message));
    
    else
        isText = false;
        message = message(:);
        if ~all(message==0 | message==1)
            error('our message must be between 0/1 bit vector');
        end
        wmBits = uint8(message(:));
    end

    % we will repeat watermark if requested
    wmLen = numel(wmBits);
    payloadBits = repmat(wmBits, replicas, 1);
    payloadLen  = numel(payloadBits);

    % ensuring capacity
    nPixels   = numel(y);
    capacity  = nPixels * bits_Per_Pixel; 
    
    if payloadLen > capacity
        error('watermark is too large, we need %d bits, capacity %d bits', payloadLen, capacity);
    end

    % we'll choose pixel order in this logic
    nUse = ceil(payloadLen / bits_Per_Pixel);
    
    switch lower(strategy)
        case 'sequential'
            indices = 1:nUse;
        
        case 'random'
            rng(seed); 
            r = randperm(nPixels); % random permutataion for spreading
            indices = r(1:nUse);
        case 'repetition'
            indices = 1:nUse;  % same as sequential but payload carries repetition
        
        otherwise
            error('Unknown strategy: %s', strategy);
    end

    % our embedding loop (LSB-first)
    mask = uint8(255 - (2^bits_Per_Pixel - 1));  % clears LSBs
    imgVec = y(:); % flatlining
    imgVec = uint8(imgVec); % needs to be in uint8

    bit_pos = 1;
    for i = 1:nUse
        pixIdx = indices(i);
        oldPix = imgVec(pixIdx);

        % collecting k bits
        remaining = payloadLen - (bit_pos-1);
        take = min(bits_Per_Pixel, remaining);
        chunk = zeros(1, bits_Per_Pixel, 'uint8');
        if take > 0
            chunk(1:take) = payloadBits(bit_pos:(bit_pos+take-1));
        end
        bit_pos = bit_pos + take;

        % Build integer from LSB-first chunk
        val = uint8(0);
        for b = 1:bits_Per_Pixel
            if chunk(b)==1
                val = val + uint8(2^(b-1));
            end
        end

        % Applying
        imgVec(pixIdx) = bitor(bitand(oldPix, mask), val);
        if bit_pos > payloadLen, break; end
    end

    % reshaping and restoring RGB if needed
    yStego = reshape(imgVec, size(y));
    if ndims(cover_Img)==3
        stegoImg = cover_Img;
        stegoImg(:,:,1) = yStego;
    else
        stegoImg = yStego;
    end

    % our metadata needed while extraction
    info = struct();
    info.strategy          = strategy;
    info.replicas          = replicas;
    info.bitsPerPixel      = bits_Per_Pixel;
    info.seed              = seed;
    info.wmLengthBits      = wmLen;
    info.payloadLengthBits = payloadLen;
    info.indices           = indices(:);
    info.isText            = isText;

    if verbose
        fprintf('(Injecting) finished,  Payload bits: %d / Capacity: %d\n', payloadLen, capacity);
    end
end
