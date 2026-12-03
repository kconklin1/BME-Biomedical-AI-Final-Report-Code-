clc;
clearvars;
close all;

%% 1. DEFINE FOLDER PATHS

processedFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Processed Image Files";

featureFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables";

groundTruthFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Ground Truth";


%% 2. LOAD TRAINED MODEL

load(fullfile("\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\MATLAB\TrainedVesselSegmentationModel.mat"));


%% 3. SELECT TESTING IMAGE

% Specify which testing image to evaluate
imageID = 13;  % Change to an image ID from your testing set

% Read corresponding feature table
featureName = sprintf('Image%d_Features.xlsx', imageID);
featureTable = readtable(fullfile(featureFolder, featureName));


%% 4. PREPARE PREDICTOR DATA

predictorNames = {'PixelIntensity', ...
                  'LocalMean3', 'LocalMean5', 'LocalMean7', ...
                  'LocalStd3', 'LocalStd5', 'LocalStd7', ...
                  'GradientMagnitude', ...
                  'SharpenedIntensity', 'SmoothedIntensity'};

predictorTable = featureTable(:, predictorNames);


%% 5. GENERATE PIXEL PREDICTIONS

% Apply trained model to each pixel
predictedLabels = trainedModel.predictFcn(predictorTable);

% Convert predictions into a binary vessel mask
predictedMask = double(predictedLabels);


%% 6. READ ORIGINAL IMAGE

imageName = sprintf('Image %d Adjusted.jpg', imageID);
originalImage = imread(fullfile(processedFolder, imageName));

% Convert original image to grayscale if necessary
if size(originalImage, 3) == 3
    originalImage = rgb2gray(originalImage);
end

% Obtain original image dimensions
imageDimensions = size(originalImage);


%% 7. READ GROUND TRUTH IMAGE

groundTruthName = sprintf('Image %d Segmentation.png', imageID);

groundTruthImage = imread(fullfile(groundTruthFolder, groundTruthName));

% Convert ground truth to grayscale if necessary
if size(groundTruthImage, 3) == 3
    groundTruthImage = rgb2gray(groundTruthImage);
end

% Convert ground truth into binary mask
groundTruthMask = imbinarize(groundTruthImage);


%% 8. RECONSTRUCT PREDICTED MASK

% Verify prediction count matches original image pixel count
assert(numel(predictedMask) == numel(originalImage), ...
    'Number of predictions does not match original image dimensions.');

% Verify ground truth dimensions match original image
assert(isequal(size(groundTruthMask), imageDimensions), ...
    'Ground truth dimensions do not match original image.');

% Reshape predictions into original image dimensions
predictedMask = reshape(predictedMask, imageDimensions);


%% 9. DISPLAY SEGMENTATION RESULTS

figure('Name', sprintf('Image %d Vessel Segmentation', imageID));

tiledlayout(2,2, 'TileSpacing', 'compact');

% Original image
nexttile;
imshow(originalImage, []);
title('Original Image');

% Ground truth
nexttile;
imshow(groundTruthMask);
title('Ground Truth');

% Predicted binary mask
nexttile;
imshow(predictedMask);
title('Predicted Vessel Mask');

% Original image with predicted boundaries
nexttile;
imshow(originalImage, []);
hold on;
visboundaries(predictedMask, 'Color', 'r', 'LineWidth', 0.5);
title('Predicted Vessel Boundaries');

