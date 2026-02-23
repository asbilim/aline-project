% PREPROCESS_DATA.M
% Ingests raw MAT files recorded with the AtomS3 and exports a consolidated
% dataset for training + simulation. Each input file is expected to contain:
%   - acc_data: [N x 3] double, linear acceleration (g)
%   - gyro_data: [N x 3] double, angular rates (deg/s or rad/s)
%   - timestamps: [N x 1] double, seconds
%   - Label: char/string gesture identifier
%
% Usage:
%   config = preprocess_data();
%   config = preprocess_data(struct('DatasetDir',"custom/path"));

function config = preprocess_data(options)
    % User-facing options:
    % - DatasetDir: where raw MAT recordings live.
    % - ValidationRatio/TestRatio: random split proportions.
    arguments
        options.DatasetDir string = ""
        options.ValidationRatio double {mustBeNonnegative} = 0.2
        options.TestRatio double {mustBeNonnegative} = 0.2
    end

    % Resolve repository folders from this script location.
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
    rawDir = fullfile(projectRoot, 'data', 'raw');
    processedDir = fullfile(projectRoot, 'data', 'processed');
    metadataDir = fullfile(projectRoot, 'data', 'metadata');

    if ~isfolder(processedDir), mkdir(processedDir); end
    if ~isfolder(metadataDir), mkdir(metadataDir); end

    if options.DatasetDir ~= ""
        datasetRoot = options.DatasetDir;
    else
        datasetRoot = fullfile(rawDir, 'data_collection');
    end

    % Recursively collect every MAT file in the dataset folder.
    matFiles = dir(fullfile(datasetRoot, '**', '*.mat'));
    matFiles = matFiles(~[matFiles.isdir]);
    if isempty(matFiles)
        error('preprocess_data:noFiles', ...
            'No MAT files found under %s. Add recordings before preprocessing.', datasetRoot);
    end

    accSequences = {};
    gyroSequences = {};
    timeSequences = {};
    labels = strings(0, 1);
    participants = strings(0, 1);
    sourceFiles = strings(0, 1);
    sampleCounts = [];
    durations = [];
    sampleRates = [];

    requiredFields = {'acc_data', 'gyro_data', 'timestamps', 'Label'};

    % Parse each recording file and append it to in-memory arrays.
    for k = 1:numel(matFiles)
        filePath = fullfile(matFiles(k).folder, matFiles(k).name);
        dataStruct = load(filePath);

        if any(~isfield(dataStruct, requiredFields))
            warning('preprocess_data:missingField', ...
                'Skipping %s because it does not contain all required fields.', filePath);
            continue;
        end

        acc = double(dataStruct.acc_data);
        gyro = double(dataStruct.gyro_data);
        ts = double(dataStruct.timestamps(:));

        % Some files may be transposed; normalize to [N x 3].
        acc = enforceThreeColumns(acc);
        gyro = enforceThreeColumns(gyro);

        % All channels must describe the same number of samples.
        if size(acc, 1) ~= size(gyro, 1) || size(acc, 1) ~= numel(ts)
            warning('preprocess_data:lengthMismatch', ...
                'Skipping %s because acc/gyro/timestamp lengths differ.', filePath);
            continue;
        end

        label = string(dataStruct.Label);
        if strlength(label) == 0
            label = "UNKNOWN";
        end

        accSequences{end+1, 1} = acc; %#ok<AGROW>
        gyroSequences{end+1, 1} = gyro; %#ok<AGROW>
        timeSequences{end+1, 1} = ts; %#ok<AGROW>
        labels(end+1, 1) = label; %#ok<AGROW>
        sourceFiles(end+1, 1) = string(relativePath(projectRoot, filePath)); %#ok<AGROW>
        participants(end+1, 1) = extractParticipant(matFiles(k).name); %#ok<AGROW>
        sampleCounts(end+1, 1) = size(acc, 1); %#ok<AGROW>
        durations(end+1, 1) = durationFromTimestamps(ts); %#ok<AGROW>
        sampleRates(end+1, 1) = estimateSampleRate(ts); %#ok<AGROW>
    end

    if isempty(accSequences)
        error('preprocess_data:noValidSequences', ...
            'All files were skipped. Ensure MAT files contain the required fields.');
    end

    % Persist processed sequences in one MAT file for downstream scripts.
    labelsCat = categorical(labels);
    processedDataFile = fullfile(processedDir, 'imu_gesture_sequences.mat');
    save(processedDataFile, 'accSequences', 'gyroSequences', 'timeSequences', ...
        'labelsCat', 'participants', 'sourceFiles', 'sampleCounts', 'durations', 'sampleRates');

    % Summary metadata
    classNames = categories(labelsCat);
    classCounts = countcats(labelsCat);
    summaryTable = table(classNames, classCounts, ...
        'VariableNames', {'Label', 'Count'});
    save(fullfile(metadataDir, 'dataset_summary.mat'), 'summaryTable');

    % Generate deterministic random train/val/test splits.
    numSamples = numel(labelsCat);
    valCount = floor(numSamples * options.ValidationRatio);
    testCount = floor(numSamples * options.TestRatio);
    trainCount = max(numSamples - valCount - testCount, 1);

    rng(42);
    shuffled = randperm(numSamples);
    trainIdx = sort(shuffled(1:trainCount));
    valIdx = sort(shuffled(trainCount + (1:valCount)));
    testIdx = sort(shuffled(trainCount + valCount + (1:testCount)));

    splits = struct('train', trainIdx, 'val', valIdx, 'test', testIdx);
    save(fullfile(metadataDir, 'splits.mat'), 'splits');

    config = struct( ...
        'rawDir', rawDir, ...
        'datasetRoot', datasetRoot, ...
        'processedDataFile', processedDataFile, ...
        'metadataDir', metadataDir, ...
        'numSamples', numSamples, ...
        'classSummary', summaryTable);
end

function arr = enforceThreeColumns(arr)
    % Helper that guarantees IMU matrices are [N x 3].
    if isempty(arr)
        arr = zeros(0, 3);
        return;
    end
    if size(arr, 2) == 3
        return;
    elseif size(arr, 1) == 3 && size(arr, 2) ~= 3
        arr = arr.';
    else
        error('preprocess_data:badShape', ...
            'IMU array must have 3 columns, but size was %s.', mat2str(size(arr)));
    end
end

function participant = extractParticipant(filename)
    % Extract participant id from names such as Person1_A.mat.
    tokens = regexp(filename, 'Person(\w+)_', 'tokens');
    if isempty(tokens)
        participant = "unknown";
    else
        participant = string(tokens{1}{1});
    end
end

function rel = relativePath(rootPath, absPath)
    % Store relative paths to keep metadata portable.
    rel = erase(string(absPath), string(rootPath) + filesep);
end

function d = durationFromTimestamps(ts)
    % Return sequence duration in seconds.
    if numel(ts) < 2
        d = 0;
    else
        d = ts(end) - ts(1);
    end
end

function sr = estimateSampleRate(ts)
    % Estimate average sample rate from timestamp differences.
    if numel(ts) < 2
        sr = NaN;
    else
        diffs = diff(ts);
        sr = 1 ./ mean(diffs);
    end
end
