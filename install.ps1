# limit-buddy installer for Windows (PowerShell 5.1 or 7). No admin needed.
#   irm https://github.com/bsitkoff/limit-buddy-install/releases/latest/download/install.ps1 | iex

function Install-LimitBuddy {
    $ErrorActionPreference = 'Stop'
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    } catch { }

    $base = $env:LB_INSTALL_BASE
    if (-not $base) { $base = 'https://github.com/bsitkoff/limit-buddy-install/releases/latest/download' }

    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
    if ($arch -eq 'ARM64') { $asset = 'limit-buddy-windows-arm64.exe' }
    elseif ($arch -eq 'AMD64') { $asset = 'limit-buddy-windows-amd64.exe' }
    else { Write-Host "limit-buddy install stopped: i don't recognize this kind of computer ($arch)."; return }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('limit-buddy-' + [Guid]::NewGuid().ToString('N'))

    try {
        New-Item -ItemType Directory -Force -Path $tmp | Out-Null
        $dl = Join-Path $tmp $asset
        $sums = Join-Path $tmp 'SHA256SUMS.txt'

        Write-Host 'downloading limit-buddy...'
        try {
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -UseBasicParsing -Uri "$base/$asset" -OutFile $dl
            Invoke-WebRequest -UseBasicParsing -Uri "$base/SHA256SUMS.txt" -OutFile $sums
        } catch {
            Write-Host "limit-buddy install stopped: couldn't download it. check your internet and try again."
            Write-Host "($($_.Exception.Message))"
            return
        }

        Write-Host 'checking the download...'
        $want = $null
        foreach ($line in Get-Content -Path $sums) {
            $parts = $line.Trim() -split '\s+', 2
            if ($parts.Count -eq 2 -and $parts[1].TrimStart('*') -eq $asset) { $want = $parts[0].ToLower(); break }
        }
        if (-not $want) {
            Write-Host "limit-buddy install stopped: the checksum list doesn't mention $asset."
            return
        }
        $got = (Get-FileHash -Algorithm SHA256 -Path $dl).Hash.ToLower()
        if ($got -ne $want) {
            Write-Host "limit-buddy install stopped: the download didn't match its checksum, so i didn't install it. try again in a minute."
            return
        }

        Unblock-File -Path $dl -ErrorAction SilentlyContinue

        Write-Host 'starting setup...'
        Write-Host ''
        & $dl setup
    } finally {
        Remove-Item -Recurse -Force -Path $tmp -ErrorAction SilentlyContinue
    }

    $installed = Join-Path $env:APPDATA 'limit-buddy\bin\limit-buddy.exe'
    if (-not (Test-Path $installed)) { return }
    Write-Host ''
    Write-Host 'all set. to check on limit-buddy later, paste these into PowerShell:'
    Write-Host "  & `"$installed`" doctor"
    Write-Host "  & `"$installed`" uninstall"
}

Install-LimitBuddy
