% Load the Cameraman grayscale image
I = im2double(imread('cameraman.tif'));

% Define kernels (Edge detection and Blurring)
edge_kernel = [-1 -1 -1; 0 0 0; 1 1 1];
blur_kernel = [1/9 1/9 1/9; 1/9 1/9 1/9; 1/9 1/9 1/9];

% Perform Correlation
correlated_edge = imfilter(I, edge_kernel, 'corr');
correlated_blur = imfilter(I, blur_kernel, 'corr');

% Perform Convolution
convolved_edge = imfilter(I, edge_kernel, 'conv');
convolved_blur = imfilter(I, blur_kernel, 'conv');

% Normalise the results to [0, 1] for display (because it prints out as
% black and white)
correlated_edge = mat2gray(correlated_edge);
correlated_blur = mat2gray(correlated_blur);
convolved_edge = mat2gray(convolved_edge);
convolved_blur = mat2gray(convolved_blur);

% Display the original, correlated, and convolved images
figure;
subplot(2,3,1), imshow(I, []), title('Original Image');
subplot(2,3,2), imshow(correlated_edge), title('Correlated (Edge Detection)');
subplot(2,3,3), imshow(correlated_blur), title('Correlated (Blurring)');
subplot(2,3,5), imshow(convolved_edge), title('Convolved (Edge Detection)');
subplot(2,3,6), imshow(convolved_blur), title('Convolved (Blurring)');