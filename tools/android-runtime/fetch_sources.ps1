$ErrorActionPreference = "Stop"

$runtimeDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$downloadsDir = Join-Path $runtimeDir "downloads"
$sourcesDir = Join-Path $runtimeDir "sources"

New-Item -ItemType Directory -Force -Path $downloadsDir | Out-Null
New-Item -ItemType Directory -Force -Path $sourcesDir | Out-Null

# First-choice source: the pinned archives are mirrored as release assets so
# runners pull them from the GitHub CDN instead of the upstream sites.
# www.busybox.net is unreachable from hosted runners -- six consecutive
# "Connection timed out (www.busybox.net:443)" attempts aborted build 46146865678
# -- and the GNU/samba mirrors are slow enough to stall as well. The upstream
# URLs below stay as fallbacks; the SHA-256 pin, not the origin, is what makes a
# download trustworthy.
$releaseBase = "https://github.com/042xianqi/OP2-Upstream/releases/download/runtime-sources-v1"

$items = @(
    @{
        Name = "busybox-1.38.0"
        Url = "https://www.busybox.net/downloads/busybox-1.38.0.tar.bz2"
        # busybox.net is the only verified upstream source for this tarball: every
        # public mirror checked (kernel.org, gentoo distfiles, dotsrc, nluug,
        # launchpad, ftp.gnu.org) returns 404, so there is no working upstream
        # fallback. It is also effectively blocked from shared CI IPs, hence the
        # release mirror above being the primary candidate.
        Mirrors = @()
        Attempts = 3
        TimeoutSec = 300
        Archive = "busybox-1.38.0.tar.bz2"
        Sha256 = "34F9EA6FF8636F2C9241153B9114EEFA9E65674A45318AE1EF95BB5F31C53BB2"
        Extracted = "busybox-1.38.0"
    },
    @{
        Name = "termux-proot-v5.1.107.78"
        Url = "https://github.com/termux/proot/archive/refs/tags/v5.1.107.78.tar.gz"
        Mirrors = @()
        Archive = "termux-proot-v5.1.107.78.tar.gz"
        Sha256 = "F3377BA49DCD833370420C34C5081B4C243ECBB85B2A9881A4F4586012599AFA"
        Extracted = "proot-5.1.107.78"
    },
    @{
        Name = "talloc-2.4.3"
        Url = "https://www.samba.org/ftp/talloc/talloc-2.4.3.tar.gz"
        Mirrors = @(
            "https://download.samba.org/pub/talloc/talloc-2.4.3.tar.gz"
        )
        Archive = "talloc-2.4.3.tar.gz"
        Sha256 = "DC46C40B9F46BB34DD97FE41F548B0E8B247B77A918576733C528E83ABD854DD"
        Extracted = "talloc-2.4.3"
    },
    @{
        Name = "bash-5.2.37"
        Url = "https://ftp.gnu.org/gnu/bash/bash-5.2.37.tar.gz"
        Mirrors = @(
            "https://mirrors.kernel.org/gnu/bash/bash-5.2.37.tar.gz",
            "https://ftp.nluug.nl/pub/gnu/bash/bash-5.2.37.tar.gz"
        )
        Archive = "bash-5.2.37.tar.gz"
        Sha256 = "9599B22ECD1D5787AD7D3B7BF0C59F312B3396D1E281175DD1F8A4014DA621FF"
        Extracted = "bash-5.2.37"
    }
)

# Download one URL with bounded retries. A shared runner hitting a slow mirror
# should back off and try again (or try a mirror) rather than fail the job;
# a single Invoke-WebRequest has no retry and aborted two whole builds.
function Get-ArchiveWithRetry {
    param(
        [string]$Url,
        [string]$OutFile,
        [int]$Attempts = 3,
        [int]$TimeoutSec = 300
    )
    for ($attempt = 1; $attempt -le $Attempts; $attempt++) {
        try {
            Write-Host "  attempt $attempt/$Attempts (timeout ${TimeoutSec}s): $Url"
            Invoke-WebRequest -Uri $Url -OutFile $OutFile -TimeoutSec $TimeoutSec -MaximumRedirection 5
            if ((Get-Item -LiteralPath $OutFile).Length -gt 0) {
                return $true
            }
            Write-Host "  downloaded file is empty"
        } catch {
            Write-Host "  failed: $($_.Exception.Message)"
        }
        if (Test-Path -LiteralPath $OutFile) {
            Remove-Item -LiteralPath $OutFile -Force
        }
        if ($attempt -lt $Attempts) {
            Start-Sleep -Seconds (10 * $attempt)
        }
    }
    return $false
}

foreach ($item in $items) {
    $archivePath = Join-Path $downloadsDir $item.Archive

    # A restored CI cache may already hold a verified archive; re-downloading it
    # would reintroduce the exact network dependency this cache exists to avoid.
    $reuseCached = $false
    if (Test-Path -LiteralPath $archivePath) {
        $cachedHash = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToUpperInvariant()
        if ($cachedHash -eq $item.Sha256) {
            Write-Host "Reusing cached $($item.Archive) (SHA256 verified)"
            $reuseCached = $true
        } else {
            Write-Host "Cached $($item.Archive) has the wrong hash; re-downloading"
            Remove-Item -LiteralPath $archivePath -Force
        }
    }

    if (-not $reuseCached) {
        # Release mirror first, upstream second: the runner reaches the GitHub CDN
        # reliably while several upstream hosts time out from CI networks.
        $candidates = @("$releaseBase/$($item.Archive)") + @($item.Url) + @($item.Mirrors)
        $attempts = if ($item.ContainsKey("Attempts")) { $item.Attempts } else { 3 }
        $timeoutSec = if ($item.ContainsKey("TimeoutSec")) { $item.TimeoutSec } else { 300 }
        $downloaded = $false
        foreach ($candidate in $candidates) {
            if (Get-ArchiveWithRetry -Url $candidate -OutFile $archivePath -Attempts $attempts -TimeoutSec $timeoutSec) {
                $actualSha256 = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToUpperInvariant()
                if ($actualSha256 -eq $item.Sha256) {
                    Write-Host "Downloaded $($item.Name) from $candidate"
                    $downloaded = $true
                    break
                }
                Write-Host "SHA256 mismatch from ${candidate}: $actualSha256"
                Remove-Item -LiteralPath $archivePath -Force
            }
        }
        if (-not $downloaded) {
            throw "Could not download $($item.Archive) from any source"
        }
    }

    $extractPath = Join-Path $sourcesDir $item.Extracted
    if (Test-Path $extractPath) {
        Remove-Item -LiteralPath $extractPath -Recurse -Force
    }
    tar -xf $archivePath -C $sourcesDir
}
