I = rgb2gray(imread('C:\Users\aaron\OneDrive\Desktop\CS454\Lenna_(test_image).png')); 

%Original image
figure;
imshow(I);
title('Original Image');

%% Scaling Transformation
scale_factors = [0.5, 2];

% Apply scaling transformations
scaled_img1 = imresize(I, scale_factors(1)); 
scaled_img2 = imresize(I, scale_factors(2)); 

% Display scaled images
figure;
subplot(1,3,1), imshow(I), title('Original Image');
subplot(1,3,2), imshow(scaled_img1), title('Scaled by 0.5');
subplot(1,3,3), imshow(scaled_img2), title('Scaled by 2');

% Force display at true size ( because i think matlab resizes the image
% based on display box)
figure, imshow(scaled_img2);
truesize;  % This ensures the scaled image is shown in its true size
title('Scaled by 2 - True Size');

%% Rotation Transformation
angles = [45, 90, 180];

% Apply rotation transformations
rotated_img1 = imrotate(I, angles(1)); 
rotated_img2 = imrotate(I, angles(2));  
rotated_img3 = imrotate(I, angles(3));  

% Display rotated images
figure;
subplot(1,4,1), imshow(I), title('Original Image');
subplot(1,4,2), imshow(rotated_img1), title('Rotated 45°');
subplot(1,4,3), imshow(rotated_img2), title('Rotated 90°');
subplot(1,4,4), imshow(rotated_img3), title('Rotated 180°');

%% Shearing Transformation
% Horizontal Shear with factor 0.5
tform_h_05 = affine2d([1 0.5 0; 0 1 0; 0 0 1]); % Shear factor 0.5
sheared_h_img_05 = imwarp(I, tform_h_05); % Apply horizontal shear

% Horizontal Shear with factor 1
tform_h_1 = affine2d([1 1 0; 0 1 0; 0 0 1]); % Shear factor 1
sheared_h_img_1 = imwarp(I, tform_h_1); % Apply horizontal shear

% Vertical Shear with factor 0.5
tform_v_05 = affine2d([1 0 0; 0.5 1 0; 0 0 1]); % Shear factor 0.5
sheared_v_img_05 = imwarp(I, tform_v_05); % Apply vertical shear

% Vertical Shear with factor 1
tform_v_1 = affine2d([1 0 0; 1 1 0; 0 0 1]); % Shear factor 1
sheared_v_img_1 = imwarp(I, tform_v_1); % Apply vertical shear

% Display original and sheared images
figure;
subplot(2,3,1), imshow(I), title('Original Image');
subplot(2,3,2), imshow(sheared_h_img_05), title('Horizontal Shear 0.5');
subplot(2,3,3), imshow(sheared_h_img_1), title('Horizontal Shear 1');
subplot(2,3,5), imshow(sheared_v_img_05), title('Vertical Shear 0.5');
subplot(2,3,6), imshow(sheared_v_img_1), title('Vertical Shear 1');