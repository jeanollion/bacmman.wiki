# Ubuntu 22.04 (also works on 24.04 using ubuntu 22.04 versions):
- first install nvidia-driver from `Software & Updates` 
  - choose a Nvidia driver
  - Check that the command `nvidia-smi` displays the GPU. 
- Install Cuda 12.5
  - follow instruction to install [CUDA 12.5](https://developer.nvidia.com/cuda-12-5-0-download-archive) and choose the `runfile (local)` option.  
  - run `export PATH=/usr/local/cuda/bin:$PATH`
- Install [cudnn 9.3 for cuda 12.x](https://developer.nvidia.com/cudnn-9-3-0-download-archive) and follow instruction for cuda 12 (last command is `sudo apt-get -y install cudnn-cuda-12`). 