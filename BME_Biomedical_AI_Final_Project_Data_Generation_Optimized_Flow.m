clc;
clearvars;
close all;

%% DEFINE FOLDER PATHS

processedFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Processed Image Files";

groundTruthFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Ground Truth";

outputFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables";

% Create output folder if it does not already exist
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

%% LOOP THROUGH ALL 20 IMAGES

for i = 1:20

    fprintf('Processing Image %d...\n', i);

    %% LOAD IMAGES

    % Load processed image
    imgPath = fullfile(processedFolder, ...
        sprintf('Image %d Adjusted.jpg', i));

    img = imread(imgPath);
    img = rgb2gray(img);

    % Load corresponding ground truth
    groundTruthPath = fullfile(groundTruthFolder, ...
        sprintf('Image %d Segmentation.png', i));

    ground_truth = imread(groundTruthPath);
    ground_truth = rgb2gray(ground_truth);
    ground_truth = imbinarize(ground_truth);

    % Convert ground truth to column vector
    ground_truth = double(ground_truth);
    ground_truth = ground_truth(:);

    %% FEATURE EXTRACTION

    % 1. Pixel Intensity
    pixelIntensity = img(:);

    % 2. Local Mean Intensity
    localMean3 = imboxfilt(img, [3 3]);
    localMean5 = imboxfilt(img, [5 5]);
    localMean7 = imboxfilt(img, [7 7]);

    localMean3 = localMean3(:);
    localMean5 = localMean5(:);
    localMean7 = localMean7(:);

    % 3. Local Standard Deviation
    localStd3 = stdfilt(img, true(3));
    localStd5 = stdfilt(img, true(5));
    localStd7 = stdfilt(img, true(7));

    localStd3 = localStd3(:);
    localStd5 = localStd5(:);
    localStd7 = localStd7(:);

    % 4. Gradient Magnitude
    [Gx, Gy] = imgradientxy(img, 'sobel');

    gradientMagnitude = sqrt(Gx.^2 + Gy.^2);
    gradientMagnitude = gradientMagnitude(:);

    % 5. Sharpened Image
    sharpenedImg = imsharpen(img, ...
        'Radius', 1, ...
        'Amount', 0.8, ...
        'Threshold', 0);

    sharpenedImg = sharpenedImg(:);

    % 6. Smoothed Image
    smoothedImg = imgaussfilt(img);
    smoothedImg = smoothedImg(:);

    %% IMAGE ID

    ImageID = repmat(i, numel(img), 1);

    %% ORGANIZE FEATURES INTO TABLE

    featureTable = table( ...
        ImageID, ...
        pixelIntensity, ...
        localMean3, localMean5, localMean7, ...
        localStd3, localStd5, localStd7, ...
        gradientMagnitude, ...
        sharpenedImg, ...
        smoothedImg, ...
        ground_truth, ...
        'VariableNames', { ...
        'ImageID', ...
        'PixelIntensity', ...
        'LocalMean3', 'LocalMean5', 'LocalMean7', ...
        'LocalStd3', 'LocalStd5', 'LocalStd7', ...
        'GradientMagnitude', ...
        'SharpenedIntensity', ...
        'SmoothedIntensity', ...
        'GroundTruth'});

    %% EXPORT TO EXCEL

    outputFile = fullfile(outputFolder, ...
        sprintf('Image%d_Features.xlsx', i));

    writetable(featureTable, outputFile);

    fprintf('Image %d completed and exported.\n', i);

end

fprintf('\nAll 20 images processed successfully!\n');
