<#
.SYNOPSIS
    Installs Fiji (Linux build) in WSL2 and integrates it into Windows (Start menu / desktop
    shortcuts, "Open with Fiji" for image files, Apps & features uninstall entry), so that Fiji
    behaves like a regular Windows application (as Docker Desktop does). Optionally installs
    CUDA 12.5 + cuDNN 9 for GPU-accelerated deep learning (e.g. BACMMAN / TensorFlow).

.DESCRIPTION
    1. Checks that WSL2 + WSLg are available (installs/updates WSL if needed - may need a reboot).
    2. Chooses where to install Fiji:
         - a dedicated WSL distribution (default name "Fiji", Ubuntu 24.04) stored in
           %LOCALAPPDATA%\FijiWSL - isolated and removed completely on uninstall, or
         - an existing Ubuntu/Debian distribution (-ExistingDistro <name>). Its configuration
           (/etc/wsl.conf, users) is left untouched; Fiji runs as its default user.
       If an Ubuntu/Debian distribution exists and no choice was given, the installer asks.
    3. Installs the libraries needed by Java GUI apps, downloads fiji-latest-linux64-jdk.zip,
       checks its SHA-256 and unzips it to /opt/fiji/Fiji.
    4. Optionally (-Cuda, or asked when an NVIDIA GPU is detected) installs CUDA toolkit 12.5 and
       cuDNN 9 from NVIDIA's apt repository. In WSL the GPU driver is the WINDOWS NVIDIA driver:
       no Linux driver is installed.
    5. Updates Fiji with its command-line updater, then activates the BACMMAN update site and the
       TensorFlow update site: BACMMAN-TF2-GPU if CUDA is installed, BACMMAN-TF2 (CPU) otherwise.
    6. Creates Windows shortcuts that launch Fiji through wslg.exe (no console window) and an
       "Open with Fiji" entry for common image formats. Windows paths are translated automatically.

.PARAMETER ExistingDistro  Install into this existing WSL distribution (apt-based, WSL2) instead of
                           creating a dedicated one.
.PARAMETER Dedicated       Create/use the dedicated distribution without asking.
.PARAMETER DistroName      Name of the dedicated WSL distribution (default: Fiji).
.PARAMETER InstallDir      Windows folder holding the dedicated distribution disk, icon and scripts.
.PARAMETER Cuda            Install CUDA 12.5 + cuDNN 9 (about 6 GB) without asking.
.PARAMETER NoCuda          Never install CUDA and do not ask.
.PARAMETER UiScale         Java UI scale factor (HiDPI), rounded to an integer (< 1.5 -> 1, < 2.5 -> 2, ...).
                           0 = derived from the Windows display scaling.
.PARAMETER ReinstallFiji   Re-download Fiji even if already installed (wipes /opt/fiji; plugins
                           installed through the Fiji updater are lost).
.PARAMETER NoFijiUpdate    Do not run the Fiji updater.
.PARAMETER NoBacmman       Do not activate the BACMMAN and BACMMAN-TF2(-GPU) update sites.
.PARAMETER NoDesktopShortcut  Do not create a desktop shortcut.
.PARAMETER NoFileAssociations Do not register "Open with Fiji" for image files.
.PARAMETER Quiet           Never ask questions (dedicated distribution, no CUDA unless -Cuda).
.PARAMETER Uninstall       Remove Fiji, shortcuts, registry entries (and the dedicated distribution).
.PARAMETER Force           Do not ask for confirmation when uninstalling.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File install-fiji-wsl.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File install-fiji-wsl.ps1 -ExistingDistro Ubuntu -Cuda
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File install-fiji-wsl.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [string]$ExistingDistro = "",
    [switch]$Dedicated,
    [string]$DistroName = "Fiji",
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "FijiWSL"),
    [switch]$Cuda,
    [switch]$NoCuda,
    [string]$FijiUrl = "https://downloads.imagej.net/fiji/latest/fiji-latest-linux64-jdk.zip",
    [string]$RootfsBaseUrl = "https://cloud-images.ubuntu.com/wsl/releases/24.04/current",
    [string]$RootfsName = "ubuntu-noble-wsl-amd64-wsl.rootfs.tar.gz",
    [double]$UiScale = 0,
    [string[]]$FileExtensions = @(".tif", ".tiff", ".png", ".jpg", ".jpeg", ".gif", ".bmp",
                                  ".czi", ".nd2", ".lif", ".lsm", ".ims", ".ics", ".dv", ".oib", ".oif",
                                  ".vsi", ".ijm", ".roi"),
    [switch]$ReinstallFiji,
    [switch]$NoFijiUpdate,
    [switch]$NoBacmman,
    [switch]$NoDesktopShortcut,
    [switch]$NoFileAssociations,
    [switch]$Quiet,
    [switch]$Uninstall,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$env:WSL_UTF8 = "1"   # make wsl.exe print UTF-8 instead of UTF-16

$AppName      = "Fiji (WSL)"
$ProgId       = "FijiWSL.Image"
$VerbKey      = "FijiWSL"
$RegRoot      = "HKCU:\Software\FijiWSL"
$UninstallKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\FijiWSL"
$StartMenuLnk = Join-Path ([Environment]::GetFolderPath("Programs")) "$AppName.lnk"
$DesktopLnk   = Join-Path ([Environment]::GetFolderPath("Desktop")) "$AppName.lnk"
$IconPath     = Join-Path $InstallDir "fiji.ico"
$WrapperPath  = "/usr/local/bin/fiji-wsl"
$MinCudaDriver = [version]"555.85"   # minimal Windows NVIDIA driver for CUDA 12.5

