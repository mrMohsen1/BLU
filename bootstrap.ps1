$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$packageUri = 'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/Blu-Guardian-0.1.0-beta.5.zip'
$expectedSha256 = '1112CD61134C0C0F133116A2D59F01D7CEBE765306899AC09781CEBADE7B24F5'

if ($env:OS -ne 'Windows_NT') {
    throw 'Blu can only be installed on Windows.'
}

$windowsPowerShell = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
if (-not (Test-Path -LiteralPath $windowsPowerShell)) {
    throw 'Windows PowerShell 5.1 could not be found.'
}

$workDir = Join-Path $env:TEMP ('Blu-Online-Setup-' + [Guid]::NewGuid().ToString('N'))
$zipPath = Join-Path $workDir 'Blu-Guardian.zip'
$extractDir = Join-Path $workDir 'Extracted'

try {
    New-Item -ItemType Directory -Path $workDir -Force | Out-Null
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    Write-Host 'Downloading Blu...' -ForegroundColor Cyan
    Invoke-WebRequest -Uri $packageUri -OutFile $zipPath -UseBasicParsing

    $actualSha256 = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($actualSha256 -ne $expectedSha256) {
        throw 'The downloaded package failed its SHA-256 integrity check. Installation was cancelled.'
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $extractDir)

    $installScript = Join-Path $extractDir 'Blu-Guardian\Install.ps1'
    $mainScript = Join-Path $extractDir 'Blu-Guardian\Blu.ps1'
    $uninstallScript = Join-Path $extractDir 'Blu-Guardian\Uninstall.ps1'
    foreach ($requiredFile in @($installScript, $mainScript, $uninstallScript)) {
        if (-not (Test-Path -LiteralPath $requiredFile -PathType Leaf)) {
            throw ('The package is missing a required file: ' + (Split-Path -Leaf $requiredFile))
        }
    }

    Write-Host 'Package verified. Windows will now request permission to install Blu.' -ForegroundColor Green
    $arguments = '-NoProfile -ExecutionPolicy Bypass -File "{0}"' -f $installScript
    $process = Start-Process -FilePath $windowsPowerShell -ArgumentList $arguments -Verb RunAs -Wait -PassThru

    if ($process.ExitCode -ne 0) {
        throw ('The Blu installer exited with code ' + $process.ExitCode + '.')
    }

    Write-Host ''
    Write-Host 'Blu setup process finished.' -ForegroundColor Green
    Write-Host 'Open a NEW PowerShell window, then run: blu help' -ForegroundColor Yellow
}
catch {
    Write-Host ''
    Write-Host ('Blu installation failed: ' + $_.Exception.Message) -ForegroundColor Red
    throw
}
finally {
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
