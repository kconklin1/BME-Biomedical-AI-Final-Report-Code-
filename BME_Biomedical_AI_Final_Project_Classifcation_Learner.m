clc;
clearvars;
close all;

% Import master dataset
% Trainingtable = readtable("R:\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables\Training_Features.xlsx");
% TestingTable = readtable("R:\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\Feature Tables\Testing_Features.xlsx");
% % Open Classification Learner
% classificationLearner(Trainingtable, "GroundTruth");

load(fullfile("\\ad.ufl.edu\bme\Stabler-Lab\Kevin\Summaries and Plans\Classes\BME Biomedial AI\Final Project\Data\MATLAB\TrainedVesselSegmentationModel.mat"));

tree=trainedModel.ClassificationTree;

% 
% %% Reconstruct and visualize classification tree
% 
% % Extract tree structure
% children = tree.Children;
% nNodes = size(children,1);
% 
% % Create node labels
% nodeLabels = cell(nNodes,1);
% 
% for i = 1:nNodes
% 
%     % Check whether node is a leaf
%     if children(i,1) == 0
% 
%         nodeLabels{i} = sprintf('Class: %s', ...
%             tree.NodeClass{i});
% 
%     else
% 
%         % Decision node: feature and threshold
%         feature = tree.CutPredictor{i};
%         threshold = tree.CutPoint(i);
% 
%         nodeLabels{i} = sprintf('%s\n<= %.3f', ...
%             feature, threshold);
% 
%     end
% end
% 
% % Generate graph connections
% source = [];
% target = [];
% 
% for i = 1:nNodes
%     for j = 1:2
% 
%         if children(i,j) ~= 0
%             source(end+1) = i;
%             target(end+1) = children(i,j);
%         end
% 
%     end
% end
% 
% % Construct directed graph
% G = digraph(source, target);
% 
% % Plot in a standard MATLAB figure
% figure('Color','w','Position',[100 100 1800 1200]);
% 
% p = plot(G, ...
%     'Layout','layered', ...
%     'Direction','down', ...
%     'NodeLabel',nodeLabels);
% 
% p.NodeFontSize = 7;
% p.MarkerSize = 4;
% p.LineWidth = 0.8;
% 
% title('Vessel Segmentation Decision Tree');
% 
% axis off;
% 
% % Export figure
% exportgraphics(gcf, ...
%     'Vessel_Decision_Tree.png', ...
%     'Resolution',300);
% Number of nodes
numNodes = size(tree.Children,1);

% Number of leaf nodes
numLeaves = sum(tree.Children(:,1) == 0);

% Number of decision nodes
numDecisionNodes = numNodes - numLeaves;

% Tree depth
depth = zeros(numNodes,1);

for i = 1:numNodes
    if tree.Children(i,1) ~= 0
        depth(tree.Children(i,1)) = depth(i) + 1;
        depth(tree.Children(i,2)) = depth(i) + 1;
    end
end

maxDepth = max(depth);

fprintf('Total nodes: %d\n',numNodes);
fprintf('Decision nodes: %d\n',numDecisionNodes);
fprintf('Leaf nodes: %d\n',numLeaves);
fprintf('Maximum depth: %d\n',maxDepth);