% This function calculates the Peak signal to noise ration between 2 images
% I have writen tehe logic in a way that makes them they are uint8 and same
% size, they work with both RGB and grayscale

function psnrVal = mypsnr(origImg, distImg)

    % sanity checking
    if ~isa(origImg, 'uint8') || ~isa(distImg, 'uint8')
        error('mypsnr: Expected both images to be uint8.');
    end

    if ~isequal(size(origImg), size(distImg))
        error('mypsnr: Image dimensions don''t match.');
    end

    % converting to double for math uint8 would destroy the values
    A = double(origImg);  
    B = double(distImg);

    % Difference matrix
    diff_img = A - B;

    % Mean Squared Error (mse) across all pixels and the channels
    squaredDiff = diff_img .^ 2;
    mse = mean(squaredDiff(:));

    % calculating PSNR
    if mse == 0
        psnrVal = Inf;  
        
    else
        maxVal = 255;  % Since we are dealing with 8-bit images
        ratio = (maxVal ^ 2) / mse;
        psnrVal = 10 * log10(ratio);  % standard PSNR formula
    end
end
