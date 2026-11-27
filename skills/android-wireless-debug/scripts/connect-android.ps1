<#
.SYNOPSIS
Connects the paired Android phone over Wi-Fi, builds the Godot debug APK, installs it, and opens the app.

.DESCRIPTION
Order of work in a run with no options:
  1. Find adb, and start the adb server.
  2. Find the Godot project, its Android export preset, and the Godot executable.
  3. Connect the paired phone: -ConnectAddress if given, else mDNS discovery. When no
     phone connects, restart the adb server and wait longer for mDNS discovery.
  4. Make sure that exactly one device is connected.
  5. Warn when a Godot editor_settings file points to a different Android SDK.
  6. Export the debug APK with Godot in headless mode. Godot opens no window.
  7. Connect again if the phone disconnected during the export.
  8. Install the APK with "adb install -r", which keeps the app data on the phone.
  9. Open the app.

The script shows a pairing QR code only with -Pair. The QR code is made with the Python
package qrcode. The first QR pairing installs it into %LOCALAPPDATA%\android-wireless-debug\pylib.

The script never reads keyboard input. The last line of a good run is ANDROID WIRELESS DEBUG OK.

Exit codes:
  0   The run is complete.
  2   adb was not found.
  5   No paired phone connected, the connection failed after a good pairing, or
      -ConnectAddress is not IP:port.
  6   The QR pairing failed: no device scanned the code in time, or adb pair failed.
  7   More than one device is connected.
  8   Python, or the qrcode package, is not available.
  9   No Godot project, no usable Android export preset, or no package name.
  10  The Godot executable was not found.
  11  The Godot export failed.
  12  The APK install failed, or the APK does not exist with -NoBuild.
  13  The app did not open.

.PARAMETER ProjectPath
Optional. The Godot project folder, or its project.godot file. The default is the first
folder that contains project.godot, from the current folder up.

.PARAMETER Preset
Optional. The name of the Android export preset. The default is the first Android preset.

.PARAMETER GodotPath
Optional. The Godot editor executable (.exe). The default search order is: the GODOT
environment variable, godot on PATH, then the Steam libraries. The script reads the .exe
path from a .cmd or .bat wrapper and starts that .exe directly.

.PARAMETER ConnectAddress
Optional. IP address and port from the main Wireless debugging screen, for example
192.168.1.42:41567. Use it when mDNS discovery cannot find the paired phone.

.PARAMETER ConnectOnly
Connect the phone, and stop. No project, build, install, or launch.

.PARAMETER NoBuild
Install the APK from the last build, and do not export a new one.

.PARAMETER NoLaunch
Install the APK, but do not open the app.

.PARAMETER Pair
Show a pairing QR code on the PC first, wait for the phone to scan it, and pair. Then
continue with the other steps. Without -Pair, the script never shows a QR code.

.PARAMETER PairTimeoutSeconds
How long to wait for the phone to scan the QR code. The default is 180.

.PARAMETER DiscoverySeconds
How long to wait for mDNS discovery after the first connect attempt fails. The default is 30.

.PARAMETER BuildTimeoutSeconds
How long to wait for the Godot export. The default is 480.

.PARAMETER NoPrompt
Accepted for compatibility. The script never reads keyboard input.

.EXAMPLE
.\connect-android.ps1
.EXAMPLE
.\connect-android.ps1 -ConnectOnly
.EXAMPLE
.\connect-android.ps1 -NoBuild -ProjectPath C:\src\my-game
.EXAMPLE
.\connect-android.ps1 -Pair
#>
[CmdletBinding()]
param(
    [string]$ProjectPath = "",
    [string]$Preset = "",
    [string]$GodotPath = "",
    [string]$ConnectAddress = "",
    [switch]$ConnectOnly,
    [switch]$NoBuild,
    [switch]$NoLaunch,
    [switch]$Pair,
    [int]$PairTimeoutSeconds = 180,
    [int]$DiscoverySeconds = 30,
    [int]$BuildTimeoutSeconds = 480,
    [switch]$NoPrompt
)

