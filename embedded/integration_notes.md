## Embedded Integration Notes (AtomS3 / ESP32)

1. **Target**: ESP32-S3 @ 240 MHz with built-in IMU (M5Stack AtomS3). Use ESP-IDF 5.x toolchain.
2. **Simulink Settings**:
   - System target file: `ert.tlc`.
   - Solver: Fixed-step, discrete, sample time = IMU sampling period (e.g., 0.01 s).
   - Enable Embedded Coder optimizations: optimized data access, remove root I/O.
3. **Hardware Abstraction**:
   - Implement I²C driver (SCCB) under `embedded/atom_s3_stub/imu_driver.c` with functions:
     - `imu_init()`
     - `imu_read(float *ax, float *ay, float *az, float *gx, float *gy, float *gz)`
   - Provide circular buffer feeding Simulink-generated `step()` function.
4. **Deployment Flow**:
   1. Run `preprocess_data -> train_classifier -> evaluate_model`.
   2. Configure `imu_gesture.slx` to use MATLAB Function block referencing exported weights.
   3. Use Simulink Coder to generate into `matlab/generated/code/`.
   4. Add the generated `.c/.h` to an ESP-IDF component; link with stub or real IMU driver.
   5. Use UART/BLE to stream predictions (simple `printf` or custom packet).
5. **Without Hardware**:
   - Use `embedded/atom_s3_stub/main_stub.c` to replay dataset samples into the generated `step()` function. This acts as a SIL test harness.
   - Log predictions to file for comparison against MATLAB results.

Document any hardware-specific quirks encountered once access to AtomS3 is available.
