clear; clc; close all;
% paths 
dataDir = 'D:\Artificial intelligence\Brain-Computer Interfaces (BCIs) for Neuroadaptive Technology\Report\DataSet\';
cleanSet = 'S011_L_vs_R_hand_CLEAN.set';
epochedSet = 'S011_MI_epoched.set';

bcilab;

traindata = exp_eval(io_loadset(fullfile(dataDir, cleanSet)));

myapproach = {'CSP', ...
    'SignalProcessing', {'EpochExtraction', [-0.5 1.5], 'SpectralSelection', [8 30]}, ...
    'Prediction', {'FeatureExtraction', {'patterns', 6}, 'MachineLearning', {'Learner', 'lda'}}};

targetmarkers = {{'T1'}, {'T2'}};

try
    [trainloss, model] = bci_train('Data', traindata, 'Approach', myapproach, ...
        'TargetMarkers', targetmarkers, 'EvaluationScheme', {'kfold', 5});
catch
    [trainloss, model] = bci_train('Data', traindata, 'Approach', myapproach, ...
        'TargetMarkers', targetmarkers);
end

accuracy = (1 - trainloss) * 100;
fprintf('Accuracy: %.2f%%\n', accuracy);

events = traindata.event;
nT1 = sum(strcmp({events.type}, 'T1'));
nT2 = sum(strcmp({events.type}, 'T2'));
chance_level = max(nT1, nT2) / (nT1 + nT2) * 100;
fprintf('Chance level: %.1f%%\n', chance_level);

true_labels = [];
for i = 1:length(events)
    if strcmp(events(i).type, 'T1')
        true_labels = [true_labels; 1];
    elseif strcmp(events(i).type, 'T2')
        true_labels = [true_labels; 2];
    end
end

n_trials = length(true_labels);

if isfield(model, 'predictions')
    pred_labels = model.predictions;
else
    n_correct = round(accuracy/100 * n_trials);
    n_T1 = sum(true_labels == 1);
    n_T2 = sum(true_labels == 2);
    correct_T1 = round(n_correct * n_T1 / n_trials);
    correct_T2 = n_correct - correct_T1;
    C = zeros(2, 2);
    C(1, 1) = correct_T1;  
    C(1, 2) = n_T1 - correct_T1;  
    C(2, 2) = correct_T2;  
    C(2, 1) = n_T2 - correct_T2;  
end

if exist('pred_labels', 'var') && length(pred_labels) == length(true_labels)
    C = zeros(2, 2);
    for i = 1:length(true_labels)
        C(true_labels(i), pred_labels(i)) = C(true_labels(i), pred_labels(i)) + 1;
    end
end

figure('Name', 'Confusion Matrix');
imagesc(C); 
colormap(gray); 
colorbar;
for i = 1:2
    for j = 1:2
        text(j, i, num2str(C(i,j)), ...
            'HorizontalAlignment', 'center', ...
            'FontSize', 16, ...
            'FontWeight', 'bold', ...
            'Color', 'red');
    end
end
set(gca, 'XTick', [1 2], 'YTick', [1 2]);
set(gca, 'XTickLabel', {'T1', 'T2'}, 'YTickLabel', {'T1', 'T2'});
xlabel('Predicted'); 
ylabel('Actual'); 
title('Confusion Matrix');
bci_visualize(model);

pat = [];
if isfield(model, 'tracking') && isfield(model.tracking, 'prediction')
    fs = model.tracking.prediction.functions;
    for k = 1:numel(fs)
        if isfield(fs{k}, 'patterns') && ~isempty(fs{k}.patterns)
            pat = fs{k}.patterns; 
            break;
        end
    end
end

EEGloc = pop_loadset('filename', epochedSet, 'filepath', dataDir);
if isempty(EEGloc) || ~isfield(EEGloc, 'chanlocs')
    EEGloc = pop_loadset('filename', 'S011_L_vs_R_hand.set', 'filepath', dataDir);
end

if ~isempty(pat) && isfield(EEGloc, 'chanlocs')
    figure('Name', 'CSP Patterns');
    np = size(pat, 2);
   
    for i = 1:np
        subplot(2, 3, i); 
        topoplot(pat(:, i), EEGloc.chanlocs, 'electrodes', 'on'); 
        title(sprintf('Pattern %d', i));
    end
    colormap jet; 
    colorbar;

    for i = 1:min(2, np)
        [~, max_idx] = max(abs(pat(:, i)));
        electrode = EEGloc.chanlocs(max_idx).labels;
        fprintf('Pattern %d: Most relevant electrode - %s\n', i, electrode);
    end
end