function Write-Step([string]$msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Warn([string]$msg) { Write-Host "WARNING: $msg" -ForegroundColor Yellow }
function Fail([string]$msg) { Write-Host "ERROR: $msg" -ForegroundColor Red; exit 1 }

function Test-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    return (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Wait-WithSpinner([Diagnostics.Process]$proc, [string]$activity, [int]$timeoutSec) {
    # animated "| / - \" indicator with elapsed time while a process runs; returns $false on timeout
    $frames = @("|", "/", "-", "\")
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $i = 0
    $timedOut = $false
    $promptNoticed = $false
    while (-not $proc.WaitForExit(250)) {
        # e.g. 'wsl --update' opens its own administrator prompt
        if (-not $promptNoticed -and (Test-AdminPromptOpen)) { Write-AdminPromptNotice; $promptNoticed = $true }
        if ($timeoutSec -gt 0 -and $sw.Elapsed.TotalSeconds -ge $timeoutSec) {
            try { $proc.Kill() } catch { }
            $timedOut = $true
            break
        }
        Write-Host -NoNewline ("`r    {0} {1}... {2:0}s   " -f $frames[$i % 4], $activity, $sw.Elapsed.TotalSeconds)
        $i++
    }
    $status = if ($timedOut) { "timed out" } else { "done" }
    Write-Host ("`r    {0}: {1} ({2:0}s)          " -f $activity, $status, $sw.Elapsed.TotalSeconds)
    return (-not $timedOut)
}

function Test-MsiInstallRunning {
    # Windows Installer holds this mutex while an MSI package (e.g. a WSL update) is being installed
    $m = $null
    try {
        if ([Threading.Mutex]::TryOpenExisting("Global\_MSIExecute", [ref]$m)) { $m.Dispose(); return $true }
    } catch [UnauthorizedAccessException] { return $true }   # exists but owned by an elevated installer
    catch { }
    return $false
}

function Test-AdminPromptOpen {
    # consent.exe is the process that displays the Windows administrator (UAC) prompt
    return [bool](Get-Process -Name consent -ErrorAction SilentlyContinue)
}

function Write-AdminPromptNotice {
    Write-Host ""
    Write-Host "  >>> An ADMINISTRATOR PROMPT is open (it may be hidden behind this window: check the taskbar)." -ForegroundColor Yellow
    Write-Host "  >>> Click 'Yes' to continue. The installer waits until it is answered." -ForegroundColor Yellow
}

function Wait-WslUpdateFinished([int]$timeoutSec = 1200, [int]$idleSec = 10) {
    # 'wsl --update' can return before the WSL package is actually installed (it installs in the
    # background, possibly after an administrator prompt). Installing it shuts WSL down, which would
    # kill the Linux part of this installer: wait until no installation is running.
    $frames = @("|", "/", "-", "\")
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $idleSince = $null
    $promptNoticed = $false
    $i = 0
    while ($sw.Elapsed.TotalSeconds -lt $timeoutSec) {
        # a pending administrator prompt (possibly left over from a previous run) counts as busy:
        # accepting it later could start a WSL update in the middle of the installation
        $prompt = Test-AdminPromptOpen
        if ($prompt -and -not $promptNoticed) { Write-AdminPromptNotice; $promptNoticed = $true }
        if ($prompt -or (Test-MsiInstallRunning)) { $idleSince = $null }
        elseif (-not $idleSince) { $idleSince = $sw.Elapsed.TotalSeconds }
        # idle for $idleSec s in a row (the installer may start a few seconds after wsl.exe returned)
        if ($idleSince -ne $null -and ($sw.Elapsed.TotalSeconds - $idleSince) -ge $idleSec) { break }
        $what = if ($prompt) { "Waiting for the administrator prompt to be answered" } else { "Waiting for a Windows installation in progress (e.g. WSL update) to finish" }
        Write-Host -NoNewline ("`r    {0} {1}... {2:0}s          " -f $frames[$i % 4], $what, $sw.Elapsed.TotalSeconds)
        $i++
        Start-Sleep -Milliseconds 250
    }
    Write-Host (("`r    No Windows installation in progress ({0:0}s)" -f $sw.Elapsed.TotalSeconds) + (" " * 100))
}

function ConvertTo-ArgumentString([string[]]$arguments) {
    return (($arguments | ForEach-Object {
        if ($_ -match '[\s"]' -or $_ -eq "") { '"' + ($_ -replace '"', '\"') + '"' } else { $_ }
    }) -join " ")
}

function Invoke-Native {
    # Runs a command with a progress indicator. Returns @{ ExitCode; Output } (ExitCode -1 on timeout).
    param([string]$Activity, [string]$Exe, [string[]]$Arguments = @(), [int]$TimeoutSec = 0, [switch]$Elevated)
    if ($Elevated -and -not (Test-Admin)) {
        # elevated processes run in their own window; their output cannot be captured
        Write-AdminPromptNotice
        try {
            $p = Start-Process -FilePath $Exe -ArgumentList $Arguments -Verb RunAs -PassThru
        } catch {
            Write-Warn "The administrator prompt was refused."
            return @{ ExitCode = -2; Output = "" }
        }
        $null = $p.Handle   # keeps ExitCode readable after exit
        $ok = Wait-WithSpinner $p $Activity $TimeoutSec
        $code = if ($ok) { $p.ExitCode } else { -1 }
        return @{ ExitCode = $code; Output = "" }
    }
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $Exe
    $psi.Arguments = ConvertTo-ArgumentString $Arguments
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
    $p = [Diagnostics.Process]::Start($psi)
    $out = $p.StandardOutput.ReadToEndAsync()
    $err = $p.StandardError.ReadToEndAsync()
    $ok = Wait-WithSpinner $p $Activity $TimeoutSec
    if (-not $ok) { return @{ ExitCode = -1; Output = "" } }
    $p.WaitForExit()
    $text = ($out.Result + "`n" + $err.Result) -replace "`0", ""
    return @{ ExitCode = $p.ExitCode; Output = $text }
}

function Read-YesNo([string]$question, [bool]$default) {
    $suffix = if ($default) { "[Y/n]" } else { "[y/N]" }
    $ans = Read-Host "$question $suffix"
    if ([string]::IsNullOrWhiteSpace($ans)) { return $default }
    return ($ans -match "^[yYoO]")
}

function Get-WslDistros {
    $r = Invoke-Native -Activity "Listing WSL distributions" -Exe "wsl.exe" -Arguments @("--list", "--quiet") -TimeoutSec 120
    if ($r.ExitCode -ne 0) { return @() }
    # the error stream is appended to Output: keep only plain distribution names
    return @($r.Output -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -match "^[\w.\-]+$" })
}

function Get-WslDistroVersion([string]$name) {
    # parses `wsl -l -v`: "* Ubuntu   Running   2"
    $r = Invoke-Native -Activity "Reading WSL distribution versions" -Exe "wsl.exe" -Arguments @("--list", "--verbose") -TimeoutSec 120
    foreach ($line in ($r.Output -split "`r?`n")) {
        $tokens = ($line -replace "^\s*\*?\s*", "").Trim() -split "\s+"
        if ($tokens.Count -ge 3 -and $tokens[0] -eq $name) { return [int]$tokens[-1] }
    }
    return 0
}

function ConvertTo-WslPath([string]$winPath) {
    # default automount root (/mnt)
    $full = [IO.Path]::GetFullPath($winPath)
    $drive = $full.Substring(0, 1).ToLower()
    return "/mnt/$drive" + ($full.Substring(2) -replace "\\", "/")
}

function Get-LinuxUserName {
    $n = $env:USERNAME.ToLower() -replace "[^a-z0-9_-]", "_"
    if ($n -notmatch "^[a-z_]") { $n = "u$n" }
    if ($n.Length -gt 30) { $n = $n.Substring(0, 30) }
    if (-not $n -or $n -eq "root") { $n = "fiji" }
    return $n
}

function Get-WindowsUiScale {
    try {
        $dpi = (Get-ItemProperty "HKCU:\Control Panel\Desktop\WindowMetrics" -Name AppliedDPI -ErrorAction Stop).AppliedDPI
        if ($dpi -gt 0) { return [Math]::Round($dpi / 96.0, 2) }
    } catch { }
    return 1
}

function Get-NvidiaGpu {
    # returns @{ Name; Driver([version]) } of the first NVIDIA GPU, or $null
    try {
        $gpu = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -match "NVIDIA" } | Select-Object -First 1
    } catch { return $null }
    if (-not $gpu) { return $null }
    $drv = $null
    # Windows driver version 32.0.15.5585 -> NVIDIA version 555.85
    $p = "$($gpu.DriverVersion)".Split(".")
    if ($p.Count -eq 4) {
        $digits = ($p[2] + $p[3].PadLeft(4, "0"))
        $digits = $digits.Substring($digits.Length - 5)
        try { $drv = [version]("{0}.{1}" -f [int]$digits.Substring(0, 3), $digits.Substring(3, 2)) } catch { }
    }
    return @{ Name = $gpu.Name; Driver = $drv }
}

function New-IcoFromPng([string]$pngPath, [string]$icoPath) {
    Add-Type -AssemblyName System.Drawing
    $sizes = @(256, 48, 32, 16)
    $images = New-Object System.Collections.Generic.List[byte[]]
    $src = [System.Drawing.Image]::FromFile($pngPath)
    try {
        foreach ($s in $sizes) {
            $bmp = New-Object System.Drawing.Bitmap $s, $s
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.DrawImage($src, 0, 0, $s, $s)
            $g.Dispose()
            $ms = New-Object IO.MemoryStream
            $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
            $bmp.Dispose()
            $images.Add($ms.ToArray())
        }
    } finally { $src.Dispose() }
    # ICO container with PNG-compressed entries (supported since Windows Vista)
    $fs = [IO.File]::Create($icoPath)
    $bw = New-Object IO.BinaryWriter $fs
    try {
        $bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$sizes.Count)
        $offset = 6 + 16 * $sizes.Count
        for ($i = 0; $i -lt $sizes.Count; $i++) {
            $dim = if ($sizes[$i] -ge 256) { 0 } else { $sizes[$i] }
            $bw.Write([byte]$dim); $bw.Write([byte]$dim); $bw.Write([byte]0); $bw.Write([byte]0)
            $bw.Write([UInt16]1); $bw.Write([UInt16]32)
            $bw.Write([UInt32]$images[$i].Length); $bw.Write([UInt32]$offset)
            $offset += $images[$i].Length
        }
        foreach ($d in $images) { $bw.Write($d) }
    } finally { $bw.Close() }
}

function Get-Launcher {
    # wslg.exe (shipped with the Store version of WSL) starts GUI apps without a console window
    $wslg = Join-Path $env:ProgramFiles "WSL\wslg.exe"
    if (Test-Path $wslg) { return @{ Exe = $wslg; Hidden = $true } }
    return @{ Exe = (Get-Command wsl.exe).Source; Hidden = $false }
}

function New-Shortcut([string]$lnkPath, $launcher, [string]$distro) {
    $ws = New-Object -ComObject WScript.Shell
    $lnk = $ws.CreateShortcut($lnkPath)
    $lnk.TargetPath = $launcher.Exe
    $lnk.Arguments = "-d $distro -- $WrapperPath"
    $lnk.WorkingDirectory = $env:USERPROFILE
    $lnk.Description = "Fiji (ImageJ) running in WSL ($distro)"
    if (Test-Path $IconPath) { $lnk.IconLocation = "$IconPath,0" }
    if (-not $launcher.Hidden) { $lnk.WindowStyle = 7 }  # minimized console
    $lnk.Save()
}

function Register-FileAssociations($launcher, [string]$distro) {
    $cmd = "`"$($launcher.Exe)`" -d $distro -- $WrapperPath `"%1`""
    $classes = "HKCU:\Software\Classes"
    # ProgId: makes Fiji appear in "Open with" without changing the default application
    New-Item -Path "$classes\$ProgId\shell\open\command" -Force | Out-Null
    Set-ItemProperty -Path "$classes\$ProgId" -Name "(default)" -Value "Image (Fiji)"
    Set-ItemProperty -Path "$classes\$ProgId" -Name "FriendlyTypeName" -Value "Image (Fiji)"
    Set-ItemProperty -Path "$classes\$ProgId\shell\open" -Name "FriendlyAppName" -Value $AppName
    Set-ItemProperty -Path "$classes\$ProgId\shell\open\command" -Name "(default)" -Value $cmd
    New-Item -Path "$classes\$ProgId\DefaultIcon" -Force | Out-Null
    Set-ItemProperty -Path "$classes\$ProgId\DefaultIcon" -Name "(default)" -Value "$IconPath,0"
    foreach ($ext in $FileExtensions) {
        New-Item -Path "$classes\$ext\OpenWithProgids" -Force | Out-Null
        New-ItemProperty -Path "$classes\$ext\OpenWithProgids" -Name $ProgId -PropertyType String -Value "" -Force | Out-Null
        # explicit "Open with Fiji" context-menu entry
        $verb = "$classes\SystemFileAssociations\$ext\shell\$VerbKey"
        New-Item -Path "$verb\command" -Force | Out-Null
        Set-ItemProperty -Path $verb -Name "(default)" -Value "Open with Fiji"
        Set-ItemProperty -Path $verb -Name "Icon" -Value "$IconPath,0"
        Set-ItemProperty -Path "$verb\command" -Name "(default)" -Value $cmd
    }
}

function Unregister-FileAssociations {
    $classes = "HKCU:\Software\Classes"
    Remove-Item -Path "$classes\$ProgId" -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem "$classes\SystemFileAssociations" -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-Item -Path (Join-Path $_.PSPath "shell\$VerbKey") -Recurse -Force -ErrorAction SilentlyContinue
    }
    Get-ChildItem $classes -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -like ".*" } | ForEach-Object {
        $owp = Join-Path $_.PSPath "OpenWithProgids"
        if (Test-Path $owp) { Remove-ItemProperty -Path $owp -Name $ProgId -ErrorAction SilentlyContinue }
    }
}

