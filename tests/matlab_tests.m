classdef matlab_tests < matlab.unittest.TestCase
    % Basic unit-test placeholders for preprocessing and classifier scripts.

    methods (Test)
        function preprocessCreatesFile(t)
            config = preprocess_data();
            t.assertTrue(isfile(config.processedDataFile), ...
                'Processed dataset should exist after running preprocess_data.');
        end

        function trainingProducesModel(t)
            config = preprocess_data();
            modelInfo = train_classifier("ProcessedFile", config.processedDataFile);
            t.assertTrue(isfile(modelInfo.modelFile), ...
                'Model file missing after training.');
        end

        function evaluationRuns(t)
            config = preprocess_data();
            modelInfo = train_classifier("ProcessedFile", config.processedDataFile);
            results = evaluate_model("ProcessedFile", config.processedDataFile, ...
                                     "ModelFile", modelInfo.modelFile);
            t.assertGreaterThanOrEqual(results.accuracy, 0);
        end
    end
end
