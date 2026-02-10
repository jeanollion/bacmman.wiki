# Ubuntu 22.04 (also works on 24.04 using ubuntu 22.04 versions):
- first install nvidia-driver from `Software & Updates` 
  - choose a Nvidia driver
  - Check that the command `nvidia-smi` displays the GPU. 
- Install CUDA 12.3
  - `wget https://developer.download.nvidia.com/compute/cuda/12.3.0/local_installers/cuda_12.3.0_545.23.06_linux.run` 
  - `sudo sh cuda_12.3.0_545.23.06_linux.run --toolkit --silent --override`
  - export PATH=/usr/local/cuda/bin:$PATH
  - export LD_LIBRARY_PATH=/usr/local/cuda/lib64:$LD_LIBRARY_PATH
- Install cudnn
  - Download [cudnn 8.9.7 for cuda 12.x](https://developer.nvidia.com/rdp/cudnn-archive).
  - sudo dpkg -i cudnn-local-repo-ubuntu2204-8.9.7.29_1.0-1_amd64.deb
  - sudo cp /var/cudnn-local-repo-*/cudnn-local-*-keyring.gpg /usr/share/keyrings/
  - sudo apt-get update
  - sudo apt-get install libcudnn8 libcudnn8-dev

# Windows
- Install [Cuda 12.3](https://developer.nvidia.com/cuda-12.3.0-download-archive). 
- Install cudnn
  - Download and unzip [cudnn 8.9.7 for cuda 12.x](https://developer.nvidia.com/rdp/cudnn-archive).
  - Find CUDA installation folder, for instance: C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.3\
  - Copy respective files from cuDNN to CUDA installation folder. From bin to bin, include to include, lib/x64 to lib/x64
