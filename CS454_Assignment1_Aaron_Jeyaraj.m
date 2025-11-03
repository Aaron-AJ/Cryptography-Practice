% Aaron Alymann Jeyaraj
% Assignment 1 CSC454

%% 1.[2 Points] Write a Python or MATLAB code to load the color image 'Room_gray.png.'

GrayRoomOriginal = imread('Room_gray.png');


%% 2.[1 Point] Display the loaded image.


figure;
imshow(GrayRoomOriginal);
title('Original Gray Room Image');



%% 3.[2 Points] Generate and display the histogram of the grayscale image.

figure;
imhist(GrayRoomOriginal);
title('Histogram of Gray Room Image');



%% 4.[5 Points] Apply the Contrast Stretching Technique to enhance the contrast of the image,
%and display the output image along with its histogram.

%Source for stretchlim() function https://www.mathworks.com/help/images/ref/stretchlim.html

%Using stretchlim() to calculate the ranges for the Gray Room Image max intensity and min intensity and
%using it as input in imadjust() function

GrayRoomContrastStretch = imadjust(GrayRoomOriginal, stretchlim(GrayRoomOriginal), []);

figure;
imshow(GrayRoomContrastStretch);
title('Contrast-Stretched Image');

figure;
imhist(GrayRoomContrastStretch);
title('Histogram of Contrast-Stretched Image');



%% 5.[5 Points] Perform histogram equalization on the grayscale image and display both the
%histogram-equalized image and its histogram with the function histeq().

GrayRoomHistogramEqualisation= histeq(GrayRoomOriginal);

figure;
imshow(GrayRoomHistogramEqualisation);
title('Histogram Equalised Image');

figure;
imhist(GrayRoomHistogramEqualisation);
title('Histogram of Equalised Image');



%% 6.[1 Point] Compare the contrast-stretched image with the histogram-equalized image. Are
%they similar?

% Manual Comparison
figure;
subplot(1,2,1);
imshow(GrayRoomContrastStretch);
title('Contrast-Stretched');

subplot(1,2,2);
imshow(GrayRoomHistogramEqualisation);
title('Histogram-Equalized');

%As for the difference between the two, histogram equalised is darker and
%provides more detail for some items in the picture, but it also makes some
%already dark things harder to see



%% 7.[2 Points] Check for any false contouring in the image. If present, indicate the location in
%the image.

%In the top left corner of the room, there are clear spots of visible
%artificial looking contours where there should be a smooth gradient or
%transition of intensity values




%% 8. [2 Points] Calculate the negative of the image and display the result.

%Was going to do 255 - GrayRoomOriginal, but i found a function for it
%Source: https://www.geeksforgeeks.org/image-complement-in-matlab/

GrayRoomNegative = imcomplement(GrayRoomOriginal);

figure;
imshow(GrayRoomNegative);
title('Negative of Gray Room Image');
