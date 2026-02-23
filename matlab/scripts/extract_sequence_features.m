function features = extract_sequence_features(accSequences, gyroSequences, timeSequences)
%EXTRACT_SEQUENCE_FEATURES Compute simple statistical features per gesture.
%
% Returns an [N x F] feature matrix where each row corresponds to one
% gesture recording.

    % Each input must contain the same number of recordings.
    numSamples = numel(accSequences);
    if numSamples ~= numel(gyroSequences) || numSamples ~= numel(timeSequences)
        error('extract_sequence_features:mismatchedInputs', ...
            'acc, gyro, and time cell arrays must be the same length.');
    end

    % Features:
    % 1-3  = mean acceleration (x,y,z)
    % 4-6  = std acceleration (x,y,z)
    % 7-9  = mean gyroscope (x,y,z)
    % 10-12= std gyroscope (x,y,z)
    % 13   = sequence duration
    % 14   = estimated sample rate
    featureCount = 6 * 2 + 2; % mean/std for acc+gyro plus duration & sample rate
    features = zeros(numSamples, featureCount);

    for i = 1:numSamples
        acc = accSequences{i};
        gyro = gyroSequences{i};
        ts = timeSequences{i};

        % Simple low-cost statistics that are friendly for embedded models.
        accMean = mean(acc, 1);
        accStd = std(acc, 0, 1);
        gyroMean = mean(gyro, 1);
        gyroStd = std(gyro, 0, 1);
        duration = ts(end) - ts(1);
        if numel(ts) > 1
            sampleRate = 1 / mean(diff(ts));
        else
            sampleRate = NaN;
        end

        features(i, :) = [accMean, accStd, gyroMean, gyroStd, duration, sampleRate];
    end
end
