$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $RootDir

function Reassemble-File {
    param(
        [string]$ChunkPattern,
        [string]$TargetRelPath
    )
    Write-Host "Reassembling $TargetRelPath..."
    $Parts = Get-ChildItem -Path $ChunkPattern | Sort-Object Name
    if ($Parts.Count -eq 0) {
        Write-Error "No chunk files found matching $ChunkPattern"
        exit 1
    }
    $OutPath = Join-Path $RootDir $TargetRelPath
    $OutDir = Split-Path -Parent $OutPath
    if (-not (Test-Path $OutDir)) {
        New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
    }
    $OutStream = [System.IO.File]::Create($OutPath)
    try {
        foreach ($Part in $Parts) {
            $InStream = [System.IO.File]::OpenRead($Part.FullName)
            try {
                $InStream.CopyTo($OutStream)
            }
            finally {
                $InStream.Dispose()
            }
        }
    }
    finally {
        $OutStream.Dispose()
    }
}

try {
    Reassemble-File -ChunkPattern "chunks\model.safetensors.part_*" -TargetRelPath "model.safetensors"
    Reassemble-File -ChunkPattern "chunks\multilingual\model.safetensors.part_*" -TargetRelPath "multilingual\model.safetensors"
    Reassemble-File -ChunkPattern "chunks\typed-decisions\model.safetensors.part_*" -TargetRelPath "typed-decisions\model.safetensors"

    Write-Host "Verifying checksums..."
    $Failed = $false
    foreach ($Line in Get-Content -Path "SHA256SUMS") {
        if ([string]::IsNullOrWhiteSpace($Line)) { continue }
        if ($Line -match '^([0-9a-fA-F]{64})\s+\*?(.+)$') {
            $Expected = $Matches[1].ToLowerInvariant()
            $FilePath = $Matches[2].Trim()
            if (-not (Test-Path $FilePath)) {
                Write-Host "${FilePath}: MISSING" -ForegroundColor Red
                $Failed = $true
                continue
            }
            $Actual = (Get-FileHash -Path $FilePath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($Actual -eq $Expected) {
                Write-Host "${FilePath}: OK"
            }
            else {
                Write-Host "${FilePath}: FAILED" -ForegroundColor Red
                $Failed = $true
            }
        }
    }

    if ($Failed) {
        Write-Error "Checksum verification failed."
        exit 1
    }

    Write-Host "Done. All files verified."
}
finally {
    Pop-Location
}
