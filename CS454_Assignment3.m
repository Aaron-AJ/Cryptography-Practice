% Load images

peppers_image = imread('C:\Users\aaron\OneDrive\Desktop\CS454\Assignment 3\Images\peppers.png');
blurred_peppers_image = imread('C:\Users\aaron\OneDrive\Desktop\CS454\Assignment 3\Images\blurred_peppers.jpg');

% Convert only the peppers image to grayscale (blurred_peppers is already grayscale)

grayscale_peppers = rgb2gray(peppers_image);

%% Assignment 1: Gaussian Low-Pass Filter

cutoff_frequency_gaussian = 30; % Set cutoff frequency for Gaussian filter
[image_height, image_width] = size(grayscale_peppers);

% Create a grid for the frequency domain distance calculation
% u_grid and v_grid create a 2D grid for spatial frequencies along x and y axes, respectively.
% This setup helps in calculating the distance from the origin in the frequency domain.
% Negative indices allow centering of the low frequencies at the origin.

[u_grid, v_grid] = meshgrid(-floor(image_width/2):floor(image_width/2)-1, -floor(image_height/2):floor(image_height/2)-1);
distance = sqrt(u_grid.^2 + v_grid.^2);

% Generate Gaussian filter based on frequency distance
% The Gaussian filter formula uses the cutoff frequency to determine how quickly frequencies decay from the center.
% This smooth decay keeps only low frequencies, effectively blurring the image in the spatial domain.

gaussian_filter = exp(-(distance.^2) / (2 * (cutoff_frequency_gaussian^2))); % Create Gaussian filter

% Apply Gaussian filter in frequency domain

frequency_domain_peppers = fftshift(fft2(double(grayscale_peppers)));
filtered_gaussian_frequency = gaussian_filter .* frequency_domain_peppers;
output_gaussian_filter = real(ifft2(ifftshift(filtered_gaussian_frequency)));

% Display result

figure; imshow(mat2gray(output_gaussian_filter));
title('Gaussian Low-Pass Filtered Image');

%% Assignment 2: Butterworth High-Pass Filter

cutoff_frequency_butterworth = 30; % Set cutoff frequency for Butterworth filter
filter_order_butterworth = 3; % Set filter order


% The Butterworth high-pass filter formula below takes into account the filter's order.
% Higher order results in a sharper cutoff at the cutoff frequency.
% The formula here is inverted compared to a low-pass version, allowing high frequencies to pass.

butterworth_filter = 1 ./ (1 + (cutoff_frequency_butterworth ./ distance).^(2 * filter_order_butterworth)); % Create Butterworth high-pass filter

% Apply Butterworth filter in frequency domain

frequency_domain_peppers_butterworth = fftshift(fft2(double(grayscale_peppers)));
filtered_butterworth_frequency = butterworth_filter .* frequency_domain_peppers_butterworth;
output_butterworth_filter = real(ifft2(ifftshift(filtered_butterworth_frequency)));

% Display result

figure; imshow(mat2gray(output_butterworth_filter));
title('Butterworth High-Pass Filtered Image');

%% Assignment 3: Image Sharpening

% This section sharpens the blurred image by emphasizing high-frequency details.
% First, a high-pass filter (similar to the Butterworth filter) isolates high frequencies,
% then these details are added to the original image, effectively sharpening it.

D0_sharpen = 30;
high_pass_filter = 1 - exp(-(distance.^2) / (2 * (D0_sharpen^2))); % Create high-pass filter for sharpening

% Apply high-pass filter to the blurred image

frequency_domain_blurred = fftshift(fft2(double(blurred_peppers_image)));
high_freq_details = high_pass_filter .* frequency_domain_blurred;
details_spatial = real(ifft2(ifftshift(high_freq_details)));


% By adding back high-frequency details to the original image, we enhance edges and details,
% which results in a sharpened effect.

sharpened_image = double(blurred_peppers_image) + details_spatial;

% Display the result

figure; imshow(mat2gray(sharpened_image));
title('Sharpened Image');

%% Assignment 4: Frequency Domain Contrast Enhancement

% Compute the FFT of the blurred image

frequency_domain_blurred_peppers = fftshift(fft2(double(blurred_peppers_image)));


% Frequency emphasis filter enhances contrast by boosting certain frequencies.
% The parameters `alpha` and `beta` control how much low and high frequencies are boosted, respectively.
% A higher beta makes the image appear sharper and more detailed by emphasizing the edges.

alpha_emphasis = 0.5;  % Emphasis parameter
beta_emphasis = 1.5;   % Boosting factor
D0_emphasis = 30;      % Cutoff frequency
emphasis_filter = alpha_emphasis + beta_emphasis * (1 - exp(-(distance.^2)/(2*D0_emphasis^2)));

% Apply the emphasis filter in the frequency domain

boosted_frequency_domain = emphasis_filter .* frequency_domain_blurred_peppers;

% Convert back to the spatial domain

enhanced_image = real(ifft2(ifftshift(boosted_frequency_domain)));
enhanced_image = mat2gray(enhanced_image);  % Normalize to [0,1] range

contrast_stretched_image = imadjust(enhanced_image);
histogram_equalized_image = histeq(enhanced_image);

% Display results

figure; imshow(contrast_stretched_image); title('Contrast-Stretched Image');
figure; imshow(histogram_equalized_image); title('Histogram-Equalized Image');
