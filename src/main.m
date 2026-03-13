% LSB Watermarking
% This is the main Interface to run for watermark embedding, extraction, analysis (PSNR), and robustness testing.

% Loading a cover image
imagname = './data/input/sealion.tif';  % hardcoded default image

try
    original_image = imread(imagname);
catch
    error('Could not open the image file: %s\n', imagname);
end

[h, w, c] = size(original_image);
fprintf('original image loaded "%s"\n', imagname);

% input taken to send watermark message
message = input('\nEnter your watermark message (default: "Copyright by HBKU"): ', 's');

if isempty(message)
    message = 'Copyright by HBKU';  % I pass as default if nothing is passed
end

% I made a simple interface so that user can select conveniently
fprintf('\nWatermarking options:\n');
fprintf('1. Simple sequential\n');
fprintf('2. Random Spreading\n');
fprintf('3. Mark repetition (sequential + repetitions)\n');
mode_Choice = input('Select method (1-3): ');

% incase if the user selects one of themm we pass accordingly to our
% function
switch mode_Choice
    case 1
        method = 'sequential';
    case 2
        method = 'random';
    case 3
        method = 'sequential';  % repetition flag handles this internally
    otherwise
        fprintf('Unrecognized input sticking with default sequential\n');
        method = 'sequential';
end

% how many times we need to repeat the message, to send
numCopies = input('Enter how many times to repeat watermark: ');

if isempty(numCopies) || numCopies < 1
    fprintf('Invalid entry, using single repetition.\n');
    numCopies = 1;
end

% Least significant bit depth required according to the requirement
lsb_depth = input('How many LSB bits per pixel? (1-8): ');

if isempty(lsb_depth) || lsb_depth < 1 || lsb_depth > 8
    fprintf('Invalid input, defaulting to 1 bit per pixel.\n'); % this is done to make sure nothing is passed empty
    lsb_depth = 1;
end

% Random seed for spreading, just incase if I need to repeat the results
rng_seed = 12345;

if strcmpi(method, 'random')
    userSeed = input('Please provide a random seed for consistency or leave it blank: ');
    if ~isempty(userSeed)
        rng_seed = userSeed;
    end
end

verbose = true;  % enabled for detailed output in the console

% Embedding the watermark into our image
fprintf('\nEmbedding watermark\n');
[stegoImg, embedInfo] = inject(original_image, message, method, numCopies, lsb_depth, rng_seed, verbose);

imshow(stegoImg) 
title('Stego Image Output')

imwrite(stegoImg, './data/output/stego.png');
fprintf('Watermarked image saved as "stego.png"\n');

% attemptting to extract from stego image that was watermarked
fprintf('\nExtracting watermark...\n');
[rawBits, recoveredText, allExtracts] = extract(stegoImg, embedInfo, verbose);

if embedInfo.isText
    fprintf('Extracted message: "%s"\n', recoveredText);
else
    fprintf('Extracted raw bit pattern of length %d\n', length(rawBits));
end

% Assessing quality via PSNR 
fprintf('\nComparing quality (PSNR)\n');
QualitypSNR = mypsnr(original_image, stegoImg);
fprintf('PSNR (original vs. stego): %.2f dB\n', QualitypSNR);

% Optional for watermark length estimation
fprintf('\nOptional: Estimating watermark length using autocorrelation\n');
try
    estimatedLen = detect_length(stegoImg, embedInfo, 2000, true);  % arbitrary 2000 sample cap
    if isnan(estimatedLen)
        fprintf('Could not detect length reliably\n');
    else
        fprintf('Estimated watermark period: %d bits\n', estimatedLen);
    end

catch err
    fprintf('Auto-detection failed: %s\n', err.message);
end

% Optional for JPEG compression test
fprintf('\nOptional: JPEG compression and recovery\n');
jpegchoice = input('run JPEG robustness test? (y/n): ', 's'); %default: no

if isempty(jpegchoice)
    jpegchoice = 'n'; 
end
    
if lower(jpegchoice(1)) == 'y'
    jpeg_quality = input('Enter JPEG compression quality (1–100, default: 50): ');
    
    if isempty(jpeg_quality) || jpeg_quality < 1 || jpeg_quality > 100
        jpeg_quality = 50;  % sanity fallback
    end

    compressedFile = './data/output/stego_jpeg.jpg';
    imwrite(stegoImg, compressedFile, 'jpg', 'Quality', jpeg_quality);
    fprintf('Saved JPEG version at quality %d as "%s".\n', jpeg_quality, compressedFile);

    % Reload and try extraction again
    jpegStego = imread(compressedFile);

    fprintf('\nTrying to extract directly from JPEG\n');
    [~, textFromJPEG] = extract(jpegStego, embedInfo, verbose);
    if embedInfo.isText
        fprintf('JPEG extraction result: "%s"\n', textFromJPEG);
    else
        fprintf('JPEG extraction produced a raw bit pattern.\n');
    end

    fprintf('\nTrying majority-vote based recovery (to enhance robustness)\n');
    [bitsRecovered, textRecovered] = recover_majority(jpegStego, embedInfo, verbose);
    if embedInfo.isText
        fprintf('Majority-based recovery says: "%s"\n', textRecovered);
    else
        fprintf('Recovered %d bits via majority vote.\n', length(bitsRecovered));
    end
else
    fprintf('Skipping JPEG compression experiment.\n');
end
