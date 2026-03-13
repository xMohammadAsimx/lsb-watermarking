% This script is written to experiment with PSNR for LSB watermarking, here
% we test how channing LSBs affect our PSNR

% Basic parameter setting and configuration
img_file = 'sealion.tif';
message = 'Copyright HBKU';  
strategy = 'sequential';     % 'random' can also be done
replicas = 1;                
seed = 12345;                
verbose = false;

fprintf('Opening image: %s\n', img_file);
original_Img = imread(img_file);

% Setup test range
bpp_values = 1:8;            % how many LSBs we’re embedding into
psnrResults = zeros(size(bpp_values));  % pre allocate PSNR output

% running test
for i = 1:length(bpp_values)
    bitsPerPixel = bpp_values(i);
    
    try
        % we try embedding with current LSB count
        [stegoImg, embedInfo] = inject(original_Img, message, strategy, replicas, bitsPerPixel, seed, verbose);
        
        % we measure distortion
        psnrResults(i) = mypsnr(original_Img, stegoImg);
        
    catch err
        % safety check if overflowed capacity
        fprintf('Oops at %d bpp: %s\n', bitsPerPixel, err.message);
        psnrResults(i) = NaN;
    end
end

% Show Results
disp('Bits per pixel vs PSNR (dB):');
resultsTable = table(bpp_values', psnrResults', 'VariableNames', {'BitsPerPixel','PSNR'});
disp(resultsTable);

% Plotting
figure;
plot(bpp_values, psnrResults, '-o', 'LineWidth', 2);
grid on;
xlabel('number of LSBs used', 'FontSize', 12);
ylabel('PSNR (dB)', 'FontSize', 12);
title('how PSNR changes with more LSBs used', 'FontSize', 14);

% Save to file
saveas(gcf, 'psnr_vs_bpp.png');
fprintf('Plot saved as psnr_vs_bpp.png\n');
