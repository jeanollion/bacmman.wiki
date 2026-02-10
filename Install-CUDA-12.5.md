# Ubuntu 22.04 (also works on 24.04 using ubuntu 22.04 versions):
- first install nvidia-driver from `Software & Updates` 
  - choose a Nvidia driver
  - Check that the command `nvidia-smi` displays the GPU. 
- Install Cuda 12.5
  - follow instruction to install [CUDA 12.5](https://developer.nvidia.com/cuda-12-5-0-download-archive) and choose the `runfile (local)` option.  
  - run `export PATH=/usr/local/cuda/bin:$PATH`
  - run `export LD_LIBRARY_PATH=/usr/local/cuda/lib64:$LD_LIBRARY_PATH`
- Install [cudnn 9.3 for cuda 12.x](https://developer.nvidia.com/cudnn-9-3-0-download-archive) and follow instruction for cuda 12 (last command is `sudo apt-get -y install cudnn-cuda-12`). 

# Windows
- Install [Cuda 12.5](https://developer.nvidia.com/cuda-12-5-0-download-archive). 
- Install cudnn 9.3
  - Download and unzip [cudnn 9.3 for cuda 12.x](https://developer.nvidia.com/rdp/cudnn-archive).
  - Find CUDA installation folder, for instance: C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.5\
  - Copy respective files from cuDNN to CUDA installation folder. From bin to bin, include to include, lib/x64 to lib/x64
