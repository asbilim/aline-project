## Dataset Inventory

### 1. `data/raw/data_collection/data_new_alph_prob1`
- **Origin**: Custom recording using the M5Stack AtomS3 dev kit (ESP32-S3 + built-in IMU). Device link: [reichelt elektronik product page](https://share.google/BKE6Ant9LsY8N2bzZ).
- **Content**: One `.mat` file per character (`Person1_A.mat`, …, `Person1_Z.mat`). Each file stores:
  - `acc_data` – `N × 3` matrix (`ax ay az`) in g-units.
  - `gyro_data` – `N × 3` matrix (`gx gy gz`) in rad/s.
  - `timestamps` – `N × 1` vector (seconds).
  - `Label` – single-character string with the ground-truth gesture.
- **Notes**: Sample counts vary per recording (roughly 50–80 samples per gesture). Files currently cover one participant (`Person1`). Extend by adding additional folders for more people or recording sessions.

### 2. Future Sources
- Leave raw archives untouched. Mirror metadata (train/val/test splits, session notes) in `data/metadata/`.
- Any new dataset should adhere to the same structure: `.mat` file (MATLAB level-5) with accelerometer, gyroscope, timestamp, and `Label`.
