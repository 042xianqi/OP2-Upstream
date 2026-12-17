$ErrorActionPreference = "Stop"

$runtimeDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$downloadsDir = Join-Path $runtimeDir "downloads"
$sourcesDir = Join-Path $runtimeDir "sources"

New-Item -ItemType Directory -Force -Path $downloadsDir | Out-Null
New-Item -ItemType Directory -Force -Path $sourcesDir | Out-Null

$items = @(
    @{
        Name = "busybox-1.38.0"
        Url = "https://sources.buildroot.net/busybox/busybox-1.38.0.tar.bz2"
        MirrorUrls = @(
            "https://busybox.net/downloads/busybox-1.38.0.tar.bz2"
        )
        Archive = "busybox-1.38.0.tar.bz2"
        Sha256 = "34F9EA6FF8636F2C9241153B9114EEFA9E65674A45318AE1EF95BB5F31C53BB2"
        Extracted = "busybox-1.38.0"
    },
    @{
        Name = "termux-proot-v5.1.107.78"
        Url = "https://github.com/termux/proot/archive/refs/tags/v5.1.107.78.tar.gz"
        Archive = "termux-proot-v5.1.107.78.tar.gz"
        Sha256 = "F3377BA49DCD833370420C34C5081B4C243ECBB85B2A9881A4F4586012599AFA"
        Extracted = "proot-5.1.107.78"
    },
    @{
        Name = "talloc-2.4.3"
        Url = "https://www.samba.org/ftp/talloc/talloc-2.4.3.tar.gz"
        MirrorUrls = @(
            "https://ftp.samba.org/pub/talloc/talloc-2.4.3.tar.gz"
        )
        Archive = "talloc-2.4.3.tar.gz"
        Sha256 = "DC46C40B9F46BB34DD97FE41F548B0E8B247B77A918576733C528E83ABD854DD"
        Extracted = "talloc-2.4.3"
    },
    @{
        Name = "bash-5.2.37"
        Url = "https://ftp.gnu.org/gnu/bash/bash-5.2.37.tar.gz"
        Archive = "bash-5.2.37.tar.gz"
        Sha256 = "9599B22ECD1D5787AD7D3B7BF0C59F312B3396D1E281175DD1F8A4014DA621FF"
        Extracted = "bash-5.2.37"
    }
)

foreach ($item in $items) {
    $archivePath = Join-Path $downloadsDir $item.Archive
    $candidates = @($item.Url)
    if ($item.MirrorUrls) { $candidates += $item.MirrorUrls }
    $actualSha256 = ""
    $downloaded = $false
    # actions/cache restores tools/android-runtime/downloads, and every archive
    # there is SHA-256 pinned by this script. Reuse a valid cached copy: the
    # upstream mirrors (samba.org) are sometimes unreachable and aborting the
    # whole workflow over them is pointless.
    if (Test-Path $archivePath) {
        $cachedSha256 = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToUpperInvariant()
        if ($cachedSha256 -eq $item.Sha256) {
            Write-Host "Reusing cached $($item.Name)"
            $actualSha256 = $cachedSha256
            $downloaded = $true
        }
    }
    if (-not $downloaded) {
        Write-Host "Downloading $($item.Name)"
        foreach ($candidate in $candidates) {
            try {
                Write-Host "  source: $candidate"
                Invoke-WebRequest -Uri $candidate -OutFile $archivePath -TimeoutSec 120
                $actualSha256 = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToUpperInvariant()
                if ($actualSha256 -eq $item.Sha256) {
                    $downloaded = $true
                    break
                }
                Write-Warning "  SHA256 mismatch from $candidate : $actualSha256"
            } catch {
                Write-Warning "  download failed from $candidate : $($_.Exception.Message)"
            }
        }
    }
    if (-not $downloaded) {
        throw "$($item.Archive): no source produced expected SHA256 $($item.Sha256). Last: $actualSha256"
    }

    $extractPath = Join-Path $sourcesDir $item.Extracted
    if (Test-Path $extractPath) {
        Remove-Item -LiteralPath $extractPath -Recurse -Force
    }

    tar -xf $archivePath -C $sourcesDir
}
