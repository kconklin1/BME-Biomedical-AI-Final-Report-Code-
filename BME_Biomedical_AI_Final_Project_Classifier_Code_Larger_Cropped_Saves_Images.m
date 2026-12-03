clc;
clearvars;
close all;

%% 1. DEFINE FILE PATHS

% Paste the pathway to the original image
imagePath = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Processed Image Files\Larger Cropped 1.jpg";

% Paste the pathway to the corresponding feature table
featurePath = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables\Cropped_Image_1_Features.xlsx";

% Output folder for predicted images
outputFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Predicted Images";

% Create output folder if it does not exist
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end


%% 2. LOAD TRAINED MODEL

load("\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\MATLAB\TrainedVesselSegmentationModel.mat");


%% 3. READ ORIGINAL IMAGE

originalImage = imread(imagePath);

% Convert to grayscale if necessary
if size(originalImage, 3) == 3
    originalImage = rgb2gray(originalImage);
end

% Obtain original image dimensions
imageDimensions = size(originalImage);


%% 4. READ FEATURE TABLE

featureTable = readtable(featurePath);


%% 5. PREPARE PREDICTOR DATA

predictorNames = {'PixelIntensity', ...
                  'LocalMean3', 'LocalMean5', 'LocalMean7', ...
                  'LocalStd3', 'LocalStd5', 'LocalStd7', ...
                  'GradientMagnitude', ...
                  'SharpenedIntensity', 'SmoothedIntensity'};

predictorTable = featureTable(:, predictorNames);


%% 6. GENERATE PIXEL PREDICTIONS

predictedLabels = trainedModel.predictFcn(predictorTable);

predictedMask = double(predictedLabels);


%% 7. RECONSTRUCT PREDICTED MASK

% Verify prediction count matches original image pixel count
assert(numel(predictedMask) == numel(originalImage), ...
    'Number of predictions does not match original image dimensions.');

% Reshape predictions into original image dimensions
predictedMask = reshape(predictedMask, imageDimensions);

% Convert to binary logical image
predictedMask = logical(predictedMask);


%% 8. GENERATE OUTPUT FILENAMES

% Extract original image filename without extension
[~, imageName, ~] = fileparts(imagePath);

% Generate output filenames
maskName = sprintf('%s_PredictedMask.png', imageName);

boundaryName = sprintf('%s_PredictedBoundary.png', imageName);


%% 9. SAVE PREDICTED MASK

imwrite(predictedMask, fullfile(outputFolder, maskName));


%% 10. GENERATE AND SAVE HIGH-RESOLUTION PREDICTED BOUNDARY IMAGE

% Convert original grayscale image to RGB
boundaryImage = repmat(im2uint8(originalImage), 1, 1, 3);

% Identify the perimeter of the predicted vessel mask
boundaryPixels = bwperim(predictedMask);

% Overlay yellow boundary (R=255, G=255, B=0)
boundaryImage(:,:,1) = max(boundaryImage(:,:,1), uint8(boundaryPixels)*255);
boundaryImage(:,:,2) = max(boundaryImage(:,:,2), uint8(boundaryPixels)*255);
boundaryImage(:,:,3) = boundaryImage(:,:,3) .* uint8(~boundaryPixels);

% Save boundary image at original image resolution
imwrite(boundaryImage, fullfile(outputFolder, boundaryName));


%% 11. DISPLAY SEGMENTATION RESULTS

figure('Name', sprintf('%s Vessel Segmentation', imageName));

tiledlayout(1,3, 'TileSpacing', 'compact');

nexttile;
imshow(originalImage, []);
title('Original Image');

nexttile;
imshow(predictedMask);
title('Predicted Vessel Mask');

nexttile;
imshow(boundaryImage);
title('Predicted Vessel Boundaries');


%% 12. CONFIRM SAVED FILES

fprintf('Predictions successfully saved:\n');
fprintf('%s\n', fullfile(outputFolder, maskName));
fprintf('%s\n', fullfile(outputFolder, boundaryName));