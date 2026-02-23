## Bachelor Thesis IMU Gesture Recognition – Requirements

### 1. Problem Statement
- **Goal**: Recognize dynamic hand or wrist gestures (e.g., circular motions, waving, air-writing strokes) using time-series data from a 6-axis IMU (linear acceleration + angular rate).
- **Delivery**: A Simulink model that processes IMU streams, performs inference with a compact AI model, and can be auto-generated to C/C++ for deployment on an ESP32-based AtomS3.
- **Constraint**: Workstation-only workflow (no physical hardware). Use prerecorded IMU logs or public datasets, then validate embedded readiness via code generation and SIL/PIL style tests.

### 2. Functional Requirements
1. **Data ingestion**: Import multi-axis accelerometer + gyroscope signals sampled at 50–200 Hz. Handle CSV/MAT logs, dataset metadata, and label files.
2. **Preprocessing**: Apply calibration, gravity removal, filtering, and segmentation into gesture windows. Support augmentation (time-warp, noise).
3. **Feature extraction / AI**: Evaluate at least one compact model (e.g., shallow neural network, decision tree, or SVM). Must be compatible with Simulink blocks and Embedded Coder.
4. **Simulation**: Demonstrate prediction accuracy inside Simulink using prerecorded signals. Provide plots/metrics covering train/val/test splits.
5. **Code generation**: Produce portable C/C++ with Simulink Coder. Document configuration for ESP32 (fixed-point, sample times, buffer sizes) and show host-side build results.
6. **Embedded interface plan**: Describe how generated code would connect to AtomS3 drivers (I²C IMU read, BLE/serial output), even if actual flashing is skipped.

### 3. Non-Functional Requirements
- **Reproducibility**: Scripts to regenerate processed datasets and train models.
- **Maintainability**: Modular Simulink subsystems (Sensor Interface, Preprocess, Feature, Classifier).
- **Performance**: End-to-end inference latency under 20 ms on a 240 MHz ESP32 (use timing estimates from generated code).
- **Documentation**: Record experiments, dataset provenance, and code generation logs in `docs/`.

### 4. Data Sources
- **Primary dataset**: `data/raw/data_collection/data_new_alph_prob1` – recordings from the M5Stack AtomS3 (ESP32-S3) wrist device, one MAT file per alphabet character. See `docs/data_sources.md` for the precise schema.
- **Supplementary options**: Public air-writing/gesture datasets (e.g., UCI “Hand Gesture IMU dataset”, SHREC air-writing) or smartphone IMU logs if more samples are required.
- **Metadata tracking**: Store label mappings, train/val/test splits, and session notes under `data/metadata/`.

### 5. Workflow Overview
1. Populate `data/raw/` with chosen dataset and run `matlab/scripts/preprocess_data.m` to create synchronized MAT files in `data/processed/`.
2. Use `matlab/scripts/train_classifier.m` to fit candidate models and export Simulink-compatible weights/parameters.
3. Configure `matlab/simulink/imu_gesture.slx` to load processed data for simulation (Signal From Workspace or Data Store blocks).
4. Validate accuracy with `matlab/scripts/evaluate_model.m` and log confusion matrices/plots to `docs/experiments/`.
5. Enable code generation (Simulink Coder + Embedded Coder) and place artifacts inside `matlab/generated/`.
6. Document embedded integration steps in `embedded/integration_notes.md` and use `embedded/atom_s3_stub/` to host stub drivers.

### 6. Pending Decisions / Open Questions
- Final gesture class list and dataset selection.
- Choice of AI model (tree vs. compact NN vs. template-free dynamic time warping).
- Fixed-point vs. floating-point deployment on ESP32.
- Communication interface for classification results (BLE, Wi-Fi, serial).

Document any answers or changes here as the project progresses.
