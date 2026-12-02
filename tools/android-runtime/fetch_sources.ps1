$ErrorActionPreference = "Stop"

$runtimeDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$downloadsDir = Join-Path $runtimeDir "downloads"
$sourcesDir = Join-Path $runtimeDir "sources"

New-Item -ItemType Directory -Force -Path $downloadsDir | Out-Null
New-Item -ItemType Directory -Force -Path $sourcesDir | Out-Null

$items = @(
    @{
        Name = "busybox-1.38.0"
        # FORK: busybox.net 对 GitHub runner 经常超时（run#69/#70 都卡在这里 2 分钟），
        # 所以多给几个镜像，按顺序试，任一成功即可（SHA256 仍统一校验）
        Url = "https://busybox.net/downloads/busybox-1.38.0.tar.bz2"
        # 实测 2026-12-03：buildroot 的源码镜像可用且 SHA256 一致（2.6MB / 2.6s）
        FallbackUrls = @(
            "https://sources.buildroot.net/busybox/busybox-1.38.0.tar.bz2"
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

function Get-ArchiveWithRetry {
    param($Item, $ArchivePath)
    $allUrls = @($Item.Url)
    if ($Item.ContainsKey("FallbackUrls")) { $allUrls += $Item.FallbackUrls }
    $attempt = 0
    foreach ($u in $allUrls) {
        $attempt++
        for ($try = 1; $try -le 2; $try++) {
            try {
                Write-Host "  [$attempt/$($allUrls.Count)] try $try : $u"
                $sw = [Diagnostics.Stopwatch]::StartNew()
                # 300s 超时护栏：busybox.net 直连会挂 2 分钟以上，不如早点换镜像
                $job = Start-Job -ScriptBlock {
                    param($uri, $out)
                    Invoke-WebRequest -Uri $uri -OutFile $out -TimeoutSec 300 -UseBasicParsing
                } -ArgumentList $u, $ArchivePath
                if (-not (Wait-Job $job -Timeout 320)) {
                    Stop-Job $job -Force; Remove-Job $job -Force
                    throw "timed out after 320s"
                }
                Receive-Job $job | Out-Null
                Remove-Job $job -Force
                $sw.Stop()
                if (-not (Test-Path $ArchivePath) -or (Get-Item $ArchivePath).Length -eq 0) {
                    throw "empty file"
                }
                Write-Host ("    ok in {0:N1}s ({1:N1} MB)" -f $sw.Elapsed.TotalSeconds, ((Get-Item $ArchivePath).Length / 1MB))
                return
            } catch {
                Write-Host "    failed: $($_.Exception.Message)"
                if (Test-Path $ArchivePath) { Remove-Item $ArchivePath -Force }
                if ($try -lt 2) { Start-Sleep -Seconds 3 }
            }
        }
    }
    throw "$($Item.Archive): all $($allUrls.Count) mirror(s) failed"
}

foreach ($item in $items) {
    $archivePath = Join-Path $downloadsDir $item.Archive

    $cached = $false
    if (Test-Path $archivePath) {
        $h = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToUpperInvariant()
        if ($h -eq $item.Sha256) {
            Write-Host "$($item.Name): cached, SHA256 ok"
            $cached = $true
        } else {
            Remove-Item $archivePath -Force
        }
    }

    if (-not $cached) {
        Write-Host "Downloading $($item.Name)"
        Get-ArchiveWithRetry -Item $item -ArchivePath $archivePath
    }

    $actualSha256 = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToUpperInvariant()
    if ($actualSha256 -ne $item.Sha256) {
        throw "$($item.Archive) SHA256 mismatch: $actualSha256"
    }

    $extractPath = Join-Path $sourcesDir $item.Extracted
    if (Test-Path $extractPath) {
        Remove-Item -LiteralPath $extractPath -Recurse -Force
    }

    tar -xf $archivePath -C $sourcesDir
}