$ErrorActionPreference = "Stop"
$AddressPattern = '^\d{1,3}(\.\d{1,3}){3}:\d{1,5}$'
$CacheDir = Join-Path $env:LOCALAPPDATA "android-wireless-debug"
$TempDir = Join-Path ([System.IO.Path]::GetTempPath()) "android-wireless-debug"

# The address of the connected phone. The script keeps it in memory for this run only.
$script:KnownAddress = ""
$script:Serial = ""
$script:SawAuth = $false
$script:ServerStarted = $false

# Out-Host, so the message prints even inside a function whose output is captured.
function Stop-Script([int]$Code, [string]$Message) {
    "ERROR ($Code): $Message" | Out-Host
    exit $Code
}

function Write-Line([string]$Text) {
    $Text | Out-Host
}

# ---------------------------------------------------------------- adb and devices

function Find-Adb {
    $onPath = Get-Command adb -ErrorAction SilentlyContinue
    if ($onPath) { return $onPath.Source }
    $roots = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, (Join-Path $env:LOCALAPPDATA "Android\Sdk"))
    foreach ($root in $roots) {
        if (-not $root) { continue }
        $candidate = Join-Path $root "platform-tools\adb.exe"
        if (Test-Path $candidate) { return $candidate }
    }
    return $null
}

function Invoke-Adb {
    # adb writes some results to stderr, so collect both streams as text.
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $out = & $script:Adb @args 2>&1 | ForEach-Object { "$_" }
    $ErrorActionPreference = $previous
    return ($out -join "`n")
}

## Returns one object per device line of "adb devices": Serial, State, Wireless, Line.
function Get-Devices {
    $lines = (Invoke-Adb devices -l) -split "`n" | Select-Object -Skip 1 | Where-Object { $_.Trim() -ne "" -and $_ -notmatch '^\*' }
    foreach ($line in $lines) {
        $parts = $line.Trim() -split '\s+'
        [pscustomobject]@{
            Serial   = $parts[0]
            State    = $parts[1]
            Wireless = ($parts[0] -match ':\d+$' -or $parts[0] -match '_adb-tls-connect')
            Line     = $line.Trim()
        }
    }
}

function Get-WirelessDevice {
    return @(Get-Devices | Where-Object { $_.Wireless -and $_.State -eq "device" })
}

## Returns the connect addresses that mDNS discovery reports.
function Get-MdnsAddresses([int]$Tries = 3) {
    for ($try = 0; $try -lt $Tries; $try++) {
        $found = @((Invoke-Adb mdns services) -split "`n" |
            Where-Object { $_ -match '_adb-tls-connect\._tcp' } |
            ForEach-Object { ($_.Trim() -split '\s+')[-1] } |
            Where-Object { $_ -match $AddressPattern })
        if ($found.Count -gt 0) { return $found }
        if ($try -lt $Tries - 1) { Start-Sleep -Seconds 1 }
    }
    return @()
}

## Connects to one address. Returns "ok", "auth" (not paired) or "failed", and prints the adb text.
function Connect-Address([string]$Address) {
    $text = Invoke-Adb connect $Address
    Write-Line "adb connect ${Address}: $text"
    if ($text -match '(?i)authenticat') { $script:SawAuth = $true; return "auth" }
    Start-Sleep -Milliseconds 500
    $state = Get-Devices | Where-Object { $_.Serial -eq $Address } | Select-Object -First 1
    if ($state -and $state.State -eq "device") { return "ok" }
    return "failed"
}

## Tries to get one connected wireless device. Returns $true when one is connected.
function Connect-Any([int]$Tries = 3) {
    if (@(Get-WirelessDevice).Count -gt 0) { return $true }
    $tried = @()
    foreach ($address in @($ConnectAddress, $script:KnownAddress)) {
        if (-not $address -or $tried -contains $address) { continue }
        $tried += $address
        if ((Connect-Address $address) -eq "ok") { return $true }
    }
    foreach ($address in (Get-MdnsAddresses $Tries)) {
        if ($tried -contains $address) { continue }
        if ((Connect-Address $address) -eq "ok") { return $true }
    }
    return (@(Get-WirelessDevice).Count -gt 0)
}

