from mat4py import loadmat
import numpy as np
import pathlib

path = pathlib.Path('data/raw/data_collection/data_new_alph_prob1/Person1_A.mat')
data = loadmat(path.as_posix())
for key in ['acc_data','gyro_data','timestamps']:
    arr = np.array(data[key])
    print(key, arr.shape, arr.dtype)
print('Label', data['Label'])
