$ErrorActionPreference = 'Stop'
$root = Join-Path $env:USERPROFILE 'LocalReverseAI'
Set-Location $root
$s = Get-ChildItem engine -Recurse -Filter llama-server.exe | Select-Object -First 1
if (!$s -or !(Test-Path qwen3-4b.gguf)) { throw 'Run setup.ps1 first' }
$key = $env:LOCAL_AI_KEY
if (!$key) {
    $key = Read-Host 'Enter a local API key'
    if (!$key) { throw 'API key required' }
}
Write-Host 'Open http://127.0.0.1:8080 in Chrome'
& $s.FullName -m "$root\qwen3-4b.gguf" -c 4096 -t 8 -ngl 0 --host 127.0.0.1 --port 8080 --api-key $key