## Connects the paired phone without pairing. Restarts the adb server and waits for mDNS
## discovery when the first attempt fails. Stops with exit code 5 when no phone connects.
function Connect-Phone {
    if (Connect-Any) { return }
    if ($script:ServerStarted) {
        Write-Line "No device yet. The adb server started in this run. Waiting up to $DiscoverySeconds seconds for mDNS discovery."
    } else {
        Write-Line "No device. Restarting the adb server, and waiting up to $DiscoverySeconds seconds for mDNS discovery."
        Invoke-Adb kill-server | Out-Null
        Invoke-Adb start-server | Out-Null
        $script:ServerStarted = $true
    }
    $deadline = (Get-Date).AddSeconds($DiscoverySeconds)
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Seconds 2
        if (Connect-Any 1) { return }
    }
    $auth = ""
    if ($script:SawAuth) { $auth = " adb reached the phone, but this PC is not paired with it: run with -Pair." }
    Stop-Script 5 ("No paired phone connected.$auth Check these items: Wireless debugging is on, and the phone and the PC use the same Wi-Fi network. " +
        "Turn Wi-Fi on the phone off and on, and run again. If mDNS discovery still fails, run with -ConnectAddress <ip:port> from the Wireless debugging screen. " +
        "If this PC is not paired with the phone, run with -Pair.")
}

## Returns IP:port for a device serial, or "" when it is not known. A fresh adb server can miss
## the phone in mDNS discovery, but "adb connect IP:port" still reaches a paired phone.
function Get-DeviceAddress([string]$Serial) {
    if ($Serial -match $AddressPattern) { return $Serial }
    $instance = ($Serial -split '\._adb-tls-connect')[0]
    foreach ($line in ((Invoke-Adb mdns services) -split "`n")) {
        $parts = $line.Trim() -split '\s+'
        if ($parts.Count -ge 3 -and $parts[0] -eq $instance -and $parts[-1] -match $AddressPattern) { return $parts[-1] }
    }
    $match = [regex]::Match((Invoke-Adb -s $Serial shell ip -4 -o addr show wlan0), 'inet (\d{1,3}(?:\.\d{1,3}){3})')
    if (-not $match.Success) { return "" }
    $ip = $match.Groups[1].Value
    # Some phones do not report the port in service.adb.tls.port. The adb server on the PC has
    # an open TCP connection to the phone, and that connection shows the port.
    try {
        $serverIds = @(Get-Process adb -ErrorAction Stop | ForEach-Object { $_.Id })
        $connection = Get-NetTCPConnection -State Established -RemoteAddress $ip -ErrorAction Stop |
            Where-Object { $serverIds -contains $_.OwningProcess } | Select-Object -First 1
        if ($connection) { return "${ip}:$($connection.RemotePort)" }
    } catch { }
    $port = (Invoke-Adb -s $Serial shell getprop service.adb.tls.port).Trim()
    if ($port -match '^\d+$') { return "${ip}:$port" }
    return ""
}

## Makes sure that exactly one device is connected, and selects its serial. adb can list one
## device two times, by IP:port and by mDNS name, so count devices by their product, model and
## device fields.
function Select-Device {
    $devices = @(Get-Devices | Where-Object { $_.State -eq "device" })
    $unique = @($devices | Group-Object { ($_.Line -split '\s+' | Where-Object { $_ -match '^(product|model|device):' }) -join ' ' })
    if ($unique.Count -gt 1) {
        $devices | ForEach-Object { Write-Line "  $($_.Line)" }
        Stop-Script 7 "More than one device is connected. Disconnect the devices that you do not use, for example with 'adb disconnect <serial>'."
    }
    $byAddress = @($devices | Where-Object { $_.Serial -match $AddressPattern })
    if ($byAddress.Count -gt 0) { $device = $byAddress[0] } else { $device = $devices[0] }
    $script:Serial = $device.Serial
    $address = Get-DeviceAddress $device.Serial
    if ($address) {
        $script:KnownAddress = $address
    } else {
        Write-Line "NOTE: The address of the phone is not known. If the phone disconnects, only mDNS discovery can find it again."
    }
    return $device
}

# ---------------------------------------------------------------- QR pairing (-Pair only)

