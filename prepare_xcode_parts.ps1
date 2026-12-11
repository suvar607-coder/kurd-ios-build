param(
    [string]$XcodeDir = "c:\Users\MaLa\Documents\game\My project\Builds\KurdUnityRP_iOS_Xcode",
    [string]$OutDir = "c:\Users\MaLa\Documents\game\GitHub_iOS_Builder\release_parts",
    [int]$ChunkMB = 1800
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path "$XcodeDir\Unity-iPhone.xcodeproj")) {
    throw "Xcode project not found at: $XcodeDir"
}

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
Get-ChildItem $OutDir -Filter "KurdUnityRP_iOS_Xcode.tar.gz*" -ErrorAction SilentlyContinue | Remove-Item -Force

$parent = Split-Path $XcodeDir -Parent
$leaf = Split-Path $XcodeDir -Leaf
$archivePath = Join-Path $OutDir "KurdUnityRP_iOS_Xcode.tar.gz"

Write-Host "[1/2] Compressing $XcodeDir -> $archivePath (this takes a few minutes for ~7.9 GB)..."
& tar.exe -C $parent -czf $archivePath $leaf
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $archivePath)) {
    throw "tar.exe compression failed (exit $LASTEXITCODE)"
}

$totalBytes = (Get-Item $archivePath).Length
$totalMB = [math]::Round($totalBytes / 1MB, 2)
Write-Host "Archive created: $totalMB MB"

$chunkBytes = [int64]$ChunkMB * 1MB
if ($totalBytes -le $chunkBytes) {
    Write-Host "[2/2] Archive is already <= $ChunkMB MB! No splitting needed."
    Write-Host "Upload $archivePath to your GitHub Release (tag: xcode-v159)."
    exit 0
}

Write-Host "[2/2] Splitting into $ChunkMB MB chunks for GitHub Releases (<2 GB per file limit)..."
$buffer = New-Object byte[] (4 * 1024 * 1024)
$inStream = [System.IO.File]::OpenRead($archivePath)
try {
    $partIdx = 0
    while ($inStream.Position -lt $inStream.Length) {
        $suffix = "{0:D2}" -f $partIdx
        $partPath = "$archivePath.part_$suffix"
        $outStream = [System.IO.File]::Create($partPath)
        try {
            $written = [int64]0
            while ($written -lt $chunkBytes -and $inStream.Position -lt $inStream.Length) {
                $toRead = [int][Math]::Min($buffer.Length, $chunkBytes - $written)
                $read = $inStream.Read($buffer, 0, $toRead)
                if ($read -le 0) { break }
                $outStream.Write($buffer, 0, $read)
                $written += $read
            }
        } finally {
            $outStream.Close()
        }
        $pMB = [math]::Round((Get-Item $partPath).Length / 1MB, 2)
        Write-Host "  Created $(Split-Path $partPath -Leaf) ($pMB MB)"
        $partIdx++
    }
} finally {
    $inStream.Close()
}

Remove-Item $archivePath -Force
Write-Host ""
Write-Host "DONE! Parts are ready inside: $OutDir"
Write-Host "Upload ALL .part_* files to GitHub Release tag 'xcode-v159', then run the 'Build iOS IPA (Cloud Mac)' workflow."