# ---------------------------------------------------------------------------------------------
# Script run inside the distribution as root (written with LF line endings).
# Arguments: MODE(dedicated|existing) FIJI_URL LINUX_USER WIN_HOME UI_SCALE REINSTALL CUDA ICON_OUT
#            FIJI_UPDATE BACMMAN
# ---------------------------------------------------------------------------------------------
$ProvisionScript = @'
#!/bin/bash
set -euo pipefail
MODE="$1"; FIJI_URL="$2"; LUSER="$3"; WIN_HOME="$4"; UI_SCALE="$5"; REINSTALL="$6"; CUDA="$7"; ICON_OUT="$8"
FIJI_UPDATE="$9"; BACMMAN="${10}"
export DEBIAN_FRONTEND=noninteractive
command -v apt-get >/dev/null || { echo "This distribution has no apt-get (only Ubuntu/Debian are supported)." >&2; exit 1; }
# finish package installations left half-done by an interrupted previous run
dpkg --configure -a || true

# cuDNN 9 present in the linker cache? (no 'grep -q' in a pipe: with pipefail, the SIGPIPE it
# causes to ldconfig would make the test fail even when the library is found)
has_cudnn9() { [ -n "$(ldconfig -p | grep 'libcudnn.so.9')" ]; }

if [ "$MODE" = "dedicated" ]; then
  echo "--- creating user $LUSER"
  id "$LUSER" >/dev/null 2>&1 || useradd -m -s /bin/bash "$LUSER"
  cat > /etc/wsl.conf <<EOF
