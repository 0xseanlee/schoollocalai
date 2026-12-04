param([string]$File = 'agent.py')
$ErrorActionPreference = 'Stop'
if ($File -notmatch '^[a-zA-Z0-9_-]+\.(py|ps1|json|txt|md)$') { throw 'Invalid filename' }
Set-Location "$env:USERPROFILE\LocalReverseAI"
$t = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
$url = "https://raw.githubusercontent.com/0xseanlee/schoollocalai/main/${File}?t=$t"
curl.exe -fL -H "Cache-Control: no-cache" $url -o "$File.tmp"
if ($LASTEXITCODE -ne 0) { throw 'Download failed' }
Move-Item "$File.tmp" $File -Force
Get-FileHash $File -Algorithm SHA256
Write-Host "Downloaded $File. Review before running."
