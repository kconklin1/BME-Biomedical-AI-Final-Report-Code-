
clc;
clearvars;
close all;

%% DEFINE FOLDER PATHS

inputFolder = "\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables";

trainingFile = fullfile(inputFolder, 'Training_Features.xlsx');
testingFile = fullfile(inputFolder, 'Testing_Features.xlsx');

%% RANDOMLY SPLIT IMAGES INTO TRAINING AND TESTING

% Set random number generator for reproducibility
rng(42);

% Randomly shuffle image IDs
imageIDs = randperm(20);

% Assign 75% to training and 25% to testing
trainingIDs = imageIDs(1:15);
testingIDs = imageIDs(16:20);

%% CREATE TRAINING AND TESTING DATASETS

trainingTable = table();
testingTable = table();

for i = 1:20

    % Identify and import individual dataset
    fileName = sprintf('Image%d_Features.xlsx', i);
    filePath = fullfile(inputFolder, fileName);

    featureTable = readtable(filePath);

    % Assign entire image dataset to appropriate group
    if ismember(i, trainingIDs)

        trainingTable = [trainingTable; featureTable];

    else

        testingTable = [testingTable; featureTable];

    end

    fprintf('Image %d processed.\n', i);

end

%% EXPORT TRAINING AND TESTING DATASETS

writetable(trainingTable, trainingFile);
writetable(testingTable, testingFile);

%% DISPLAY DATASET INFORMATION

fprintf('\nDATASET SUMMARY\n');

fprintf('Training observations: %d\n', height(trainingTable));
fprintf('Testing observations: %d\n', height(testingTable));

fprintf('\nTraining Image IDs: ');
disp(sort(trainingIDs));

fprintf('Testing Image IDs: ');
disp(sort(testingIDs));

fprintf('\nTraining and testing datasets successfully exported!\n');
