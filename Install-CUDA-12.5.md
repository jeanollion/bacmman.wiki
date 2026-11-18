# Ubuntu 22.04 (also works on 24.04 using ubuntu 22.04 versions):
- first install nvidia-driver from `Software & Updates` 
  - choose a Nvidia driver
  - Check that the command `nvidia-smi` displays the GPU. 
- Install Cuda 12.5
  - follow instruction to install [CUDA 12.5](https://developer.nvidia.com/cuda-12-5-0-download-archive) and choose the `runfile (local)` option.  
  - run `export PATH=/usr/local/cuda/bin:$PATH`
- Install [cudnn 9.3 for cuda 12.x](https://developer.nvidia.com/cudnn-9-3-0-download-archive) and follow instruction for cuda 12 (last command is `sudo apt-get -y install cudnn-cuda-12`). 

# WSL, on Windows 10 or 11:
**An [automatic installer](Installation#windows-automatic-installation-recommended) performs all the steps below (WSL, CUDA, cuDNN, Fiji, BACMMAN). The manual steps are kept for reference.**

- First launch Powershell in administrator mode. [Install WSL](https://learn.microsoft.com/en-us/windows/wsl/install) with `wsl --install`.
- Start Ubuntu by typing: `ubuntu`. Follow the on-screen instructions to set up your username and password.
- Install CUDA toolkit: 
  - `wget https://developer.download.nvidia.com/compute/cuda/repos/debian12/x86_64/cuda-keyring_1.1-1_all.deb`
  - `sudo dpkg -i cuda-keyring_1.1-1_all.deb`
  - `sudo apt-get update`
  - `sudo apt install cuda-toolkit-12-5`
- Configure environment variables:
  - `nano ~/.bashrc`
  - At the end of the file, append::\
`# CUDA 12.5`\
`export PATH=/usr/local/cuda-12.5/bin:$PATH`\
`export LD_LIBRARY_PATH=/usr/local/cuda-12.5/lib64:$LD_LIBRARY_PATH`
  - Save the file (Ctrl+O, then Enter), exit (Ctrl+X)
  - Apply the changes: `source ~/.bashrc`
- Install cuDNN:
  - `sudo apt-get -y install cudnn-cuda-12`
- To install Fiji within WSL: 
  - first [download](https://imagej.net/software/fiji/downloads) the Linux version from Windows
  - unzip it from WSL. Note: WSL can access your Windows file system. The C: drive is mounted under /mnt/c in WSL.
  - start Fiji by typing `./fiji` from the Fiji folder.


