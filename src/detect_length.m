% In this function we try to guess the repitition period of the watermark
% using autocorelation, we only use the pixels where the watermark was
% embedded

function estimatedLen = detect_length(stegoImg, info, maxLag, verbose)

    % Safety checks
    if nargin < 3 || isempty(maxLag)
        maxLag = 2000;  % feels like a safe upper bound
    end

    if nargin < 4
        verbose = true;
    end

    % we use only red channel if RGB image because that is where we
    % embedded
    if ndims(stegoImg) == 3
        channelData = stegoImg(:,:,1);
    else
        channelData = stegoImg;
    end

    % we focus only on the pixels we know were modified
    usedPixels = channelData(info.indices);

    % we tkae the least significant bit from each that i s where the watermark lives
    lsbBits = double(bitget(usedPixels, 1));

    % we remove DC offset so autocorr works better
    centeredBits = lsbBits - mean(lsbBits);

    % computing autocorrelation up to maxLag
    [corrVec, lagVec] = xcorr(centeredBits, maxLag);

    % we only care about positive lags
    positiveLags = lagVec > 0;
    corrVec = corrVec(positiveLags);
    lagVec = lagVec(positiveLags);

    % we also look for peaks in autocorr, that hint at periodicity
    minPeak = 0.1 * max(corrVec);  % ignore tiny peaks
    [~, peakLocs] = findpeaks(corrVec, 'MinPeakHeight', minPeak);

    if numel(peakLocs) < 2
        estimatedLen = NaN;  % we do not have enough data to guess
        if verbose
            disp('could nott detect enough peaks. Watermark period is unclear.');
        end
        return;
    end

    % guess period is based on spacing between consecutive peaks
    peakDiffs = diff(peakLocs);
    estimatedLen = mode(peakDiffs);  % common difference is probably our period

    if verbose
        fprintf('(detect_length) Estimated watermark repetition length: %d bits\n', estimatedLen);
    end
end
