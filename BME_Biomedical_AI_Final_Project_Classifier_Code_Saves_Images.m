
clc;
clearvars;
close all;

%% 1. DEFINE FOLDER PATHS

processedFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Processed Image Files";

featureFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables";

groundTruthFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Ground Truth";

% Output folder for predicted images
outputFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Predicted Images";

% Create output folder if it does not exist
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end


%% 2. LOAD TRAINED MODEL

load(fullfile("\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\MATLAB\TrainedVesselSegmentationModel.mat"));


%% 3. SELECT TESTING IMAGE

imageID = 13;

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

predictedLabels = trainedModel.predictFcn(predictorTable);

predictedMask = double(predictedLabels);


%% 6. READ ORIGINAL IMAGE

imageName = sprintf('Image %d Adjusted.jpg', imageID);
originalImage = imread(fullfile(processedFolder, imageName));

if size(originalImage, 3) == 3
    originalImage = rgb2gray(originalImage);
end

imageDimensions = size(originalImage);


%% 7. READ GROUND TRUTH IMAGE

groundTruthName = sprintf('Image %d Segmentation.png', imageID);

groundTruthImage = imread(fullfile(groundTruthFolder, groundTruthName));

if size(groundTruthImage, 3) == 3
    groundTruthImage = rgb2gray(groundTruthImage);
end

groundTruthMask = imbinarize(groundTruthImage);


%% 8. RECONSTRUCT PREDICTED MASK

assert(numel(predictedMask) == numel(originalImage), ...
    'Number of predictions does not match original image dimensions.');

assert(isequal(size(groundTruthMask), imageDimensions), ...
    'Ground truth dimensions do not match original image.');

predictedMask = reshape(predictedMask, imageDimensions);

% Ensure predicted mask is binary
predictedMask = logical(predictedMask);


%% 9. SAVE PREDICTED IMAGES INDIVIDUALLY

% A. Save predicted binary mask
maskName = sprintf('Image_%d_PredictedMask.png', imageID);

imwrite(predictedMask, fullfile(outputFolder, maskName));


% B. Generate and save predicted boundary image
boundaryName = sprintf('Image_%d_PredictedBoundary.png', imageID);

boundaryFigure = figure('Visible', 'off');

imshow(originalImage, []);
hold on;

visboundaries(predictedMask, 'Color', 'r', 'LineWidth', 0.5);

frame = getframe(gca);
boundaryImage = frame.cdata;

close(boundaryFigure);

imwrite(boundaryImage, fullfile(outputFolder, boundaryName));


%% 10. DISPLAY SEGMENTATION RESULTS

figure('Name', sprintf('Image %d Vessel Segmentation', imageID));

tiledlayout(2,2, 'TileSpacing', 'compact');

nexttile;
imshow(originalImage, []);
title('Original Image');

nexttile;
imshow(groundTruthMask);
title('Ground Truth');

nexttile;
imshow(predictedMask);
title('Predicted Vessel Mask');

nexttile;
imshow(originalImage, []);
hold on;
visboundaries(predictedMask, 'Color', 'r', 'LineWidth', 0.5);
title('Predicted Vessel Boundaries');


%% 11. CONFIRM SAVED FILES

fprintf('Saved predicted images for Image %d:\n', imageID);
fprintf('%s\n', maskName);
fprintf('%s\n', boundaryName);
