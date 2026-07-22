param(
    [string]$Repository = "fanjrfan/secmind-benchmark-suite",
    [string]$Tag = "benchmark-v2.0",
    [string]$Destination = (Join-Path $PSScriptRoot "..\downloads"),
    [string]$SevenZip = "C:\Program Files\7-Zip\7z.exe"
)

$ErrorActionPreference = "Stop"
$destinationPath = [System.IO.Path]::GetFullPath($Destination)
$archivePath = Join-Path $destinationPath "archives"
$extractPath = Join-Path $destinationPath "extracted"
New-Item -ItemType Directory -Path $archivePath, $extractPath -Force | Out-Null

$headers = @{ "User-Agent" = "SecMind-Benchmark-Downloader" }
$releaseUri = "https://api.github.com/repos/$Repository/releases/tags/$Tag"
$release = Invoke-RestMethod -Uri $releaseUri -Headers $headers
$assets = @($release.assets | Where-Object {
    $_.name -match '^secmind-(test-projects|fusion-benchmark)-v2\.0\.7z\.\d{3}$' -or
    $_.name -eq 'SHA256SUMS.txt'
})
if (-not $assets.Count) {
    throw "No benchmark assets found in $Repository release $Tag"
}

foreach ($asset in $assets) {
    $target = Join-Path $archivePath $asset.name
    if ((Test-Path -LiteralPath $target) -and (Get-Item -LiteralPath $target).Length -eq $asset.size) {
        Write-Host "Already downloaded: $($asset.name)"
        continue
    }
    Write-Host "Downloading $($asset.name) ($($asset.size) bytes)..."
    Invoke-WebRequest -Uri $asset.browser_download_url -Headers $headers -OutFile $target
}

$checksumFile = Join-Path $archivePath "SHA256SUMS.txt"
if (-not (Test-Path -LiteralPath $checksumFile)) {
    throw "SHA256SUMS.txt was not downloaded"
}
foreach ($line in Get-Content -LiteralPath $checksumFile -Encoding UTF8) {
    if ($line -notmatch '^([0-9a-fA-F]{64})  (.+)$') {
        throw "Malformed checksum line: $line"
    }
    $expected = $Matches[1].ToLowerInvariant()
    $name = $Matches[2]
    $file = Join-Path $archivePath $name
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Missing release asset: $name"
    }
    $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) {
        throw "SHA-256 mismatch: $name"
    }
    Write-Host "Verified: $name"
}

if (-not (Test-Path -LiteralPath $SevenZip -PathType Leaf)) {
    throw "7-Zip not found at $SevenZip. Install 7-Zip or pass -SevenZip."
}

& $SevenZip x (Join-Path $archivePath "secmind-test-projects-v2.0.7z.001") "-o$(Join-Path $extractPath 'test-projects')" -y
if ($LASTEXITCODE -ne 0) { throw "Failed to extract test projects" }
& $SevenZip x (Join-Path $archivePath "secmind-fusion-benchmark-v2.0.7z.001") "-o$(Join-Path $extractPath 'fusion-benchmark')" -y
if ($LASTEXITCODE -ne 0) { throw "Failed to extract fusion benchmark" }

Write-Host "Ready: $extractPath"
