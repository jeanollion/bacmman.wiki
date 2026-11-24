# Fiji on Windows through WSL

`install-fiji-wsl.ps1` installs the **Linux** build of Fiji (`fiji-latest-linux64-jdk.zip`) inside
WSL2 and makes it look like a regular Windows application, similar to how Docker Desktop works:

- **Fiji (WSL)** shortcuts in the Start menu and on the desktop, with the Fiji icon. Fiji starts
  through `wslg.exe`, so no console window opens, and its windows show up like native windows (WSLg).
- an **Open with Fiji** entry for image files (`.tif`, `.czi`, `.nd2`, `.lif`, ...). Windows paths
  are converted to `/mnt/c/...` automatically.
- an entry in **Settings > Apps > Installed apps** to uninstall it.
- optionally **CUDA 12.5 + cuDNN 9**, for GPU deep learning (BACMMAN / TensorFlow).
- Fiji is updated and **BACMMAN** is installed with its **TensorFlow** update site: `BACMMAN-TF2-GPU`
  when CUDA is available, `BACMMAN-TF2` (CPU) otherwise.

## Requirements

- Windows 11, or Windows 10 version 21H2 (build 19044) or later, 64-bit (x64).
- Hardware virtualization (Intel VT-x / AMD-V, sometimes called "SVM") enabled in the BIOS/UEFI.
  Check: Task Manager > Performance > CPU > "Virtualization: Enabled".
- Administrator rights, **only** if WSL is not installed yet.
- Disk space: about 2 GB (plus ~6 GB with CUDA). Internet connection (~700 MB download for Fiji,
  ~350 MB for Ubuntu when a separate environment is created).
