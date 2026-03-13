% This function is written to turn a stream of LSB-first bits into ascii
% characters

function txt = bits_to_text(bits)

    % flattening the input and cast to uint8
    bits = uint8(bits(:));
    totalBits = numel(bits);
    
    % complete bytes 
    numChars = floor(totalBits / 8);
    byteBuffer = zeros(numChars, 1, 'uint8');  % prealloc to store output chars

    bit_ptr = 1;  % marking the start at the beginning of the bitstream

    for ch = 1:numChars
        current_byte = uint8(0);
        
        % one byte (8 bits) at one time, LSB first
        for bitPos = 1:8
            if bits(bit_ptr) == 1
                current_byte = current_byte + uint8(2^(bitPos - 1));
            end
            bit_ptr = bit_ptr + 1;
        end
        
        byteBuffer(ch) = current_byte;
    end

    % Converting byte array to characters
    txt = char(byteBuffer.');
end