[boot]
systemd=false
[user]
default=$LUSER
[interop]
enabled=true
appendWindowsPath=false
EOF
fi
id "$LUSER" >/dev/null 2>&1 || { echo "Linux user $LUSER does not exist" >&2; exit 1; }
LHOME=$(getent passwd "$LUSER" | cut -d: -f6)

echo "--- installing system packages"
apt-get update -q
PKGS="ca-certificates curl unzip fontconfig fonts-dejavu-core fonts-liberation libfreetype6
      libx11-6 libxext6 libxrender1 libxtst6 libxi6 libxrandr2 libxinerama1 libxcursor1
      libgl1 libgl1-mesa-dri libglu1-mesa libasound2t64 libgtk-3-0t64"
# t64 package names are Ubuntu >= 24.04; fall back to the older names otherwise
apt-get install -y -q --no-install-recommends $PKGS || \
  apt-get install -y -q --no-install-recommends ${PKGS//t64/}
apt-get install -y -q --no-install-recommends wslu || true   # wslview: opens links in the Windows browser

if [ "$REINSTALL" = "1" ] || [ ! -d /opt/fiji/Fiji ]; then
  echo "--- downloading Fiji from $FIJI_URL"
  tmp=$(mktemp -d)
  curl -fL --retry 3 --progress-bar -o "$tmp/fiji.zip" "$FIJI_URL"
  if curl -fsL -o "$tmp/fiji.sha256" "$FIJI_URL.sha256"; then
    echo "$(cut -d' ' -f1 "$tmp/fiji.sha256")  $tmp/fiji.zip" | sha256sum -c -
  else
    echo "(no checksum file available, skipping verification)"
  fi
  echo "--- extracting"
  rm -rf /opt/fiji.new && mkdir -p /opt/fiji.new
  unzip -q "$tmp/fiji.zip" -d /opt/fiji.new
  rm -rf /opt/fiji && mv /opt/fiji.new /opt/fiji
  rm -rf "$tmp"
fi
FIJI_DIR=/opt/fiji/Fiji
[ -d "$FIJI_DIR" ] || FIJI_DIR=$(find /opt/fiji -mindepth 1 -maxdepth 1 -type d -print -quit)
LAUNCHER=""
for l in fiji-linux-x64 ImageJ-linux64 fiji; do
  if [ -x "$FIJI_DIR/$l" ]; then LAUNCHER="$FIJI_DIR/$l"; break; fi
done
[ -n "$LAUNCHER" ] || { echo "Fiji launcher not found in $FIJI_DIR" >&2; exit 1; }
# the user must own Fiji so that the built-in updater works
chown -R "$LUSER:" /opt/fiji

if [ "$CUDA" = "1" ]; then
  if [ -x /usr/local/cuda-12.5/bin/nvcc ] && has_cudnn9; then
    echo "--- CUDA 12.5 and cuDNN 9 already installed"
  else
    # NVIDIA apt repository matching the distribution (debian12 also works on Ubuntu 24.04)
    . /etc/os-release
    case "$ID-${VERSION_ID:-}" in
      ubuntu-20.04) REPO=ubuntu2004 ;;
      ubuntu-22.04) REPO=ubuntu2204 ;;
      *)            REPO=debian12 ;;
    esac
    echo "--- installing CUDA toolkit 12.5 and cuDNN 9 (repository: $REPO, ~6 GB)"
    tmp=$(mktemp -d)
    curl -fL --retry 3 -o "$tmp/cuda-keyring.deb" \
      "https://developer.download.nvidia.com/compute/cuda/repos/$REPO/x86_64/cuda-keyring_1.1-1_all.deb"
    dpkg -i "$tmp/cuda-keyring.deb"
    rm -rf "$tmp"
    apt-get update -q
    # toolkit only: in WSL the driver is provided by Windows (/usr/lib/wsl/lib), never install cuda-drivers
    apt-get install -y -q cuda-toolkit-12-5
    apt-get install -y -q cudnn9-cuda-12 || apt-get install -y -q cudnn-cuda-12
  fi
  # environment for interactive shells (Fiji itself gets it from /usr/local/bin/fiji-wsl)
  if ! grep -q '# CUDA 12.5 (fiji-wsl)' "$LHOME/.bashrc" 2>/dev/null; then
    cat >> "$LHOME/.bashrc" <<'EOF'
