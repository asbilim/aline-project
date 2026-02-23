% TRAIN_CLASSIFIER.M
% Loads processed IMU sequences, extracts statistical features, and trains a
% compact classifier (decision tree by default). Outputs a MAT file under
% matlab/generated/ containing the classifier and feature-scaling metadata.

function modelInfo = train_classifier(options)
    % Options:
    % - ProcessedFile: explicit path to preprocessed dataset.
    % - ModelType: decision_tree (default) or majority (baseline).
    arguments
        options.ProcessedFile string = ""
        options.ModelType string = "decision_tree"
    end

    % Resolve standard project locations.
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
    processedDefault = fullfile(projectRoot, 'data', 'processed', 'imu_gesture_sequences.mat');
    metadataDir = fullfile(projectRoot, 'data', 'metadata');

    dataFile = processedDefault;
    if options.ProcessedFile ~= ""
        dataFile = options.ProcessedFile;
    end

    if ~isfile(dataFile)
        error('train_classifier:dataMissing', ...
            'Processed dataset not found at %s. Run preprocess_data.m first.', dataFile);
    end

    data = load(dataFile);
    requiredVars = {'accSequences', 'gyroSequences', 'timeSequences', 'labelsCat'};
    if any(~isfield(data, requiredVars))
        error('train_classifier:invalidData', ...
            'Processed dataset missing required variables. Run preprocess_data.m again.');
    end

    features = extract_sequence_features(data.accSequences, data.gyroSequences, data.timeSequences);
    labels = data.labelsCat;

    % Apply z-score scaling and keep parameters for evaluation/inference.
    featureMu = mean(features, 1);
    featureSigma = std(features, 0, 1);
    featureSigma(featureSigma == 0) = 1;
    featuresNorm = (features - featureMu) ./ featureSigma;

    % Train only on the saved split, if available.
    splitsFile = fullfile(metadataDir, 'splits.mat');
    if isfile(splitsFile)
        splitStruct = load(splitsFile);
        trainIdx = splitStruct.splits.train;
        if isempty(trainIdx)
            trainIdx = 1:size(featuresNorm, 1);
        end
    else
        warning('train_classifier:noSplits', ...
            'Splits metadata missing; training on all samples.');
        trainIdx = 1:size(featuresNorm, 1);
    end

    trainX = featuresNorm(trainIdx, :);
    trainY = labels(trainIdx);

    % Compact models are easier to deploy on microcontrollers.
    modelType = lower(options.ModelType);
    switch modelType
        case 'decision_tree'
            classifier = fitctree(trainX, trainY, 'MinLeafSize', 2, 'Surrogate', 'off');
            classifier = compact(classifier);
        case 'majority'
            classifier = struct('type', 'majority', 'class', mode(trainY));
        otherwise
            error('train_classifier:unknownModel', 'Unsupported model type: %s', options.ModelType);
    end

    % Save everything required for later evaluation and Simulink usage.
    modelFile = fullfile(projectRoot, 'matlab', 'generated', 'gesture_classifier.mat');
    modelStruct = struct( ...
        'modelType', modelType, ...
        'classifier', classifier, ...
        'featureMu', featureMu, ...
        'featureSigma', featureSigma, ...
        'classNames', categories(labels));
    save(modelFile, 'modelStruct');

    modelInfo = struct( ...
        'modelType', modelType, ...
        'modelFile', modelFile, ...
        'featureDim', size(featuresNorm, 2), ...
        'numTrainSamples', numel(trainIdx));
end
