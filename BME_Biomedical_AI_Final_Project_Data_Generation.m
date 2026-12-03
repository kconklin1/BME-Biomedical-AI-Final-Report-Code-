clc;
clearvars;
close all;

outputFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables";
img = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Processed Image Files\Larger Cropped 1.jpg";
img=imread(img);
img=rgb2gray(img);
figure
imshow(img);


% ground_truth="\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Ground Truth\Image 1 Segmentation.png";
% ground_truth=imread(ground_truth);
% ground_truth=rgb2gray(ground_truth);
% ground_truth=imbinarize(ground_truth);
% figure
% imshow(ground_truth);
% ground_truth=double(ground_truth);
% ground_truth=ground_truth(:);

%% FEATURE EXTRACTION - IMAGE 1

% 1. Pixel Intensity
% Extract original grayscale intensity of each pixel
pixelIntensity = (img(:));


% 2. Local Mean Intensity
% Calculate mean intensity using different neighborhood sizes
localMean3 = imboxfilt(img, [3 3]);
localMean5 = imboxfilt(img, [5 5]);
localMean7 = imboxfilt(img, [7 7]);

% Convert each feature into a column vector
localMean3 = localMean3(:);
localMean5 = localMean5(:);
localMean7 = localMean7(:);


% 3. Local Standard Deviation
% Calculate local intensity variation
localStd3 = stdfilt(img, true(3));
localStd5 = stdfilt(img, true(5));
localStd7 = stdfilt(img, true(7));

% Convert each feature into a column vector
localStd3 = localStd3(:);
localStd5 = localStd5(:);
localStd7 = localStd7(:);
% 4. Gradient Magnitude

% Calculate Sobel gradients in X and Y directions
[Gx, Gy] = imgradientxy(img, 'sobel');

% Calculate gradient magnitude
gradientMagnitude = sqrt(Gx.^2 + Gy.^2);

% Convert into a column vector
gradientMagnitude = gradientMagnitude(:);


% 5. Sharpened Image
% Enhance edges and fine structural details
sharpenedImg = imsharpen(img, ...
    'Radius', 1, ...
    'Amount', 0.8, ...
    'Threshold', 0);

% Convert into a column vector
sharpenedImg = sharpenedImg(:);


% 6. Smoothed Image
% Apply Gaussian smoothing
smoothedImg = imgaussfilt(img);

% Convert into a column vector
smoothedImg = smoothedImg(:);

%% ORGANIZE FEATURES INTO TABLE

% featureTable = table( ...
%     pixelIntensity, ...
%     localMean3, localMean5, localMean7, ...
%     localStd3, localStd5, localStd7, ...
%     gradientMagnitude, ...
%     sharpenedImg, ...
%     smoothedImg, ...
%     ground_truth, ...
%     'VariableNames', { ...
%     'PixelIntensity', ...
%     'LocalMean3', 'LocalMean5', 'LocalMean7', ...
%     'LocalStd3', 'LocalStd5', 'LocalStd7', ...
%     'GradientMagnitude', ...
%     'SharpenedIntensity', ...
%     'SmoothedIntensity', ...
%     'GroundTruth'});

featureTable = table( ...
    pixelIntensity, ...
    localMean3, localMean5, localMean7, ...
    localStd3, localStd5, localStd7, ...
    gradientMagnitude, ...
    sharpenedImg, ...
    smoothedImg, ...
    'VariableNames', { ...
    'PixelIntensity', ...
    'LocalMean3', 'LocalMean5', 'LocalMean7', ...
    'LocalStd3', 'LocalStd5', 'LocalStd7', ...
    'GradientMagnitude', ...
    'SharpenedIntensity', ...
    'SmoothedIntensity'});
%% EXPORT TO EXCEL

writetable(featureTable, fullfile(outputFolder,'Cropped_Image_1_Features.xlsx'));