# CUDA 12.5 (fiji-wsl)
export PATH=/usr/local/cuda-12.5/bin:$PATH
export LD_LIBRARY_PATH=/usr/local/cuda-12.5/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
EOF
    chown "$LUSER:" "$LHOME/.bashrc"
  fi
  if [ -x /usr/lib/wsl/lib/nvidia-smi ]; then
    /usr/lib/wsl/lib/nvidia-smi -L || echo "WARNING: nvidia-smi could not access the GPU"
  else
    echo "WARNING: /usr/lib/wsl/lib/nvidia-smi not found: is the NVIDIA driver installed on Windows?"
  fi
fi
CUDA_HOME=""
for c in /usr/local/cuda-12.5 /usr/local/cuda; do
  if [ -d "$c/lib64" ]; then CUDA_HOME="$c"; break; fi
done

# ---- Fiji update and BACMMAN update sites (command-line updater, run as the Fiji owner) ----
fiji_cli() { runuser -u "$LUSER" -- env HOME="$LHOME" "$LAUNCHER" --update "$@"; }
add_site() {
  local url="https://sites.imagej.net/$1/"
  fiji_cli add-update-site "$1" "$url" || fiji_cli edit-update-site "$1" "$url" || \
    echo "WARNING: could not activate update site $1"
}
# Runs the updater until nothing is left to update. Several passes are needed: downloaded files are
# only applied when the launcher starts again, the updater can update itself, and updated components
# can bring new dependencies.
fiji_update_all() {
  local pass n
  for pass in 1 2 3 4 5 6; do
    echo "    updater pass $pass"
    fiji_cli update || echo "WARNING: the Fiji updater reported an error"
    # files that can still be updated (lines starting with a path like jars/xxx.jar);
    # starting the launcher for this listing also applies the files downloaded by the previous pass
    n=$(fiji_cli list-updateable 2>/dev/null | grep -cE '^[[:space:]]*[[:alnum:]_.-]+/[^[:space:]]+' || true)
    n=${n:-0}
    echo "    $n file(s) still to update"
    # at least 2 passes, even if the listing command is not supported by this updater version
    if [ "$pass" -ge 2 ] && [ "$n" = "0" ]; then return 0; fi
  done
  echo "WARNING: Fiji still has pending updates: run Help > Update... in Fiji"
}
if [ "$FIJI_UPDATE" = "1" ] || [ "$BACMMAN" = "1" ]; then
  echo "--- updating Fiji"
  fiji_update_all
fi
if [ "$BACMMAN" = "1" ]; then
  # GPU TensorFlow needs CUDA 12 + cuDNN 9 (installed now with -Cuda, or already present)
  if [ -n "$CUDA_HOME" ] && compgen -G "$CUDA_HOME/lib64/libcudart.so.12*" >/dev/null \
     && has_cudnn9; then
    TF_SITE=BACMMAN-TF2-GPU
  else
    TF_SITE=BACMMAN-TF2
  fi
  echo "--- activating update sites BACMMAN and $TF_SITE"
  # only one TensorFlow site may be active (also drop the legacy BACMMAN-DL sites)
  for s in BACMMAN-TF2 BACMMAN-TF2-GPU BACMMAN-DL BACMMAN-DL-GPU; do
    [ "$s" = "$TF_SITE" ] || fiji_cli remove-update-site "$s" >/dev/null 2>&1 || true
  done
  add_site BACMMAN
  add_site "$TF_SITE"
  echo "--- installing BACMMAN and $TF_SITE"
  fiji_update_all
  fiji_cli list-update-sites || true   # starting the launcher applies the last pending files
  # the CPU and GPU TensorFlow native libraries must not coexist (e.g. after switching)
  if [ "$TF_SITE" = "BACMMAN-TF2-GPU" ]; then
    rm -f "$FIJI_DIR"/jars/linux64/tensorflow-core-native-*-linux-x86_64.jar
    TF_JAR="$FIJI_DIR/jars/linux64/tensorflow-core-native-*-linux-x86_64-gpu.jar"
  else
    rm -f "$FIJI_DIR"/jars/linux64/tensorflow-core-native-*-linux-x86_64-gpu.jar
    TF_JAR="$FIJI_DIR/jars/linux64/tensorflow-core-native-*-linux-x86_64.jar"
  fi
  if compgen -G "$FIJI_DIR/plugins/BACMMAN/bacmman-core-*.jar" >/dev/null; then echo "BACMMAN: installed"
  else echo "WARNING: BACMMAN was not installed: in Fiji, use Help > Update... > Manage update sites > BACMMAN"; fi
  if compgen -G "$TF_JAR" >/dev/null; then echo "TensorFlow ($TF_SITE): installed"
  else echo "WARNING: TensorFlow was not installed: in Fiji, use Help > Update... > Manage update sites > $TF_SITE"; fi
fi

cat > /etc/fiji-wsl.conf <<EOF
FIJI_LAUNCHER="$LAUNCHER"
FIJI_WIN_HOME="$WIN_HOME"
FIJI_UI_SCALE="$UI_SCALE"
FIJI_CUDA_HOME="$CUDA_HOME"
EOF

cat > /usr/local/bin/fiji-wsl <<'EOF'
#!/bin/bash
# Starts Fiji under WSLg. Windows paths (C:\..., \\server\share) are converted to Linux paths.
. /etc/fiji-wsl.conf
LOG="$HOME/.cache/fiji-wsl.log"; mkdir -p "$(dirname "$LOG")"
# WSLg may need a few seconds to come up when the distribution has just started
for _ in $(seq 1 50); do [ -e /tmp/.X11-unix/X0 ] && break; sleep 0.2; done
export DISPLAY="${DISPLAY:-:0}"
if [ -n "$FIJI_UI_SCALE" ] && [ "$FIJI_UI_SCALE" != "1" ]; then
  export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:-} -Dsun.java2d.uiScale=$FIJI_UI_SCALE"
fi
if [ -n "${FIJI_CUDA_HOME:-}" ] && [ -d "$FIJI_CUDA_HOME" ]; then
  export CUDA_HOME="$FIJI_CUDA_HOME"
  export PATH="$FIJI_CUDA_HOME/bin:$PATH"
  export LD_LIBRARY_PATH="$FIJI_CUDA_HOME/lib64:/usr/lib/wsl/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
