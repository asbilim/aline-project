% EVALUATE_MODEL.M
% Evaluates the trained classifier on a chosen split (train/val/test/all)
% using the processed dataset.

function results = evaluate_model(options)
    % Options:
    % - ProcessedFile: preprocessed dataset path.
    % - ModelFile: trained model path.
    % - Split: train / val / test / all.
    arguments
        options.ProcessedFile string = ""
        options.ModelFile string = ""
        options.Split string = "all"
    end

    % Resolve default file locations.
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
    defaultProcessed = fullfile(projectRoot, 'data', 'processed', 'imu_gesture_sequences.mat');
    defaultModel = fullfile(projectRoot, 'matlab', 'generated', 'gesture_classifier.mat');
    splitsFile = fullfile(projectRoot, 'data', 'metadata', 'splits.mat');

    processedFile = defaultProcessed;
    if options.ProcessedFile ~= ""
        processedFile = options.ProcessedFile;
    end
    modelFile = defaultModel;
    if options.ModelFile ~= ""
        modelFile = options.ModelFile;
    end

    data = load(processedFile, 'accSequences', 'gyroSequences', 'timeSequences', 'labelsCat');
    modelData = load(modelFile, 'modelStruct');

    % Rebuild features with exactly the same scaling used during training.
    features = extract_sequence_features(data.accSequences, data.gyroSequences, data.timeSequences);
    sigma = modelData.modelStruct.featureSigma;
    sigmaSafe = sigma;
    sigmaSafe(sigmaSafe == 0) = 1;
    featuresNorm = (features - modelData.modelStruct.featureMu) ./ sigmaSafe;
    featuresNorm(:, sigma == 0) = 0;

    if isfile(splitsFile)
        splitStruct = load(splitsFile);
        splitIdx = splitStruct.splits;
    else
        % Fallback: evaluate everything if split file is missing.
        splitIdx = struct('train', 1:numel(data.labelsCat), ...
                          'val', 1:numel(data.labelsCat), ...
                          'test', 1:numel(data.labelsCat));
    end

    switch lower(options.Split)
        case 'train'
            evalIdx = splitIdx.train;
        case 'val'
            evalIdx = splitIdx.val;
        case 'test'
            evalIdx = splitIdx.test;
        otherwise
            evalIdx = 1:numel(data.labelsCat);
    end

    evalIdx = evalIdx(evalIdx >= 1 & evalIdx <= numel(data.labelsCat));
    if isempty(evalIdx)
        error('evaluate_model:noIndices', 'Requested split has no samples.');
    end

    X = featuresNorm(evalIdx, :);
    Y = data.labelsCat(evalIdx);

    % Predict and compute standard classification metrics.
    predictions = run_classifier(modelData.modelStruct, X);
    accuracy = mean(predictions == Y);
    confMat = confusionmat(Y, predictions, 'Order', modelData.modelStruct.classNames);

    results = struct( ...
        'split', options.Split, ...
        'accuracy', accuracy, ...
        'confusionMatrix', confMat, ...
        'classNames', modelData.modelStruct.classNames);

    fprintf('Accuracy on %s split: %.2f%% (%d samples)\n', options.Split, accuracy * 100, numel(evalIdx));
end

function labels = run_classifier(modelStruct, X)
    % Dispatch by model type to keep this script extensible.
    switch modelStruct.modelType
        case 'decision_tree'
            labels = predict(modelStruct.classifier, X);
        case 'majority'
            labels = repmat(modelStruct.classifier.class, size(X, 1), 1);
        otherwise
            error('evaluate_model:unknownModelType', 'Unsupported model type: %s', modelStruct.modelType);
    end
end