- For CUDA: an NVIDIA GPU and a recent **Windows** NVIDIA driver (555.85 or newer,
  https://www.nvidia.com/drivers). Never install a Linux NVIDIA driver inside WSL: WSL uses the Windows driver.

You do **not** need to install Ubuntu from the Microsoft Store: by default the installer downloads its
own Ubuntu image. If you already have Ubuntu (or Debian) in WSL, you can choose to install Fiji in it.

## Installation

1. Download [install-fiji-wsl.zip](https://github.com/jeanollion/bacmman/wiki/resources/fiji-wsl/install-fiji-wsl.zip)
   and extract it (right-click > *Extract All...*). `install-fiji-wsl.bat` and `install-fiji-wsl.ps1`
   must stay in the same folder.
2. Double-click `install-fiji-wsl.bat`.
3. Then, depending on your computer:
   - **WSL is not installed**: Windows asks for administrator rights to install WSL.
     When it is done, **restart Windows** and double-click `install-fiji-wsl.bat` again.
   - **WSL is an old version** (Windows 10 built-in version, without GUI support): the installer
     updates it (administrator rights requested) and continues.
   - **WSL is installed but there is no Ubuntu/Debian distribution**: a separate `Fiji` environment is
     created, no question asked.
   - **An Ubuntu/Debian distribution exists**: the installer asks where to install Fiji:
     ```
     [1] In a separate 'Fiji' environment (recommended)
     [2] In your existing 'Ubuntu' distribution
     ```
   - **An NVIDIA GPU is present**: the installer asks whether CUDA 12.5 + cuDNN 9 should be installed.
4. Fiji is updated, then the update sites `BACMMAN` and `BACMMAN-TF2-GPU` (if CUDA is installed) or
   `BACMMAN-TF2` are activated and installed, as described in the
   [Installation](https://github.com/jeanollion/bacmman/wiki/Installation) wiki page.
   The installer prints whether BACMMAN and TensorFlow were found afterwards.
5. Fiji is in the Start menu as **Fiji (WSL)**. BACMMAN is in *Plugins > BACMMAN > BACteria in Mother Machine ANalyzer*.

Running the installer again is safe. It remembers the choices made the first time, keeps the existing
Fiji, updates it, and refreshes the shortcuts and settings. To add CUDA later, run it again with `-Cuda`:
the TensorFlow update site is switched from `BACMMAN-TF2` to `BACMMAN-TF2-GPU`.

### Separate environment or existing Ubuntu?

| | Separate `Fiji` environment | Existing Ubuntu/Debian |
|---|---|---|
| Disk space | ~1.5 GB more | shared |
| Your Linux settings | untouched (not used) | untouched: Fiji runs as your default user, `/etc/wsl.conf` is not modified |
| Uninstall | removes everything (Fiji, libraries, CUDA, settings) | removes Fiji only; installed libraries and CUDA are kept |
| Requirements | none | WSL2 distribution, first-launch setup done (a user created), apt-based |

Fiji works the same way in both cases.

### Options

Pass them to the `.bat` or the `.ps1`, e.g. `install-fiji-wsl.bat -ExistingDistro Ubuntu -Cuda`.

| Option | Effect |
|---|---|
| `-Dedicated` | Use a separate `Fiji` environment, without asking. |
| `-ExistingDistro Ubuntu` | Install into this existing distribution, without asking. |
| `-Cuda` / `-NoCuda` | Install CUDA 12.5 + cuDNN 9 / never install it, without asking. |
| `-UiScale 2` | Java UI scale factor for high-DPI screens, rounded to a whole number (below 150% Windows scaling: 1; 150% to 249%: 2; ...). By default it follows the Windows display scaling. Use `-UiScale 1` if Fiji looks too big. |
| `-ReinstallFiji` | Download a fresh Fiji (deletes plugins installed with the Fiji updater). |
| `-NoFijiUpdate` | Do not run the Fiji updater (unless BACMMAN is installed). |
| `-NoBacmman` | Plain Fiji: do not activate the BACMMAN / TensorFlow update sites. |
| `-NoDesktopShortcut` | No desktop shortcut. |
| `-NoFileAssociations` | No "Open with Fiji" entries. |
| `-Quiet` | Never ask questions (separate environment, no CUDA unless `-Cuda`). |
| `-Uninstall` | Remove Fiji (same as uninstalling from Settings > Apps). |

## What CUDA installation does

The steps of the [CUDA 12.5 wiki page](https://github.com/jeanollion/bacmman/wiki/Install-CUDA-12.5), automated:

1. adds NVIDIA's apt repository (`cuda-keyring`): `debian12` for Ubuntu 24.04 / Debian 12,
   `ubuntu2204` / `ubuntu2004` for older Ubuntu,
2. `apt install cuda-toolkit-12-5` and `cudnn9-cuda-12` (the toolkit only: no driver),
3. adds `PATH` / `LD_LIBRARY_PATH` for `/usr/local/cuda-12.5` to `~/.bashrc`. Fiji gets them from its
   launcher (`/usr/local/bin/fiji-wsl`), so it works from the Start menu shortcut too,
4. checks that the GPU is visible with `nvidia-smi`.

## Installing WSL manually (if the automatic installation fails)

Open **PowerShell as administrator** (right-click the Start button > *Terminal (Admin)*) and run:

```powershell
wsl --install --no-distribution
```

On older Windows 10 builds where `--no-distribution` is not recognized, use `wsl --install` (this also
installs Ubuntu; open it once from the Start menu and create your user, then you can choose to install
Fiji in it). Restart Windows, then make sure you have the current WSL version (needed for graphical apps):

```powershell
wsl --update
wsl --version
```

`wsl --version` must print a version number (WSL 2.x). Then run `install-fiji-wsl.bat` again.

If `wsl --install` is not available at all, enable the two Windows features, restart, and install
"Windows Subsystem for Linux" from the Microsoft Store:

```powershell
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
```

## Troubleshooting

- **"wsl --import failed" / error 0x80370102**: virtualization is disabled in the BIOS/UEFI, or the
  "Virtual Machine Platform" Windows feature is off (see above).
- **"The default user of 'Ubuntu' is root"**: open Ubuntu from the Start menu once and create your
  user, then run the installer again (or choose the separate environment).
- **"... is a WSL1 distribution"**: convert it with `wsl --set-version Ubuntu 2`, or choose the separate environment.
- **Fiji does not appear**: run `wsl --shutdown` in a terminal and start Fiji again. The log is
  `~/.cache/fiji-wsl.log` in the distribution: `wsl -d Fiji -- cat ~/.cache/fiji-wsl.log`.
- **GPU not used**: `wsl -d Fiji -- nvidia-smi` must list the GPU. If not, update the Windows NVIDIA driver.
  In Fiji, *Help > Update... > Manage update sites* must show `BACMMAN-TF2-GPU` selected (not `BACMMAN-TF2`).
- **"BACMMAN was not installed" / "TensorFlow was not installed"**: activate the sites by hand in Fiji:
  *Help > Update... > Manage update sites*, select `BACMMAN` and `BACMMAN-TF2` or `BACMMAN-TF2-GPU`,
  *Apply changes*, restart Fiji.
- **Not enough memory in Fiji**: WSL gets 50% of the RAM by default. Create/edit
  `%USERPROFILE%\.wslconfig`:
  ```ini
  [wsl2]
  memory=24GB
  ```
  then run `wsl --shutdown`. Fiji's own limit is set in *Edit > Options > Memory & Threads*.
- **Where are my files?** Windows drives are under `/mnt/c`, `/mnt/d`, ... In the separate environment,
  `~/Windows` points to your Windows profile folder. Reading large datasets from `/mnt/c` is slower
  than from the Linux file system (`\\wsl.localhost\Fiji\home\<user>` in Explorer).
- **Updating Fiji**: *Help > Update...* inside Fiji.