args=()
for a in "$@"; do
  if [[ "$a" =~ ^[A-Za-z]:[\\/] || "$a" == '\\'* ]]; then args+=("$(wslpath -u "$a")"); else args+=("$a"); fi
done
if [ -d "$FIJI_WIN_HOME" ]; then cd "$FIJI_WIN_HOME"; else cd "$HOME"; fi
exec "$FIJI_LAUNCHER" "${args[@]}" >>"$LOG" 2>&1
EOF
chmod 755 /usr/local/bin/fiji-wsl

# convenience link to the Windows profile folder (dedicated distribution only: do not clutter user homes)
if [ "$MODE" = "dedicated" ] && [ -d "$WIN_HOME" ] && [ ! -e "$LHOME/Windows" ]; then
  ln -s "$WIN_HOME" "$LHOME/Windows" && chown -h "$LUSER:" "$LHOME/Windows"
fi

for icon in "$FIJI_DIR/images/icon.png" "$FIJI_DIR/images/icon-flat.png"; do
  if [ -f "$icon" ]; then cp "$icon" "$ICON_OUT"; break; fi
done
echo "--- provisioning done (launcher: $LAUNCHER, CUDA: ${CUDA_HOME:-none})"
'@

# Previous installation (if any)
$saved = Get-ItemProperty $RegRoot -ErrorAction SilentlyContinue

