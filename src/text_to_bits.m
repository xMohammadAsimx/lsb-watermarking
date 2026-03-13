% This function is written to turn a text into bunch of LSB-first bits.

function bits = text_to_bits(text)

    % to make sure that we're working with simple ASCII chars
    text = char(text);
    bytes = uint8(native2unicode(text, 'US-ASCII'));
    bytes = uint8(bytes(:));   % forcing a column vector

    % pre‑allocate space for all bits i.e. 8 per character
    n = numel(bytes);
    bits = zeros(n * 8, 1, 'uint8');

    % loop through each byte and get the bits
    index = 1;
    for i = 1:n
        b = bytes(i);
        for k = 1:8   % least significant bit first
            bits(index) = bitget(b, k);
            index = index + 1;
        end
    end
end
