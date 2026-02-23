## Simulink Model Guide

- **Model file**: `imu_gesture.slx` (create within this folder using Simulink). Recommended top-level subsystems:
  1. `SensorInput` – reads IMU data from MAT-file or workspace (replace with AtomS3 I²C in deployment).
  2. `Preprocess` – filtering, calibration, windowing.
  3. `FeatureExtractor` – statistical/FFT features or sliding window flattening.
  4. `Classifier` – Simulink Function block or MATLAB Function block using exported weights.
  5. `Output` – state machine / queue to transmit predictions.
- Store custom block implementations under `matlab/simulink/blocks/`.
- Generated code should target `matlab/generated/` via Simulink/Embedded Coder settings.
