# IMU Gesture Recognition Assignment Guide (Step-by-Step)

This repository is prepared so you can finish the assignment without owning
the microcontroller right now. You already have recorded IMU data files, and
the MATLAB scripts in this project can train and evaluate a model from them.

Follow the steps below in order. Do not skip steps.

## 1. What this project does

You are building a small AI pipeline that:

1. Reads IMU recordings (`acc_data`, `gyro_data`, `timestamps`, `Label`).
2. Converts all recordings into one clean dataset.
3. Trains a compact classifier.
4. Evaluates accuracy on train/validation/test data.
5. Prepares the structure for Simulink and Embedded Coder export.

## 2. Before you start (one-time setup)

Install and verify:

1. MATLAB
2. Simulink
3. Signal Processing Toolbox
4. Statistics and Machine Learning Toolbox
5. Simulink Coder
6. Embedded Coder (recommended for final assignment evidence)

In MATLAB Command Window, run:

```matlab
ver
```

Check that the toolboxes above are listed.

## 3. Open the project correctly

1. Start MATLAB.
2. In MATLAB, set Current Folder to:
   `C:\Users\ACER\Documents\homework`
3. Add this repository to MATLAB path:

```matlab
addpath(genpath(pwd));
```

## 4. Check your data files exist

Your key folder should contain files such as:

- `data/raw/data_collection/data_new_alph_prob1/Person1_A.mat`
- `data/raw/data_collection/data_new_alph_prob1/Person1_B.mat`
- ...

Quick check in MATLAB:

```matlab
dir("data/raw/data_collection/data_new_alph_prob1/*.mat")
```

If the list is empty, fix the folder location before continuing.

## 5. Run preprocessing

Run:

```matlab
config = preprocess_data;
```

What this creates:

1. `data/processed/imu_gesture_sequences.mat`
2. `data/metadata/dataset_summary.mat`
3. `data/metadata/splits.mat`

Inspect class counts:

```matlab
config.classSummary
```

If any class count is `0`, data is incomplete.

## 6. Train the model

Run:

```matlab
modelInfo = train_classifier;
```

Expected file:

- `matlab/generated/gesture_classifier.mat`

Inspect:

```matlab
modelInfo
```

## 7. Evaluate model quality

Run:

```matlab
rTrain = evaluate_model("Split","train");
rVal   = evaluate_model("Split","val");
rTest  = evaluate_model("Split","test");
```

You need these in your report:

1. Train accuracy (`rTrain.accuracy`)
2. Validation accuracy (`rVal.accuracy`)
3. Test accuracy (`rTest.accuracy`)
4. Confusion matrix (`rTest.confusionMatrix`)

## 8. Run tests (proof your code works)

Run:

```matlab
results = runtests("tests/matlab_tests.m");
table(results)
```

All tests should pass.

## 9. Build Simulink model evidence

You must create/open:

- `matlab/simulink/imu_gesture.slx`

Recommended subsystem order:

1. Sensor input
2. Preprocess
3. Feature extraction
4. Classifier
5. Output label

Use `matlab/simulink/blocks/gesture_classifier_block.m` as the classifier
function block template.

Take screenshots for your submission:

1. Full Simulink model
2. Model Configuration Parameters
3. Simulation output with predicted labels

## 10. (Optional but strong) code generation evidence

In Simulink:

1. Open Model Settings.
2. Set System target file to `ert.tlc`.
3. Build the model.

Save generated artifacts/report under:

- `matlab/generated/code/`
- `matlab/generated/reports/`

## 11. What to include in final submission

Minimum package:

1. Code in this repository.
2. Your dataset source description (`docs/data_sources.md`).
3. Accuracy numbers and confusion matrix (`docs/experiments/` notes).
4. Simulink screenshots.
5. Short explanation of how this maps to AtomS3 deployment.

## 12. Fast troubleshooting

If `preprocess_data` fails:

1. Open one MAT file and confirm it has:
   `acc_data`, `gyro_data`, `timestamps`, `Label`.
2. Confirm sample lengths match inside each file.

If `train_classifier` fails:

1. Re-run `preprocess_data`.
2. Confirm `data/metadata/splits.mat` exists.

If `evaluate_model` gives low accuracy:

1. Collect more samples per class.
2. Keep recording style consistent.
3. Add more participants.

## 13. One-command run order (copy this)

```matlab
addpath(genpath(pwd));
config = preprocess_data;
modelInfo = train_classifier;
rTrain = evaluate_model("Split","train");
rVal = evaluate_model("Split","val");
rTest = evaluate_model("Split","test");
results = runtests("tests/matlab_tests.m");
```

If these commands work and your results are documented, your code-writing part
is complete for submission.
