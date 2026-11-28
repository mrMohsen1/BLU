$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repoRaw = 'https://raw.githubusercontent.com/mrMohsen1/BLU/main'
$repoCdn = 'https://cdn.jsdelivr.net/gh/mrMohsen1/BLU@main'
$repoApi = 'https://api.github.com/repos/mrMohsen1/BLU/contents'
$chunkNames = @(
    'package-01.b64',
    'package-02.b64',
    'package-03.b64',
    'package-04.b64',
    'package-05.b64',
    'package-06.b64',
    'package-07.b64',
    'package-08.b64',
    'package-09.b64'
)
$expectedSha256 = '1112CD61134C0C0F133116A2D59F01D7CEBE765306899AC09781CEBADE7B24F5'
$expectedLength = 20957

if ($env:OS -ne 'Windows_NT') {
    throw 'Blu can only be installed on Windows.'
}

$windowsPowerShell = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$curlExe = Join-Path $env:SystemRoot 'System32\curl.exe'
if (-not (Test-Path -LiteralPath $windowsPowerShell -PathType Leaf)) {
    throw 'Windows PowerShell 5.1 could not be found.'
}
if (-not (Test-Path -LiteralPath $curlExe -PathType Leaf)) {
    throw 'curl.exe was not found. This installer requires the Windows curl.exe utility.'
}

$workDir = Join-Path $env:TEMP ('Blu-Online-Setup-' + [Guid]::NewGuid().ToString('N'))
$zipPath = Join-Path $workDir 'Blu-Guardian.zip'
$extractDir = Join-Path $workDir 'Extracted'

function Download-RemoteFile {
    param(
        [Parameter(Mandatory = $true)][string]$RelativePath,
        [Parameter(Mandatory = $true)][string]$Destination
    )

    $encodedPath = $RelativePath.Replace(' ', '%20')
    $sources = @(
        @{ Url = ($repoRaw + '/' + $encodedPath); Api = $false },
        @{ Url = ($repoCdn + '/' + $encodedPath); Api = $false },
        @{ Url = ($repoApi + '/' + $encodedPath + '?ref=main'); Api = $true }
    )

    foreach ($source in $sources) {
        Remove-Item -LiteralPath $Destination -Force -ErrorAction SilentlyContinue
        $curlArgs = @('--fail', '--location', '--silent', '--show-error', '--retry', '1', '--connect-timeout', '20', '--max-time', '90', '--output', $Destination)
        if ($source.Api) {
            $curlArgs += @('--header', 'Accept: application/vnd.github.raw+json')
        }
        $curlArgs += $source.Url

        & $curlExe @curlArgs
        $curlCode = $LASTEXITCODE
        if ($curlCode -eq 0 -and (Test-Path -LiteralPath $Destination -PathType Leaf)) {
            $item = Get-Item -LiteralPath $Destination
            if ($item.Length -gt 0) {
                return
            }
        }
        Write-Warning ('Download failed from: ' + $source.Url)
    }

    throw ('Unable to download ' + $RelativePath + ' from GitHub Raw, jsDelivr, or the GitHub API. Check your Internet connection, proxy, VPN, or firewall.')
}

try {
    New-Item -ItemType Directory -Path $workDir -Force | Out-Null
    $packageBuilder = New-Object System.Text.StringBuilder

    for ($i = 0; $i -lt $chunkNames.Count; $i++) {
        $partNumber = $i + 1
        $chunkPath = Join-Path $workDir $chunkNames[$i]
        Write-Host ("Downloading Blu package part {0}/{1}..." -f $partNumber, $chunkNames.Count) -ForegroundColor Cyan
        Download-RemoteFile -RelativePath ('dist/' + $chunkNames[$i]) -Destination $chunkPath

        $chunk = [IO.File]::ReadAllText($chunkPath).Trim()
        if ([string]::IsNullOrWhiteSpace($chunk) -or $chunk -notmatch '^[A-Za-z0-9+/=]+$') {
            throw ("Package part {0} is empty or invalid. Installation was cancelled." -f $partNumber)
        }
        [void]$packageBuilder.Append($chunk)
    }

    $packageBytes = [Convert]::FromBase64String($packageBuilder.ToString())
    if ($packageBytes.Length -ne $expectedLength) {
        throw ('The reconstructed package size was ' + $packageBytes.Length + ' bytes; expected ' + $expectedLength + '. Installation was cancelled.')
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
