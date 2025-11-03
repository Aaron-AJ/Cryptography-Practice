%% Visible Watermarking System
clear all; close all; clc;


original_img = imread('baboon.png');  % Reads the original image file ('baboon.png') into a matrix.
watermark_img = imread('DIP Icon.jpg');  % Reads the watermark image file ('DIP Icon.jpg') into a matrix.

% Convert images to grayscale if they are RGB
if size(original_img, 3) == 3
    original_img = rgb2gray(original_img);
end

if size(watermark_img, 3) == 3
    watermark_img = rgb2gray(watermark_img);
end

% Resize the watermark to fit into the corner of the original image
[wm_rows, wm_cols, ~] = size(watermark_img);  
% The 'size' function retrieves the dimensions of the watermark image: 
% wm_rows = number of rows (height), wm_cols = number of columns (width), 
% and '~' ignores the number of color channels.

watermark_img = imresize(watermark_img, [wm_rows wm_cols]);  
% The 'imresize' function resizes the watermark image to the specified dimensions.
% Here, it is resized back to its original dimensions, preparing it for blending.

%% Part 1: Visible Watermarking

% Define opacity levels for the watermark blending
opacity_levels = [0.2, 0.4, 0.6, 0.8];  
% This array contains the opacity values used to control the transparency of the watermark.
% An opacity of 0.2 means 20% watermark visibility, while 0.8 means 80% visibility.

visible_images = cell(1, length(opacity_levels));  
% Creates a cell array to store the watermarked images.
% The cell array size is equal to the number of opacity levels defined above.

% Generate visible watermark images for each opacity level
for i = 1:length(opacity_levels)  
    % 'for' loop iterates over each opacity level in the array.
    
    overlay = double(original_img);  
    % Converts the original image from uint8 to double precision to allow mathematical operations.
    % This ensures accurate calculations for blending with the watermark image.
    
    % Blend the watermark into the original image based on the current opacity level
    overlay(1:wm_rows, 1:wm_cols, :) = overlay(1:wm_rows, 1:wm_cols, :) * (1 - opacity_levels(i)) + ...
                                       double(watermark_img) * opacity_levels(i);  
    % The blending formula:
    % (1 - opacity) * Original Image + opacity * Watermark Image
    % This operation is applied only to the top-left corner of the original image where the
    % watermark is to be placed, using the dimensions of the watermark image (wm_rows, wm_cols).

    visible_images{i} = uint8(overlay);  
    % Converts the blended image back to uint8 format, which is suitable for image display.
    % The resulting watermarked image is stored in the cell array 'visible_images'.
end

% Display the original image and all watermarked images with varying opacity levels
figure;  % Creates a new figure window to display the images.

subplot(2, 3, 1), imshow(original_img), title('Original Image');  
% 'subplot' divides the figure window into a 2x3 grid (2 rows, 3 columns).
% The first slot (2,3,1) is used to display the original image.
% 'imshow' is used to display the image, and 'title' adds a title above the image.

for i = 1:length(visible_images)  
    % Loop through the array of watermarked images to display each one.
    
    subplot(2, 3, i+1), imshow(visible_images{i}), title(['Opacity ', num2str(opacity_levels(i))]);  
    % 'i+1' ensures each watermarked image is displayed in the next slot of the subplot grid.
    % 'num2str(opacity_levels(i))' converts the opacity value to a string for display in the title.
end
