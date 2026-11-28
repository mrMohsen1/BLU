$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$chunkUris = @(
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-01.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-02.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-03.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-04.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-05.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-06.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-07.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-08.b64'
    'https://raw.githubusercontent.com/mrMohsen1/BLU/main/dist/package-09.b64'
)
$expectedSha256 = '1112CD61134C0C0F133116A2D59F01D7CEBE765306899AC09781CEBADE7B24F5'
$expectedLength = 20957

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

    $packageBuilder = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt $chunkUris.Count; $i++) {
        Write-Host ("Downloading Blu package part {0}/{1}..." -f ($i + 1), $chunkUris.Count) -ForegroundColor Cyan
        $response = Invoke-WebRequest -Uri $chunkUris[$i] -UseBasicParsing
        $chunk = ([string]$response.Content).Trim()
        if ([string]::IsNullOrWhiteSpace($chunk) -or $chunk -notmatch '^[A-Za-z0-9+/=]+$') {
            throw ("Package part {0} is empty or invalid." -f ($i + 1))
        }
        [void]$packageBuilder.Append($chunk)
    }

    $packageBytes = [Convert]::FromBase64String($packageBuilder.ToString())
    if ($packageBytes.Length -ne $expectedLength) {
        throw 'The reconstructed package has an unexpected file size. Installation was cancelled.'
    }
    [IO.File]::WriteAllBytes($zipPath, $packageBytes)

    $actualSha256 = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($actualSha256 -ne $expectedSha256) {
        throw 'The downloaded package failed its SHA-256 integrity check. Installation was cancelled.'
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    New-Item -ItemType Directory -Path $extractDir -Force | Out-Null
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