## Returns @(python exe, qrcode lib folder). Installs qrcode into the lib folder when necessary.
function Get-QrPython {
    $python = $null
    foreach ($name in @("python", "py")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { $python = $cmd.Source; break }
    }
    if (-not $python) { Stop-Script 8 "Python was not found. Install Python 3, then run the script again." }
    $lib = Join-Path $CacheDir "pylib"
    $check = "import sys; sys.path.insert(0, sys.argv[1]); import qrcode"
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $python -I -c $check $lib 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Line "Installing the qrcode package into $lib (one time only)."
        & $python -m pip install --quiet --disable-pip-version-check --target $lib "qrcode[pil]" 2>&1 | Out-Host
        & $python -I -c $check $lib 2>&1 | Out-Null
    }
    $ok = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = $previous
    if (-not $ok) { Stop-Script 8 "The qrcode package could not be installed. Run: $python -m pip install --target `"$lib`" `"qrcode[pil]`"" }
    return @($python, $lib)
}

function New-Secret([int]$Length) {
    $chars = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'.ToCharArray()
    $bytes = New-Object byte[] $Length
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    return -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })
}

## Shows a pairing QR code, waits for the device to scan it, and pairs.
function Invoke-QrPair {
    $python, $lib = Get-QrPython
    $name = "studio-" + (New-Secret 8)
    $password = New-Secret 12
    # The Microsoft Store Python redirects its writes under %LOCALAPPDATA% to a
    # private package folder, so the image goes to the temp folder, which it does not redirect.
    New-Item -ItemType Directory -Force $TempDir | Out-Null
    $png = Join-Path $TempDir "adb-pair.png"
    Remove-Item $png -ErrorAction SilentlyContinue
    $make = "import sys; sys.path.insert(0, sys.argv[1]); import qrcode; qrcode.make(sys.argv[2], box_size=12, border=4).save(sys.argv[3])"
    & $python -I -c $make $lib "WIFI:T:ADB;S:$name;P:$password;;" $png
    if (-not (Test-Path $png)) { Stop-Script 8 "The QR code image could not be made." }

    Start-Process $png
    Write-Line "QR: $png"
    Write-Line "Scan the QR code on the device: Wireless debugging > Pair device with QR code."

    $pattern = [regex]::Escape($name) + '\s+_adb-tls-pairing\._tcp\.?\s+(\d{1,3}(?:\.\d{1,3}){3}:\d{1,5})'
    $deadline = (Get-Date).AddSeconds($PairTimeoutSeconds)
    $address = ""
    while ((Get-Date) -lt $deadline -and -not $address) {
        $match = [regex]::Match((Invoke-Adb mdns services), $pattern)
        if ($match.Success) { $address = $match.Groups[1].Value } else { Start-Sleep -Seconds 2 }
    }
    Remove-Item $png -ErrorAction SilentlyContinue
    if (-not $address) {
        Stop-Script 6 "No device scanned the QR code in $PairTimeoutSeconds seconds. If the device did scan it, the network blocks mDNS: turn off AP or client isolation on the router, or use the phone hotspot."
    }
    $text = Invoke-Adb pair $address $password
    Write-Line "adb pair ${address}: $text"
    if ($text -notmatch '(?i)successfully paired') {
        Stop-Script 6 "adb pair failed. Run the script again with -Pair to get a new QR code."
    }
}

# ---------------------------------------------------------------- Godot editor settings check