# =============================================================================================
# Uninstall
# =============================================================================================
if ($Uninstall) {
    $target = $DistroName
    $created = $false
    if ($saved) {
        if ($saved.DistroName) { $target = $saved.DistroName }
        $created = ($saved.CreatedDistro -eq 1)
    }
    if (-not $Force) {
        $what = if ($created) { "the WSL distribution '$target' (including Fiji, its plugins, settings and CUDA)" } `
                else { "Fiji from WSL distribution '$target' and its Windows integration (the distribution itself and CUDA are kept)" }
        if (-not (Read-YesNo "This will permanently remove $what. Continue?" $false)) { Write-Host "Cancelled."; exit 0 }
    }
    Write-Step "Removing shortcuts and registry entries"
    Remove-Item $StartMenuLnk, $DesktopLnk -Force -ErrorAction SilentlyContinue
    Unregister-FileAssociations
    Remove-Item $UninstallKey -Recurse -Force -ErrorAction SilentlyContinue
    if ((Get-WslDistros) -contains $target) {
        if ($created) {
            Write-Step "Unregistering WSL distribution '$target'"
            $null = Invoke-Native -Activity "Unregistering '$target'" -Exe "wsl.exe" -Arguments @("--unregister", $target)
        } else {
            Write-Step "Removing Fiji from WSL distribution '$target'"
            $null = Invoke-Native -Activity "Removing Fiji" -Exe "wsl.exe" `
                -Arguments @("-d", $target, "-u", "root", "--", "rm", "-rf", "/opt/fiji", "/usr/local/bin/fiji-wsl", "/etc/fiji-wsl.conf")
        }
    }
    Remove-Item $RegRoot -Recurse -Force -ErrorAction SilentlyContinue
    # this script may be running from InstallDir: delete it once we have exited
    if (Test-Path $InstallDir) {
        Start-Process cmd.exe -ArgumentList "/c timeout /t 2 >nul & rmdir /s /q `"$InstallDir`"" -WindowStyle Hidden
    }
    Write-Host "Fiji (WSL) has been uninstalled." -ForegroundColor Green
    exit 0
}

# =============================================================================================
# Install: WSL itself
# =============================================================================================
Write-Step "Checking Windows and WSL"
$build = [Environment]::OSVersion.Version.Build
if ($build -lt 19044) {
    Fail "Windows build $build is too old for WSLg (GUI apps). Windows 10 21H2 (19044) or Windows 11 is required."
}
if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { Fail "wsl.exe not found. Please update Windows." }

if (Test-AdminPromptOpen) {
    # e.g. left over from a previous, interrupted run of this installer
    Wait-WslUpdateFinished -idleSec 3
}
Write-Host "    (the first WSL command can take a minute while the WSL service starts)"
$r = Invoke-Native -Activity "Checking WSL status" -Exe "wsl.exe" -Arguments @("--status") -TimeoutSec 300
if ($r.ExitCode -eq -1) { Fail "WSL did not answer within 5 minutes. Restart Windows and try again." }
if ($r.ExitCode -ne 0) {
    Write-Step "WSL is not installed: installing it (administrator rights required, a separate window opens)"
    $code = (Invoke-Native -Activity "Installing WSL" -Exe "wsl.exe" -Arguments @("--install", "--no-distribution") -Elevated).ExitCode
    if ($code -ne 0) { $code = (Invoke-Native -Activity "Installing WSL" -Exe "wsl.exe" -Arguments @("--install") -Elevated).ExitCode }
    if ($code -ne 0) { Fail "WSL installation failed (exit code $code). Make sure virtualization is enabled in the BIOS." }
    Write-Host ""
    Write-Host "WSL has been installed. Please RESTART Windows, then run this installer again." -ForegroundColor Green
    exit 0
}

# The Store version of WSL (the one that supports 'wsl --version') is required for WSLg on Windows 10
$r = Invoke-Native -Activity "Checking WSL version" -Exe "wsl.exe" -Arguments @("--version") -TimeoutSec 120
if ($r.ExitCode -ne 0) {
    Write-Step "Updating WSL to the Store version (needed for GUI apps; administrator rights required)"
    $null = Invoke-Native -Activity "Updating WSL (can take several minutes)" -Exe "wsl.exe" -Arguments @("--update") -Elevated
    Wait-WslUpdateFinished
    $r = Invoke-Native -Activity "Checking WSL version" -Exe "wsl.exe" -Arguments @("--version") -TimeoutSec 120
    if ($r.ExitCode -ne 0) { Fail "Could not update WSL. Run 'wsl --update' in an administrator terminal, then retry." }
} elseif ($Quiet -or (Read-YesNo "    Check for WSL updates now? (recommended, can take several minutes)" $true)) {
    # best effort: keeps WSLg recent (quick when already up to date, but can take minutes otherwise)
    Write-Host "    If Windows asks for administrator rights, accept: the installer waits for the update to finish."
    $u = Invoke-Native -Activity "Updating WSL if needed (can take several minutes)" -Exe "wsl.exe" -Arguments @("--update") -TimeoutSec 900
    Wait-WslUpdateFinished
    if ($u.ExitCode -ne 0) { Write-Warn "WSL update skipped (exit code $($u.ExitCode)); continuing with the installed version." }
    else { $r = Invoke-Native -Activity "Checking WSL version" -Exe "wsl.exe" -Arguments @("--version") -TimeoutSec 120 }
}
$wslVersionLine = ($r.Output -split "`r?`n" | Where-Object { $_ -match "WSL" } | Select-Object -First 1)
if ($wslVersionLine) { Write-Host "    $($wslVersionLine.Trim())" }

# =============================================================================================
# Install: choose the target distribution
# =============================================================================================
$distros = Get-WslDistros
$mode = $null
if ($ExistingDistro) {
    $mode = "existing"; $target = $ExistingDistro
} elseif ($Dedicated) {
    $mode = "dedicated"; $target = $DistroName
} elseif ($saved -and $saved.DistroName -and ($distros -contains $saved.DistroName)) {
    # re-run: keep the previous choice
    $target = $saved.DistroName
    $mode = if ($saved.CreatedDistro -eq 1) { "dedicated" } else { "existing" }
} elseif ($distros -contains $DistroName) {
    $mode = "dedicated"; $target = $DistroName
} else {
    $mode = "dedicated"; $target = $DistroName
    $candidates = @($distros | Where-Object { $_ -match "^(Ubuntu|Debian)" })
    if ($candidates.Count -gt 0 -and -not $Quiet) {
        Write-Host ""
        Write-Host "Where should Fiji be installed?"
        Write-Host "  [1] In a separate 'Fiji' environment (recommended: isolated, fully removed on uninstall, ~1.5 GB extra)"
        for ($i = 0; $i -lt $candidates.Count; $i++) {
            Write-Host ("  [{0}] In your existing '{1}' distribution (Fiji runs as its default user; its settings are not modified)" -f ($i + 2), $candidates[$i])
        }
        $choice = Read-Host "Choice [1]"
        $n = 0
        if ([int]::TryParse($choice, [ref]$n) -and $n -ge 2 -and $n -le $candidates.Count + 1) {
            $mode = "existing"; $target = $candidates[$n - 2]
        }
    }
}

if ($mode -eq "existing") {
    if ($distros -notcontains $target) { Fail "WSL distribution '$target' not found. Installed: $($distros -join ', ')" }
    if ((Get-WslDistroVersion $target) -ne 2) {
        Fail "'$target' is a WSL1 distribution: GUI apps need WSL2. Convert it with: wsl --set-version $target 2"
    }
    $r = Invoke-Native -Activity "Starting '$target'" -Exe "wsl.exe" -Arguments @("-d", $target, "--", "id", "-un") -TimeoutSec 300
    $linuxUser = ($r.Output -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
    if ($linuxUser) { $linuxUser = $linuxUser.Trim() }
    if (-not $linuxUser -or $linuxUser -eq "root") {
        Fail ("The default user of '$target' is root (its first-launch setup was not completed). " +
              "Open '$target' from the Start menu once and create your user, then run this installer again.")
    }
    Write-Step "Installing into existing distribution '$target' (user: $linuxUser)"
}

# =============================================================================================
# Install: CUDA choice
# =============================================================================================
$installCuda = $false
$gpu = Get-NvidiaGpu
if ($Cuda) {
    $installCuda = $true
} elseif (-not $NoCuda -and $saved -and $saved.Cuda -eq 1 -and $saved.DistroName -eq $target) {
    $installCuda = $true   # re-run: CUDA was installed before (only its environment is refreshed)
} elseif (-not $NoCuda -and -not $Quiet -and $gpu) {
    Write-Host ""
    Write-Host "NVIDIA GPU detected: $($gpu.Name)"
    $installCuda = Read-YesNo "Install CUDA 12.5 + cuDNN 9 for GPU deep learning (e.g. BACMMAN/TensorFlow, ~6 GB)?" $false
}
if ($installCuda) {
    if (-not $gpu) {
        Write-Warn "No NVIDIA GPU detected on Windows: CUDA will be installed but cannot be used."
    } elseif ($gpu.Driver -and $gpu.Driver -lt $MinCudaDriver) {
        Write-Warn "NVIDIA driver $($gpu.Driver) is older than $MinCudaDriver, required by CUDA 12.5. Update it from https://www.nvidia.com/drivers (on Windows; do not install a Linux driver)."
    }
}

# =============================================================================================
# Install: dedicated distribution
# =============================================================================================
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
New-Item -Path $RegRoot -Force | Out-Null

if ($mode -eq "dedicated") {
    $linuxUser = Get-LinuxUserName
    if ($distros -notcontains $target) {
        Write-Step "Creating WSL distribution '$target' (Ubuntu 24.04)"
        $tarball = Join-Path $InstallDir $RootfsName
        & curl.exe -fL --retry 3 --progress-bar -o $tarball "$RootfsBaseUrl/$RootfsName"
        if ($LASTEXITCODE -ne 0) { Fail "Download of $RootfsBaseUrl/$RootfsName failed." }
        try {
            $sums = (& curl.exe -fsL "$RootfsBaseUrl/SHA256SUMS") -split "`n"
            $expected = ($sums | Where-Object { $_ -match [regex]::Escape($RootfsName) } | Select-Object -First 1) -split "\s+" | Select-Object -First 1
            if ($expected) {
                Write-Host "    Verifying checksum..."
                $actual = (Get-FileHash $tarball -Algorithm SHA256).Hash
                if ($actual -ne $expected.ToUpper()) { Remove-Item $tarball -Force; Fail "Checksum mismatch for $RootfsName." }
            }
        } catch { Write-Warn "Could not verify the rootfs checksum: $_" }
        $r = Invoke-Native -Activity "Creating the WSL distribution" -Exe "wsl.exe" `
            -Arguments @("--import", $target, (Join-Path $InstallDir "disk"), $tarball, "--version", "2")
        Remove-Item $tarball -Force -ErrorAction SilentlyContinue
        if ($r.ExitCode -ne 0) {
            Write-Host $r.Output
            Fail "wsl --import failed. Is virtualization (VT-x/AMD-V) enabled in the BIOS?"
        }
        Set-ItemProperty -Path $RegRoot -Name CreatedDistro -Value 1 -Type DWord
    } else {
        Write-Step "Using dedicated WSL distribution '$target'"
        if (-not ($saved -and $saved.DistroName -eq $target)) {
            Set-ItemProperty -Path $RegRoot -Name CreatedDistro -Value 1 -Type DWord
        }
    }
} else {
    Set-ItemProperty -Path $RegRoot -Name CreatedDistro -Value 0 -Type DWord
}
Set-ItemProperty -Path $RegRoot -Name DistroName -Value $target

# =============================================================================================
# Install: Fiji (+ CUDA) inside the distribution
# =============================================================================================
Write-Step "Installing Fiji inside '$target' (this downloads ~700 MB the first time)"
if ($UiScale -le 0) { $UiScale = Get-WindowsUiScale }
# integer scale only: fractional scales make Java redraw windows through a slow path
# (< 1.5 -> 1, [1.5, 2.5) -> 2, ...)
$UiScale = [Math]::Max(1, [Math]::Floor($UiScale + 0.5))
$uiScaleStr = ([int]$UiScale).ToString([Globalization.CultureInfo]::InvariantCulture)
$provisionWin = Join-Path $InstallDir "provision.sh"
[IO.File]::WriteAllText($provisionWin, ($ProvisionScript -replace "`r`n", "`n"), (New-Object Text.UTF8Encoding $false))
$pngWin = Join-Path $InstallDir "fiji.png"
$reinstall = if ($ReinstallFiji) { "1" } else { "0" }
$cudaArg = if ($installCuda) { "1" } else { "0" }
$updateArg = if ($NoFijiUpdate) { "0" } else { "1" }
$bacmmanArg = if ($NoBacmman) { "0" } else { "1" }
if (-not $NoBacmman) {
    Write-Host "    Fiji will be updated, then BACMMAN installed with TensorFlow (GPU version if CUDA 12 + cuDNN 9 are available, CPU otherwise)."
}
# a WSL update installing in the background (started by Windows or by an earlier wsl.exe call)
# would shut WSL down in the middle of the installation
Wait-WslUpdateFinished -idleSec 3
& wsl.exe -d $target -u root -- bash (ConvertTo-WslPath $provisionWin) `
    $mode $FijiUrl $linuxUser (ConvertTo-WslPath $env:USERPROFILE) $uiScaleStr $reinstall $cudaArg (ConvertTo-WslPath $pngWin) `
    $updateArg $bacmmanArg
