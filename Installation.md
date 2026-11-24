BACMMAN is a [Fiji](https://imagej.net/software/fiji/) plugin, installed through the Fiji updater. Deep learning modules (DiSTNet2D, PixMClass, denoising...) also need [TensorFlow](#deep-learning), in its CPU or GPU version.

| | Fiji + BACMMAN | TensorFlow CPU | TensorFlow GPU (NVIDIA) |
|---|---|---|---|
| **Windows 10 / 11** | [from Fiji](#windows-recommended-installation) (recommended), or [Fiji in WSL](#windows-fiji-in-wsl-alternative) | yes | predictions: [WSLEngine](#gpu-predictions-without-docker-wslengine); training: [Docker](#docker) |
| **Linux** | [from Fiji](#linux) | yes | yes (CUDA 12.5) |
| **macOS** | [from Fiji](#macos) | yes | no |

**Contents**
- [Linux](#linux)
- [macOS](#macos)
- [Windows](#windows)
  - [Recommended installation](#windows-recommended-installation): Windows Fiji, GPU predictions with [WSLEngine](#gpu-predictions-without-docker-wslengine)
  - [Fiji in WSL](#windows-fiji-in-wsl-alternative) (alternative)
  - [Manual installation in WSL](#manual-installation-in-wsl)
- [Install From FIJI](#install-from-fiji) (all systems)
- [Deep Learning](#deep-learning): [Tensorflow 2.x (CPU)](#tensorflow-2x-cpu), [Tensorflow 2.x (GPU)](#tensorflow-2x-gpu), [Docker](#docker)
- [Omero Binding](#omero-binding)
- [Build from source](#build-from-source) (developers)

# Windows

Since March 2026, the GPU version of TensorFlow is not available in the Windows version of Fiji. On Windows:
- **Recommended**: the [Windows version of Fiji](#windows-recommended-installation), with neural network predictions on the GPU through [WSLEngine](#gpu-predictions-without-docker-wslengine): TensorFlow runs in a small WSL (Windows Subsystem for Linux) environment that BACMMAN installs automatically. No Docker needed.
- To train neural networks on the GPU: [Docker](#docker). Docker Desktop is sometimes not allowed on institutional computers for security reasons.
- Alternative: run the whole [Fiji in WSL](#windows-fiji-in-wsl-alternative) (Linux version of Fiji, set up by an installer). Thanks to WSLg, Linux windows appear like normal Windows windows.

## Windows: recommended installation

BACMMAN runs in the Windows version of Fiji, and neural network predictions run on the GPU in WSL:
1. [Install From FIJI](#install-from-fiji).
2. For deep learning modules, install [Tensorflow 2.x (CPU)](#tensorflow-2x-cpu): TensorFlow then runs on the CPU inside Fiji (TF2Engine). This is enough without NVIDIA GPU.
3. With an NVIDIA GPU: select `WSLEngine` as default deep learning engine (_Options_ > _Default DL Engine_). At first use, BACMMAN installs its WSL environment automatically, see [below](#gpu-predictions-without-docker-wslengine).
4. Optional, to train neural networks on the GPU: install [Docker](#docker) (see the Windows 11 section).

### GPU predictions without Docker: WSLEngine

The `WSLEngine` deep learning engine (Windows only) runs predictions on the GPU with TensorFlow, in a small dedicated WSL distribution called `BACMMAN-WSLEngine`, while BACMMAN itself runs in the Windows version of Fiji. It does not need Docker. Images are sent to the engine and predictions returned directly in memory (no temporary files), and the next batch is sent while the current one is computed.

**Requirements**: Windows 11, or Windows 10 21H2 or later; virtualization enabled in the BIOS/UEFI; an NVIDIA GPU with a recent **Windows** driver (555.85 or newer); about 6 GB of disk space.

**Installation: automatic**
1. Select `WSLEngine` as deep learning engine: in _Options_ > _Default DL Engine_, or directly in the configuration of a module.
2. The first time the engine is used, BACMMAN checks the `BACMMAN-WSLEngine` distribution. If it is missing, or if its TensorFlow version differs from the engine's _TensorFlow Version_ parameter, BACMMAN installs it automatically, as it downloads missing DL models. This is done once (about 6 GB downloaded, several minutes).
3. The installer runs in a separate window, where the installation can be followed. It installs WSL if needed (accept the administrator prompt, then restart Windows and run the task again), creates the `BACMMAN-WSLEngine` distribution (Ubuntu 24.04), installs TensorFlow with its CUDA libraries (no CUDA installation needed: WSL uses the Windows driver), and checks that TensorFlow sees the GPU. The window closes when the installation succeeds, and the task continues. If it fails, the window stays open with the error; it is not retried automatically until BACMMAN is restarted.

To check or start the installation beforehand, or to retry it: right-click on `WSLEngine` in the configuration > _Check / Install WSL Environment_.

**Parameters of WSLEngine**: same as TF2Engine (model, batch size, averaged flipped predictions, Z-axis, half precision), plus _WSL Parameters_: the distribution name (`BACMMAN-WSLEngine`), the _TensorFlow Version_ (default 2.18.0, the version of TF2Engine), the GPU list (`-1`: the GPU list of the TensorFlow options, empty: CPU) and time-outs. The model folder must be on a local drive (`C:`, `D:`...), not on a network share. The first start takes longer (WSL start, GPU initialization). Closing the engine frees the GPU memory.

**Update**
- _TensorFlow version_: set the _TensorFlow Version_ parameter: that version is installed automatically at next use.
- _Ubuntu and python packages_: right-click on `WSLEngine` > _Update WSL Environment_.
- The engine itself is updated with BACMMAN (Fiji updater), and so is the installer, which is part of BACMMAN.

**Manual installation, status and uninstall**: the installer is [install-bacmman-wslengine.ps1](https://github.com/jeanollion/bacmman/blob/master/bacmman-dl/src/main/resources/wsl/install-bacmman-wslengine.ps1) (download it with the _Download raw file_ button). In a terminal, in the folder where it was saved:
- install or update: `powershell -ExecutionPolicy Bypass -File install-bacmman-wslengine.ps1` (add `-TensorflowVersion 2.18.0` for a given version, `-Update` to also update Ubuntu and python packages),
- installed TensorFlow version: `powershell -ExecutionPolicy Bypass -File install-bacmman-wslengine.ps1 -Status`,
- uninstall: `powershell -ExecutionPolicy Bypass -File install-bacmman-wslengine.ps1 -Uninstall`.

**Troubleshooting**
- _No GPU visible, running on CPU_: check that `wsl -d BACMMAN-WSLEngine -- nvidia-smi` lists the GPU; if not, update the Windows NVIDIA driver.
- _Out of GPU memory_: reduce the _Batch Size_, or select _Half Precision_.
- The distribution was installed under another name (`-DistroName`): set the _WSL Distribution_ parameter accordingly.

## Windows: Fiji in WSL (alternative)

Instead of the Windows version of Fiji, the Linux version of Fiji can run in WSL. An installer sets up everything: WSL, Fiji (Linux version), BACMMAN, TensorFlow (GPU or CPU) and optionally CUDA. Fiji then behaves like a regular Windows application, started from the Start menu.

**Requirements**
- Windows 11, or Windows 10 version 21H2 (build 19044) or later, 64-bit.
- Virtualization enabled in the BIOS/UEFI (Intel VT-x / AMD-V, sometimes called "SVM"). Check: Task Manager > Performance > CPU > "Virtualization: Enabled".
- About 2 GB of free disk space, plus ~6 GB with CUDA.
- For the GPU: an NVIDIA GPU and a recent **Windows** NVIDIA driver (555.85 or newer, [download](https://www.nvidia.com/Download/index.aspx)). Do not install a Linux NVIDIA driver inside WSL: WSL uses the Windows driver.
- You do **not** need to install Ubuntu from the Microsoft Store.

**Installation**
1. Download [install-fiji-wsl.zip](https://github.com/jeanollion/bacmman/wiki/resources/fiji-wsl/install-fiji-wsl.zip) and extract it (right-click > _Extract All..._).
2. Double-click `install-fiji-wsl.bat`. If Windows shows "Windows protected your PC", click _More info_ > _Run anyway_.
3. Answer the questions. Depending on your computer:
   - **WSL is not installed**: Windows asks for administrator rights to install it. Then **restart Windows** and double-click `install-fiji-wsl.bat` again.
   - **WSL update**: the installer offers to check for WSL updates (recommended, can take several minutes).
   - **An Ubuntu/Debian distribution already exists in WSL**: the installer asks where to install Fiji: in a separate `Fiji` environment (recommended), or in your existing distribution (see [below](#separate-environment-or-existing-distribution)).
   - **An NVIDIA GPU is present**: the installer asks whether CUDA 12.5 + cuDNN 9 should be installed. Answer yes to use the GPU.
   - When an **administrator prompt** opens (it may be hidden behind the window: check the taskbar), the installer says so and waits until it is answered.
4. The installer then:
   - downloads Fiji (Linux version, ~700 MB) and the libraries needed to display it,
   - installs CUDA 12.5 + cuDNN 9 if requested (the steps of the [CUDA 12.5 page](Install-CUDA-12.5), automated),
   - updates Fiji (as many updater passes as needed),
   - activates the update sites `BACMMAN` and `BACMMAN-TF2-GPU` if CUDA is available, `BACMMAN-TF2` (CPU) otherwise, and checks that they are installed,
   - creates **Fiji (WSL)** shortcuts in the Start menu and on the desktop, an **Open with Fiji** entry for image files (`.tif`, `.czi`, `.nd2`, `.lif`, ...) and an entry in _Settings > Apps_ to uninstall it.
5. Start **Fiji (WSL)** from the Start menu and run _Plugins_ > _BACMMAN_ > _BACteria in Mother Machine ANalyzer_.

Running the installer again is safe: it remembers your choices, updates Fiji and BACMMAN, and resumes an installation that was interrupted. To add the GPU later, run it again with `-Cuda` (from a terminal: `install-fiji-wsl.bat -Cuda`): the TensorFlow update site is switched to `BACMMAN-TF2-GPU`.

### Separate environment or existing distribution?

| | Separate `Fiji` environment | Existing Ubuntu/Debian |
|---|---|---|
| Disk space | ~1.5 GB more | shared |
| Your Linux settings | not used | untouched: Fiji runs as your default user, `/etc/wsl.conf` is not modified |
| Uninstall | removes everything (Fiji, libraries, CUDA, settings) | removes Fiji only; libraries and CUDA are kept |
| Requirements | none | WSL2 distribution with a user created (first-launch setup done), apt-based |

### Installer options

Add them after the file name in a terminal, e.g. `install-fiji-wsl.bat -ExistingDistro Ubuntu -Cuda`.

| Option | Effect |
|---|---|
| `-Dedicated` | Use a separate `Fiji` environment, without asking. |
| `-ExistingDistro Ubuntu` | Install into this existing distribution, without asking. |
| `-Cuda` / `-NoCuda` | Install CUDA 12.5 + cuDNN 9 / never install it, without asking. |
| `-UiScale 2` | Fiji interface scale for high-resolution screens, rounded to a whole number (below 150% Windows scaling: 1; 150% to 249%: 2; ...). By default it follows the Windows display scaling; use `-UiScale 1` if Fiji looks too big. |
| `-NoBacmman` | Plain Fiji: do not install BACMMAN / TensorFlow. |
| `-NoFijiUpdate` | Do not run the Fiji updater (unless BACMMAN is installed). |
| `-ReinstallFiji` | Download a fresh Fiji (plugins installed with the Fiji updater are lost). |
| `-NoDesktopShortcut` | No desktop shortcut. |
| `-NoFileAssociations` | No "Open with Fiji" entries. |
| `-Quiet` | Never ask questions (separate environment, no CUDA unless `-Cuda`). |
| `-Uninstall` | Remove Fiji (same as uninstalling from _Settings > Apps_). |

### Good to know
- **Your files**: Windows drives are under `/mnt/c`, `/mnt/d`... in the Fiji file dialogs. In the separate environment, `~/Windows` points to your Windows profile folder. Reading large datasets from `/mnt/c` is slower than from the Linux file system (`\\wsl.localhost\Fiji\home\<user>` in the Explorer).
- **Memory**: WSL uses at most 50% of the RAM by default. To raise it, create or edit `%USERPROFILE%\.wslconfig`:
  ```ini
  [wsl2]
  memory=24GB
  ```
  then run `wsl --shutdown` in a terminal. Fiji's own limit is set in _Edit_ > _Options_ > _Memory & Threads_.
- **Updates**: _Help_ > _Update..._ inside Fiji, or run the installer again.

### Troubleshooting
- **The installer stops with "Installation inside ... failed" and the output stops abruptly**: WSL was restarted (e.g. by a WSL update). Run the installer again, it resumes where it stopped.
- **"wsl --import failed" / error 0x80370102**: virtualization is disabled in the BIOS/UEFI, or the _Virtual Machine Platform_ Windows feature is off.
- **"The default user of 'Ubuntu' is root"**: open Ubuntu from the Start menu once and create your user, then run the installer again (or choose the separate environment).
- **"... is a WSL1 distribution"**: convert it with `wsl --set-version Ubuntu 2`, or choose the separate environment.
- **Fiji does not appear**: run `wsl --shutdown` in a terminal and start Fiji again. The log is in `~/.cache/fiji-wsl.log` inside the distribution: `wsl -d Fiji -- cat ~/.cache/fiji-wsl.log`.
- **GPU not used**: `wsl -d Fiji -- nvidia-smi` must list the GPU; if not, update the Windows NVIDIA driver. In Fiji, _Help_ > _Update..._ > _Manage update sites_ must show `BACMMAN-TF2-GPU` selected and `BACMMAN-TF2` unselected.
- **"BACMMAN was not installed" / "TensorFlow was not installed"**: activate the update sites by hand in Fiji, see [Install From FIJI](#install-from-fiji) and [Deep Learning](#deep-learning).
- **WSL cannot be installed automatically**: open PowerShell as administrator (right-click the Start button > _Terminal (Admin)_) and run `wsl --install --no-distribution` (on older Windows 10: `wsl --install`), restart Windows, then run `wsl --update`. `wsl --version` must print a version number. If `wsl --install` is not available at all, run the two commands below, restart, and install "Windows Subsystem for Linux" from the Microsoft Store:
  ```
  dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
  dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
  ```

The installer files can also be viewed individually: [install-fiji-wsl.bat](https://github.com/jeanollion/bacmman/wiki/resources/fiji-wsl/install-fiji-wsl.bat), [install-fiji-wsl.ps1](https://github.com/jeanollion/bacmman/wiki/resources/fiji-wsl/install-fiji-wsl.ps1), [README](https://github.com/jeanollion/bacmman/wiki/resources/fiji-wsl/README.md).

## Manual installation in WSL

To install everything by hand (e.g. in an existing WSL distribution, without the installer), follow the WSL section of the [CUDA 12.5 page](Install-CUDA-12.5), then [Install From FIJI](#install-from-fiji) and [Tensorflow 2.x (GPU)](#tensorflow-2x-gpu) inside the Linux Fiji.

# Linux

1. [Install From FIJI](#install-from-fiji).
2. For deep learning modules:
   - without GPU: [Tensorflow 2.x (CPU)](#tensorflow-2x-cpu),
   - with an NVIDIA GPU: install [CUDA 12.5 and cuDNN 9](Install-CUDA-12.5), then [Tensorflow 2.x (GPU)](#tensorflow-2x-gpu).

# macOS

1. [Install From FIJI](#install-from-fiji).
   **On Apple Silicon (M1, M2, ...), start Fiji with the command:** `/Applications/Fiji/Fiji.app/Contents/MacOS/fiji-macos-arm64`
2. For deep learning modules: [Tensorflow 2.x (CPU)](#tensorflow-2x-cpu). The GPU version is not available on macOS.

# Install From FIJI

_With [Fiji in WSL](#windows-fiji-in-wsl-alternative) on Windows, the installer does these steps for you._

Here is a [screencast](https://github.com/jeanollion/bacmman/wiki/resources/screencast/install.webm) showing the installation process

1. Download and install [FIJI 64-bit latest version](https://imagej.net/software/fiji/downloads).
2. Select the menu command _Help_ > _Update…_ and perform any updates by clicking on _Apply changes_. If an update was proposed: restart Fiji and go back to _Help_ > _Update…_, until no update is proposed.
3. Click _Advanced Mode_ then click _Manage update sites_.
4. Select `BACMMAN`, then click _Apply Changes_.
5. Restart FIJI.
6. Optional: to use modules that rely on deep learning, install a [deep learning update site](#deep-learning).
7. From the plugin menu run the _BACMMAN_ > _BACteria in Mother Machine ANalyzer_ command.

# Deep Learning

**By default BACMMAN uses Tensorflow 2.x. You need to choose either the GPU or the CPU version (choose CPU if you are not sure whether your machine has a GPU). GPU versions are available on Linux, and on Windows through WSL: [WSLEngine](#gpu-predictions-without-docker-wslengine) for the Windows version of Fiji (recommended), or [Fiji in WSL](#windows-fiji-in-wsl-alternative). They are not available on macOS. Neural networks can also use the GPU through [Docker](#docker).**

## Tensorflow 2.x (CPU)

### Install from FIJI:
After having installed BACMMAN, restart FIJI and activate the update site: `BACMMAN-TF2`. To do so:
1. Select the menu command _Help_ > _Update…_ and perform any updates by clicking on _Apply changes_. If an update was proposed: restart Fiji and go back to _Help_ > _Update…_
2. Click _Advanced Mode_ then click _Manage update sites_.
3. If `BACMMAN-TF2-GPU` or `BACMMAN-DL-GPU` or `BACMMAN-DL` is selected, deselect it.
4. Select `BACMMAN-TF2`, then click _Apply Changes_.
5. Restart FIJI.

### Install from command line:
- In the pom.xml file of the bacmman module, set the `tensorflow.version` property to 2
- Run the maven command: `mvn clean dependency:copy-dependencies package`

## Tensorflow 2.x (GPU)
**Linux, or Windows with [Fiji in WSL](#windows-fiji-in-wsl-alternative). In the Windows version of Fiji, use [WSLEngine](#gpu-predictions-without-docker-wslengine) instead. Since March 2026 the CUDA version has changed.**

- Install [Cuda 12.5 and cudnn 9.3](Install-CUDA-12.5) (on Windows, done by the [Fiji in WSL](#windows-fiji-in-wsl-alternative) installer; not needed with [WSLEngine](#gpu-predictions-without-docker-wslengine)).
- Choose one of the two following methods to install the related bacmman dependencies:
  - Install from FIJI: after having installed bacmman, restart FIJI and activate the update site: `BACMMAN-TF2-GPU`. To do so:
    1. Select the menu command _Help_ > _Update…_ and perform any updates by clicking on _Apply changes_. If an update was proposed: restart Fiji and go back to _Help_ > _Update…_
    2. Click _Advanced Mode_ then click _Manage update sites_.
    3. If `BACMMAN-TF2` or `BACMMAN-DL` or `BACMMAN-DL-GPU` is selected, deselect it.
    4. Select `BACMMAN-TF2-GPU`, then click _Apply Changes_.
    5. Restart FIJI.
  - Install from command line:
    - In the pom.xml file of the bacmman-tf2 module set the `javacpp.platform.extension` property to `-gpu`
    - Run the maven command: `mvn clean dependency:copy-dependencies package`

## Docker
Since version 3.6.0 bacmman can train neural networks on GPUs through Docker, which is one of the easiest way to train and use neural network on Nvidia GPUs. This requires a Nvidia GPU, Linux or Windows 11 (Windows 10 requires a few more steps not detailed here).
Below are details the steps to install Docker as well as a GPU passthrough (windows and linux only).
Since version 3.8.4, there is a Data Analysis panel that uses Docker to start a notebook server (Nvidia drivers are not required for this application).

### Windows 11
- if not already done and if docker is to be used for neural network training or prediction, [install Nvidia drivers](https://www.nvidia.com/Download/index.aspx). Running the command `nvidia-smi` allows to check that driver are properly installed.
- install WSL2: run `wsl --install` in a power shell with administrator rights and restart the computer. [more information](https://learn.microsoft.com/en-us/windows/wsl/install)
- [install Docker Desktop](https://www.docker.com/products/docker-desktop/)
- when starting Docker, if an error related to virtualization, make sure [virtualization is enabled in the BIOS](https://docs.docker.com/desktop/troubleshoot/topics/#virtualization)
- in docker settings, make sure WSL2-based engine is used.
- if WSL-related errors appear while training a neural network: disable `Windows hypervisor platform` in the settings section called `Turn Windows features on or off`

### Linux
- [Install Docker Engine](https://docs.docker.com/engine/install/)
- Install [Nvidia container toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html#install-guide)
- If the message `error: Access denied` change the access rights: `sudo chmod 666 /var/run/docker.sock`

### Mac
- [Install Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) for your CPU architecture : Apple Silicon (M1, M2, M3..) or Intel.

# Omero Binding
Since version 3.3.0 Bacmman can fetch source images directly from a [Omero server](https://www.openmicroscopy.org/omero/).
To use this feature, install the update site `OMERO 5.5-5.6`

# Build from source
For developers. Requires Git and Maven 3 and Java 8 or further. Run the following bash commands (replace `<VERSION>` by the actual version):
1. to clone (download) the source code, execute: `git clone https://github.com/jeanollion/bacmman.git`
2. move to the directory: `cd bacmman`
3. Modify optional module configuration:
  - In the pom.xml of `bacmman` directory, remove the line `<module>bacmman-blissed</module>`. In pom.xml of bacmman_ij_ sub-directory remove the dependency to bacmman-blissed. (bacmman-blissed is a module that is not distributed yet).
  - In the pom.xml of `bacmman-objectbox` sub-directory set the `objectbox.platform` property (either linux, windows or macos)
  - If you will use tensorflow for deep learning modules: modify the pom.xml file of the `bacmman-tf2` sub-directory and set your OS in the `javacpp.platform` property and whether you use GPU or not in the `javacpp.platform.extension` property. Note that GPU is not supported for MacOS
4. to download dependencies and compile, execute: `mvn clean dependency:copy-dependencies package -Dmaven.test.skip=true`
5. move to the directory: `cd bacmman-ij1_/target`
6. to run bacmman from the terminal, execute:
   - for unix OS: `java -cp dependency/*:bacmman-ij1_-<VERSION>.jar bacmman.binding.IJ1`
   - or for windows:  `java -cp .\dependency\*;.\bacmman-ij1_-<VERSION>.jar bacmman.binding.IJ1`
