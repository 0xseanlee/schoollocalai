$ErrorActionPreference = 'Stop'
$root = Join-Path $env:USERPROFILE 'LocalReverseAI'
New-Item -ItemType Directory -Force $root | Out-Null
Set-Location $root
Start-Transcript -Path (Join-Path $root 'setup.log') -Append
try {
    $server = Get-ChildItem engine -Recurse -Filter llama-server.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$server) {
        Write-Host 'Downloading CPU engine'
        $url = 'https://github.com/ggml-org/llama.cpp/releases/download/b12973/llama-b12973-bin-win-cpu-x64.zip'
        curl.exe -fL --retry 3 $url -o llama.zip
        if ($LASTEXITCODE) { throw 'Engine download failed' }
        Expand-Archive llama.zip -DestinationPath engine -Force
    }
    $repo = 'Qwen/Qwen3-4B-GGUF'
    $name = 'Qwen3-4B-Q4_K_M.gguf'
    $meta = Invoke-RestMethod "https://huggingface.co/api/models/${repo}/tree/main"
    $entry = $meta | Where-Object { $_.path -eq $name } | Select-Object -First 1
    if (!$entry -or !$entry.size) { throw 'Model metadata unavailable' }
    $file = 'qwen3-4b.gguf'
    if (!(Test-Path $file) -or (Get-Item $file).Length -ne $entry.size) {
        if ((Test-Path $file) -and (Get-Item $file).Length -gt $entry.size) { throw 'Unexpected model size; inspect manually' }
        curl.exe -fL --retry 3 -C - "https://huggingface.co/$repo/resolve/main/$name" -o $file
        if ($LASTEXITCODE) { throw 'Model download failed' }
    }
    if ((Get-Item $file).Length -ne $entry.size) { throw 'Incomplete model' }
    if ($entry.lfs.oid) {
        Write-Host 'Verifying SHA256'
        if ((Get-FileHash $file -Algorithm SHA256).Hash -ne $entry.lfs.oid) { throw 'Model hash mismatch' }
    }
    python -m pip install --user lief==1.0.0 capstone==5.0.9 androguard==4.1.4 psutil==7.2.2
    if ($LASTEXITCODE) { throw 'Python package installation failed' }
    python -c "import lief,capstone,androguard,psutil; from androguard.core.apk import APK; from androguard.core.dex import DEX; print('ALL TOOLS OK')"
    if ($LASTEXITCODE) { throw 'Import test failed' }
    Write-Host 'SETUP OK'
} finally { Stop-Transcript }