if ($LASTEXITCODE -ne 0) {
    Fail ("Installation inside '$target' failed (see messages above). If the output stops abruptly, WSL was " +
          "restarted (e.g. by a WSL update): run the installer again, it resumes where it stopped.")
}
if ($installCuda) { Set-ItemProperty -Path $RegRoot -Name Cuda -Value 1 -Type DWord }
if ($mode -eq "dedicated") {
    # restart the distribution so that /etc/wsl.conf (default user) is taken into account
    $null = Invoke-Native -Activity "Restarting '$target'" -Exe "wsl.exe" -Arguments @("--terminate", $target) -TimeoutSec 120
}

# =============================================================================================
# Install: Windows integration
# =============================================================================================
Write-Step "Creating Windows shortcuts"
if (Test-Path $pngWin) {
    try { New-IcoFromPng $pngWin $IconPath } catch { Write-Warn "Could not create the icon: $_" }
}
$launcher = Get-Launcher
if (-not $launcher.Hidden) { Write-Warn "wslg.exe not found: Fiji will start with a minimized console window." }
New-Shortcut $StartMenuLnk $launcher $target
if (-not $NoDesktopShortcut) { New-Shortcut $DesktopLnk $launcher $target }
if (-not $NoFileAssociations) {
    Write-Step "Registering 'Open with Fiji' for: $($FileExtensions -join ' ')"
    Register-FileAssociations $launcher $target
}

# copy this script to InstallDir so that the uninstaller always works
$selfCopy = Join-Path $InstallDir "install-fiji-wsl.ps1"
if ($PSCommandPath -and ($PSCommandPath -ne $selfCopy)) { Copy-Item $PSCommandPath $selfCopy -Force }

Write-Step "Registering in 'Apps & features'"
New-Item -Path $UninstallKey -Force | Out-Null
$props = @{
    DisplayName     = $AppName
    Publisher       = "Fiji / ImageJ (installed in WSL: $target)"
    DisplayIcon     = "$IconPath,0"
    InstallLocation = $InstallDir
    UninstallString = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$selfCopy`" -Uninstall -InstallDir `"$InstallDir`""
    URLInfoAbout    = "https://fiji.sc"
}
foreach ($k in $props.Keys) { Set-ItemProperty -Path $UninstallKey -Name $k -Value $props[$k] }
Set-ItemProperty -Path $UninstallKey -Name NoModify -Value 1 -Type DWord
Set-ItemProperty -Path $UninstallKey -Name NoRepair -Value 1 -Type DWord

# sanity check: is WSLg running inside the distribution?
$r = Invoke-Native -Activity "Checking GUI support (WSLg)" -Exe "wsl.exe" `
    -Arguments @("-d", $target, "--", "test", "-e", "/mnt/wslg/.X11-unix/X0") -TimeoutSec 300
if ($r.ExitCode -ne 0) {
    Write-Warn "WSLg (GUI support) does not seem to be active. Run 'wsl --update' and 'wsl --shutdown', then retry."
}

Write-Host ""
Write-Host "Fiji has been installed in WSL distribution '$target'." -ForegroundColor Green
Write-Host "  - Start it from the Start menu or the desktop: '$AppName'"
Write-Host "  - Right-click an image > 'Open with Fiji' (Windows 11: 'Show more options')"
Write-Host "  - Your Windows files are under /mnt/c"
if ($installCuda) { Write-Host "  - CUDA 12.5 + cuDNN 9 installed; check the GPU with: wsl -d $target -- nvidia-smi" }
if (-not $NoBacmman) { Write-Host "  - BACMMAN: Plugins > BACMMAN > BACteria in Mother Machine ANalyzer" }
Write-Host "  - Update Fiji with Help > Update... ; uninstall from 'Apps & features'"
Write-Host "  - Java UI scale: $uiScaleStr (rerun with -UiScale <x> to change)"
Write-Host "  - WSL uses at most 50% of RAM by default; raise it in %USERPROFILE%\.wslconfig ([wsl2] memory=...)"