## Warns when a Godot editor_settings file has an Android SDK path different from the adb SDK.
function Test-GodotSdkPath {
    $sdk = Split-Path (Split-Path $script:Adb -Parent) -Parent
    $folders = @(Join-Path $env:APPDATA "Godot")
    try {
        $steam = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -ErrorAction Stop).SteamPath
        if ($steam) { $folders += (Join-Path $steam "steamapps\common\Godot Engine\editor_data") }
    } catch { }
    $files = @($folders | Where-Object { Test-Path $_ } | ForEach-Object { Get-ChildItem $_ -Filter "editor_settings-*.tres" })
    if ($files.Count -eq 0) { return }
    $normal = { param($p) $p.Replace('\\', '\').Replace('/', '\').TrimEnd('\').ToLowerInvariant() }
    $want = & $normal $sdk
    $bad = 0
    foreach ($file in $files) {
        $match = Select-String -Path $file.FullName -Pattern '^export/android/android_sdk_path = "(.*)"$' | Select-Object -First 1
        $value = if ($match) { $match.Matches[0].Groups[1].Value } else { "" }
        if (-not $value) {
            Write-Line "WARNING: $($file.FullName) has no Android SDK path. Set Editor Settings > Export > Android > Android SDK Path to $sdk."
            $bad++
        } elseif ((& $normal $value) -ne $want) {
            Write-Line "WARNING: $($file.FullName) uses the Android SDK $value, but adb is in $sdk."
            $bad++
        }
    }
    if ($bad -eq 0) { Write-Line "Godot: all $($files.Count) editor_settings files use the Android SDK $sdk." }
}

# ---------------------------------------------------------------- Godot project and preset

## Reads a Godot .cfg or project.godot file into a hashtable of sections. Each section is a
## hashtable of key to value. The function removes the quotes of string values.
function Read-GodotConfig([string]$Path) {
    $sections = @{}
    $current = $null
    foreach ($line in [System.IO.File]::ReadAllLines($Path)) {
        if ($line -match '^\[([^\]]+)\]\s*$') {
            $current = @{}
            $sections[$Matches[1]] = $current
            continue
        }
        if ($null -eq $current -or $line -notmatch '^([^=\s]+)=(.*)$') { continue }
        $key = $Matches[1]
        $value = $Matches[2].Trim()
        if ($value -match '^"(.*)"$') { $value = $Matches[1].Replace('\"', '"').Replace('\\', '\') }
        $current[$key] = $value
    }
    return $sections
}

function Find-Project {
    if ($ProjectPath) {
        $folder = $ProjectPath
        if ((Test-Path -LiteralPath $folder -PathType Leaf) -and (Split-Path $folder -Leaf) -eq "project.godot") {
            $folder = Split-Path $folder -Parent
        }
        if (-not (Test-Path -LiteralPath (Join-Path $folder "project.godot"))) {
            Stop-Script 9 "No project.godot in '$ProjectPath'. Give -ProjectPath as the Godot project folder."
        }
        return (Resolve-Path -LiteralPath $folder).Path.TrimEnd('\')
    }
    $folder = (Get-Location -PSProvider FileSystem).Path
    while ($folder) {
        if (Test-Path -LiteralPath (Join-Path $folder "project.godot")) { return $folder.TrimEnd('\') }
        $parent = Split-Path $folder -Parent
        if (-not $parent -or $parent -eq $folder) { break }
        $folder = $parent
    }
    Stop-Script 9 "No Godot project was found in the current folder or its parents. Run the script from the project folder, or give -ProjectPath."
}

## Godot replaces $genname in the package name with the lowercase project name, without
## the characters that are not ASCII letters, digits or underscores.
function Get-GenName([string]$ProjectName) {
    $name = ""
    foreach ($c in $ProjectName.ToLowerInvariant().ToCharArray()) {
        if ($c -match '[a-z0-9_]') {
            if ($name -eq "" -and $c -match '[0-9]') { continue }
            $name += $c
        }
    }
    if (-not $name) { $name = "noname" }
    return $name
}

## Returns the Android preset: Name, Package, Apk.
function Get-AndroidPreset([string]$Project) {
    $projectConfig = Read-GodotConfig (Join-Path $Project "project.godot")
    $application = $projectConfig["application"]
    if (-not $application) { $application = @{} }
    $projectName = "" + $application["config/name"]

    $file = Join-Path $Project "export_presets.cfg"
    if (-not (Test-Path -LiteralPath $file)) {
        Stop-Script 9 "$Project has no export_presets.cfg. Add an Android export preset in Godot: Project > Export."
    }
    $cfg = Read-GodotConfig $file
    $android = @($cfg.Keys | Where-Object { $_ -match '^preset\.\d+$' } |
        Sort-Object { [int]($_ -replace '^preset\.', '') } |
        Where-Object { $cfg[$_]["platform"] -eq "Android" })
    if ($android.Count -eq 0) {
        Stop-Script 9 "export_presets.cfg in $Project has no Android preset. Add one in Godot: Project > Export."
    }
    if ($Preset) {
        $key = $android | Where-Object { $cfg[$_]["name"] -eq $Preset } | Select-Object -First 1
        if (-not $key) {
            $names = ($android | ForEach-Object { "'" + $cfg[$_]["name"] + "'" }) -join ", "
            Stop-Script 9 "No Android preset is named '$Preset'. The Android presets are: $names."
        }
    } else {
        $key = $android[0]
        if ($android.Count -gt 1) { Write-Line "NOTE: $($android.Count) Android presets exist. The script uses the first. Give -Preset to select a different one." }
    }
    $section = $cfg[$key]
    $options = $cfg["$key.options"]
    if (-not $options) { $options = @{} }
    $name = $section["name"]

    $package = "" + $options["package/unique_name"]
    $package = $package.Replace('$genname', (Get-GenName $projectName))
    if ($package -notmatch '^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$') {
        Stop-Script 9 "The preset '$name' has no valid package name ('$package'). Set Package > Unique Name in the export preset."
    }
    if ($options["gradle_build/export_format"] -eq "1") {
        Stop-Script 9 "The preset '$name' exports an Android App Bundle (AAB). adb install needs an APK. Set Gradle Build > Export Format to APK."
    }

    $exportPath = "" + $section["export_path"]
    if ($exportPath) {
        if (-not [System.IO.Path]::IsPathRooted($exportPath)) { $exportPath = Join-Path $Project $exportPath }
        $apk = [System.IO.Path]::GetFullPath($exportPath)
    } else {
        $base = "" + $options["package/name"]
        if (-not $base) { $base = $projectName }
        $base = ($base.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
        if (-not $base) { $base = "app" }
        $apk = Join-Path $Project "build\android\$base-debug.apk"
    }
    if ($apk -notmatch '(?i)\.apk$') {
        Stop-Script 9 "The export path of the preset '$name' is '$apk'. adb install needs a path that ends in .apk."
    }

    $features = "" + $application["config/features"]
    $version = [regex]::Match($features, '"(\d+\.\d+)"')
    return [pscustomobject]@{
        Name    = $name
        Package = $package
        Apk     = $apk
        Version = $(if ($version.Success) { $version.Groups[1].Value } else { "" })
    }
}

# ---------------------------------------------------------------- Godot executable and export

## Returns the .exe that a .cmd or .bat wrapper starts, or $null.
function Get-WrapperTarget([string]$Path) {
    $match = Select-String -LiteralPath $Path -Pattern '"([^"]+\.exe)"' | Select-Object -First 1
    if ($match) {
        $target = $match.Matches[0].Groups[1].Value
        if (Test-Path -LiteralPath $target -PathType Leaf) { return $target }
    }
    return $null
}

## Returns the .exe for a candidate path, or $null. Reads the .exe from a wrapper.
function Resolve-GodotCandidate([string]$Path) {
    if (-not $Path -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    if ($Path -match '(?i)\.(cmd|bat)$') { return (Get-WrapperTarget $Path) }
    if ($Path -match '(?i)\.exe$') { return (Resolve-Path -LiteralPath $Path).Path }
    return $null
}

function Find-Godot {
    if ($GodotPath) {
        $exe = Resolve-GodotCandidate $GodotPath
        if (-not $exe) { Stop-Script 10 "-GodotPath '$GodotPath' is not a Godot .exe, or a .cmd or .bat file that starts one." }
        return $exe
    }
    $candidates = @()
    if ($env:GODOT) { $candidates += $env:GODOT }
    $candidates += @(Get-Command -Name godot, godot4 -CommandType Application -ErrorAction SilentlyContinue | ForEach-Object { $_.Source })
    try {
        $steam = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -ErrorAction Stop).SteamPath
    } catch { $steam = $null }
    if ($steam) {
        $libraries = @($steam)
        $vdf = Join-Path $steam "steamapps\libraryfolders.vdf"
        if (Test-Path -LiteralPath $vdf) {
            $libraries += @(Select-String -LiteralPath $vdf -Pattern '"path"\s+"([^"]+)"' | ForEach-Object { $_.Matches[0].Groups[1].Value.Replace('\\', '\') })
        }
        foreach ($library in $libraries) {
            $candidates += (Join-Path $library "steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe")
        }
    }
    foreach ($candidate in $candidates) {
        $exe = Resolve-GodotCandidate $candidate
        if ($exe) { return $exe }
    }
    Stop-Script 10 "The Godot executable was not found. Give -GodotPath <path to the Godot .exe>, or set the GODOT environment variable."
}

## Starts the Godot .exe directly, hidden, with its output in log files. Returns Code, Out, Err.
## The script does not wait on output pipes, because a child process such as an adb server can
## keep a pipe open after Godot exits.
function Invoke-Godot([string]$Arguments, [string]$LogName, [int]$TimeoutSeconds) {
    New-Item -ItemType Directory -Force $TempDir | Out-Null
    $out = Join-Path $TempDir "$LogName.out.log"
    $err = Join-Path $TempDir "$LogName.err.log"
    $process = Start-Process -FilePath $script:Godot -ArgumentList $Arguments -WindowStyle Hidden `
        -RedirectStandardOutput $out -RedirectStandardError $err -PassThru
    $null = $process.Handle  # Keeps the handle, so that ExitCode is available after the exit.
    if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
        try { $process.Kill() } catch { }
        return [pscustomobject]@{ Code = $null; Out = $out; Err = $err }
    }
    return [pscustomobject]@{ Code = $process.ExitCode; Out = $out; Err = $err }
}

function Test-GodotVersion([string]$Want) {
    if (-not $Want) { return }
    $result = Invoke-Godot "--headless --version" "godot-version" 60
    $have = ""
    if (Test-Path -LiteralPath $result.Out) { $have = ((Get-Content -LiteralPath $result.Out) -join " ").Trim() }
    Write-Line "GODOT: $script:Godot ($have)"
    if ($have -and -not $have.StartsWith("$Want.")) {
        Write-Line "WARNING: The project uses Godot $Want, but the Godot executable is version $have. Give -GodotPath to select a different executable."
    }
}

function Invoke-Build($Target, [string]$Project) {
    $folder = Split-Path $Target.Apk -Parent
    New-Item -ItemType Directory -Force $folder | Out-Null
    $start = Get-Date
    Write-Line "Exporting the debug APK with the preset '$($Target.Name)'. This can take some minutes."
    $arguments = "--headless --path `"$Project`" --export-debug `"$($Target.Name)`" `"$($Target.Apk)`""
    $result = Invoke-Godot $arguments "godot-export" $BuildTimeoutSeconds
    $fresh = (Test-Path -LiteralPath $Target.Apk) -and ((Get-Item -LiteralPath $Target.Apk).LastWriteTime -ge $start.AddSeconds(-2))
    if ($null -eq $result.Code -or $result.Code -ne 0 -or -not $fresh) {
        foreach ($log in @($result.Err, $result.Out)) {
            if (Test-Path -LiteralPath $log) {
                Get-Content -LiteralPath $log | Where-Object { $_ -match '(?i)error|fail|missing|template|keystore' } |
                    Select-Object -Last 15 | ForEach-Object { Write-Line "  $_" }
            }
        }
        $reason = "exit code $($result.Code)"
        if ($null -eq $result.Code) { $reason = "no exit in $BuildTimeoutSeconds seconds" }
        elseif ($result.Code -eq 0) { $reason = "Godot made no new APK" }
        Stop-Script 11 "The Godot export failed ($reason). The full logs are $($result.Out) and $($result.Err)."
    }
    Write-Line "BUILD: $($Target.Apk)"
}

# ---------------------------------------------------------------- install and launch

function Install-Apk([string]$Apk) {
    if (-not (Test-Path -LiteralPath $Apk)) {
        Stop-Script 12 "The APK $Apk does not exist. Run without -NoBuild to build it."
    }
    Write-Line "Installing $Apk on $script:Serial."
    $text = Invoke-Adb -s $script:Serial install -r $Apk
    if ($text -notmatch '(?m)^Success') {
        ($text -split "`n") | Select-Object -Last 5 | ForEach-Object { Write-Line "  $_" }
        $hint = ""
        if ($text -match 'INSTALL_FAILED_UPDATE_INCOMPATIBLE') {
            $hint = " The app on the phone has a different signature. Only an uninstall fixes this, and an uninstall deletes the app data on the phone. Ask the user before an uninstall."
        }
        Stop-Script 12 "adb install failed.$hint"
    }
    Write-Line "INSTALL: Success ($script:Serial)"
}

function Start-App([string]$Package) {
    $text = Invoke-Adb -s $script:Serial shell monkey -p $Package -c android.intent.category.LAUNCHER 1
    if ($text -notmatch 'Events injected:\s*1') {
        ($text -split "`n") | Select-Object -Last 5 | ForEach-Object { Write-Line "  $_" }
        Stop-Script 13 "The app $Package did not open. Make sure that the APK has a launcher activity."
    }
    Start-Sleep -Seconds 3
    $appPid = (Invoke-Adb -s $script:Serial shell pidof $Package).Trim()
    if ($appPid -match '^\d+') {
        Write-Line "LAUNCH: $Package is running (pid $appPid)."
    } else {
        Write-Line "WARNING: $Package opened, but it is not running after 3 seconds. The app possibly stopped at startup. Read 'adb logcat' for the cause."
    }
}

# ================================================================ main

# 1. Find adb, and start the adb server.
$script:Adb = Find-Adb
if (-not $script:Adb) {
    Stop-Script 2 "adb was not found. Install Android SDK Platform-Tools, or put adb on PATH, or set ANDROID_HOME."
}
Write-Line "adb: $script:Adb"
$startText = Invoke-Adb start-server
$script:ServerStarted = ($startText -match '(?i)daemon started')
if ($script:ServerStarted) { Write-Line "The adb server was not running. The script started it." }

if ($ConnectAddress -and $ConnectAddress -notmatch $AddressPattern) {
    Stop-Script 5 "The connect address '$ConnectAddress' is not in the form IP:port."
}

# 2. Find the project, the preset and Godot before the connection, so that these errors come fast.
$doBuild = -not $ConnectOnly -and -not $NoBuild
if (-not $ConnectOnly) {
    $project = Find-Project
    $target = Get-AndroidPreset $project
    Write-Line "PROJECT: $project"
    Write-Line "PRESET: $($target.Name) ($($target.Package))"
    Write-Line "APK: $($target.Apk)"
    if ($doBuild) {
        $script:Godot = Find-Godot
        Test-GodotVersion $target.Version
    }
}

# 3. Pair only when -Pair is given. Then connect the paired phone.
if ($Pair) {
    Write-Line "Starting QR pairing (-Pair)."
    Invoke-QrPair
    # adb often connects by itself after the pairing.
    Write-Line "Waiting up to $DiscoverySeconds seconds for the paired phone to connect."
    $connected = $false
    $deadline = (Get-Date).AddSeconds($DiscoverySeconds)
    while ((Get-Date) -lt $deadline -and -not $connected) {
        Start-Sleep -Seconds 2
        $connected = Connect-Any 1
    }
    if (-not $connected) {
        Stop-Script 5 ("The pairing worked, but the connection failed. Turn Wi-Fi on the phone off and on, and run the script again without -Pair. " +
            "If it fails again, give -ConnectAddress from the main Wireless debugging screen.")
    }
} else {
    Connect-Phone
}

# 4. Make sure that exactly one device is connected.
$device = Select-Device
Write-Line "DEVICE: $($device.Line)"

# 5. Check the Godot editor settings.
Test-GodotSdkPath

if (-not $ConnectOnly) {
    # 6. Export the debug APK.
    if ($doBuild) { Invoke-Build $target $project }

    # 7. Godot can stop the adb server when it exits. Connect again if the phone is gone.
    if (@(Get-Devices | Where-Object { $_.State -eq "device" }).Count -eq 0) {
        Write-Line "The phone disconnected during the export. Godot probably stopped the adb server. Connecting again."
        # adb starts a new server for the next command, so a restart is not necessary.
        $script:ServerStarted = $true
        Connect-Phone
        $device = Select-Device
        Write-Line "DEVICE: $($device.Line)"
    } else {
        $device = Select-Device
    }

    # 8. Install with -r, which keeps the app data on the phone.
    Install-Apk $target.Apk

    # 9. Open the app.
    if (-not $NoLaunch) { Start-App $target.Package }
}

Write-Line "ANDROID WIRELESS DEBUG OK"
exit 0
