# Inspect before running. No installation, downloads, registry changes or Git operations.
[CmdletBinding()]
param(
    [string]$GodotExe = '',
    [switch]$ProbeModel
)
$ErrorActionPreference = 'Stop'
$results = New-Object 'System.Collections.Generic.List[object]'
function Record {
    param([string]$Name,[string]$State,[string]$Detail)
    $results.Add([pscustomobject]@{ Component=$Name; Result=$State; Detail=$Detail })
    $color = switch ($State) { 'PASS' {'Green'} 'FAIL' {'Red'} default {'Yellow'} }
    Write-Host "[$State] $Name - $Detail" -ForegroundColor $color
}
function Find-App([string]$Name) {
    $c = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c) { return $c.Source }
    return $null
}
function Run-Native {
    param([string]$Exe,[string[]]$Arguments)
    $out = @(& $Exe @Arguments)
    if ($LASTEXITCODE -ne 0) { throw "Native exit code $LASTEXITCODE" }
    return ($out -join "`n")
}
function Check-Version {
    param([string]$Name,[string[]]$Arguments = @('--version'),[switch]$Optional)
    $exe = Find-App $Name
    if (-not $exe) {
        $state = if ($Optional) {'SKIP'} else {'FAIL'}
        Record $Name $state 'Not on PATH.'
        return
    }
    try {
        $v = Run-Native -Exe $exe -Arguments $Arguments
        Record $Name 'PASS' (($v -split "`r?`n")[0])
    } catch { Record $Name 'FAIL' $_.Exception.Message }
}
if ($env:OS -ne 'Windows_NT' -or -not [Environment]::Is64BitOperatingSystem -or $env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    Record 'Windows 11 x64' 'FAIL' 'Run under native 64-bit Windows PowerShell on AMD64.'
    exit 1
}
try {
    $os = Get-CimInstance Win32_OperatingSystem
    if ([int]$os.BuildNumber -ge 22000 -and $os.ProductType -eq 1) {
        Record 'Windows 11 x64' 'PASS' ("Build " + $os.BuildNumber)
    } else { Record 'Windows 11 x64' 'FAIL' 'Target is Windows 11 desktop; Windows 10 not validated.' }
} catch { Record 'Windows 11 x64' 'FAIL' 'Could not verify OS build.' }
Check-Version 'blood'
Check-Version 'clang'
Check-Version 'lld-link'
$blood = Find-App 'blood'
if ($blood) {
    $temp = Join-Path ([IO.Path]::GetTempPath()) ('KiraraPreflight-' + [Guid]::NewGuid().ToString('N'))
    $entered = $false
    try {
        New-Item -ItemType Directory -Path $temp | Out-Null
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'blood-fixture\main.blood') -Destination $temp
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'blood-fixture\package.blood') -Destination $temp
        Push-Location -LiteralPath $temp
        $entered = $true
        foreach ($cmd in @('check','test','lint')) {
            $output = Run-Native -Exe $blood -Arguments @($cmd)
            Write-Host $output
            if ($cmd -eq 'test' -and ($output -notmatch '1 passed' -or $output -match '[1-9]\d* (refused|failed)')) { throw 'Expected exactly one passing fixture test.' }
        }
        $binary = Join-Path $temp 'kirara-preflight.exe'
        $output = Run-Native -Exe $blood -Arguments @('build','--dev','-o',$binary)
        Write-Host $output
        if (-not (Test-Path -LiteralPath $binary -PathType Leaf)) { throw 'No output executable.' }
        $sentinel = Run-Native -Exe $binary -Arguments @()
        if ($sentinel.Trim() -cne 'KIRARA_PREFLIGHT_OK') { throw 'Unexpected fixture stdout.' }
        Record 'Blood fixture / linker' 'PASS' 'check/test/lint/build/run succeeded.'
    } catch {
        Record 'Blood fixture / linker' 'FAIL' $_.Exception.Message
    } finally {
        if ($entered) { Pop-Location }
        # Only remove the fresh, generated temporary directory owned by this test.
        if (Test-Path -LiteralPath $temp) {
            Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
} else { Record 'Blood fixture / linker' 'SKIP' 'Blood unavailable.' }

$dotnet = Find-App 'dotnet'
if (-not $dotnet) { Record '.NET SDK x64' 'FAIL' 'dotnet not on PATH.' }
else {
    try {
        $sdk = Run-Native -Exe $dotnet -Arguments @('--list-sdks')
        $info = Run-Native -Exe $dotnet -Arguments @('--info')
        if ($sdk -notmatch '(?m)^([1-9][0-9]+)\.' -or $info -notmatch '(?im)^\s*Architecture:\s*x64\s*$') {
            throw 'Godot 4.8 requires a compatible .NET SDK >=10 x64.'
        }
        Record '.NET SDK x64' 'PASS' (($sdk -split "`n") -join '; ')
    } catch { Record '.NET SDK x64' 'FAIL' $_.Exception.Message }
}
if (-not $GodotExe) { $GodotExe = Find-App 'godot' }
if (-not $GodotExe -or -not (Test-Path -LiteralPath $GodotExe -PathType Leaf)) {
    Record 'Godot .NET' 'FAIL' 'Provide -GodotExe with the full path of Godot 4.8 .NET executable.'
} else {
    try {
        $godotPath = (Resolve-Path -LiteralPath $GodotExe).Path
        # Windows GUI editor may not write redirected output; use paired console binary when present.
        if ($godotPath -notmatch '_console\.exe$') {
            $console = [IO.Path]::Combine([IO.Path]::GetDirectoryName($godotPath),([IO.Path]::GetFileNameWithoutExtension($godotPath) + '_console.exe'))
            if (Test-Path -LiteralPath $console -PathType Leaf) { $godotPath = $console }
        }
        $version = Run-Native -Exe $godotPath -Arguments @('--version')
        if ($version -notmatch '^4\.8(?:\.|$)' -or $version -notmatch '\.mono\.') { throw 'Expected Godot 4.8 .NET/mono edition. Verify exact version and console executable.' }
        Record 'Godot .NET' 'PASS' $version
    } catch { Record 'Godot .NET' 'FAIL' $_.Exception.Message }
}
Check-Version 'ollama' -Optional
try {
    $tags = Invoke-RestMethod -Uri 'http://127.0.0.1:11434/api/tags' -TimeoutSec 5
    $model = @($tags.models | Where-Object { $_.name -eq 'qwen3:0.6b' }) | Select-Object -First 1
    if (-not $model) { Record 'Ollama model' 'SKIP' 'qwen3:0.6b not installed; rules provider remains available.' }
    else {
        Record 'Ollama model' 'PASS' ("Local tag qwen3:0.6b; digest " + $model.digest)
        if ($ProbeModel) {
            try {
                $body = @{
                    model = 'qwen3:0.6b'
                    stream = $false
                    messages = @(@{ role='user'; content='Return the JSON object {"status":"ok"} only.' })
                    format = @{ type='object'; properties=@{status=@{type='string';enum=@('ok')}};required=@('status');additionalProperties=$false }
                    options = @{ temperature=0;num_predict=64 }
                    think = $false
                } | ConvertTo-Json -Depth 12
                $answer = Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:11434/api/chat' -ContentType 'application/json' -Body $body -TimeoutSec 60
                $content = $answer.message.content | ConvertFrom-Json
                if ($content.status -cne 'ok' -or @($content.PSObject.Properties).Count -ne 1) { throw 'Model did not return expected object.' }
                Record 'Ollama JSON probe' 'PASS' 'One structured response, no tools.'
            } catch { Record 'Ollama JSON probe' 'FAIL' $_.Exception.Message }
        } else { Record 'Ollama JSON probe' 'SKIP' 'Use -ProbeModel to perform optional inference.' }
    }
} catch { Record 'Ollama local' 'SKIP' 'Service unavailable; rules provider remains available.' }
Record 'Godot C# <-> Blood IPC' 'SKIP' 'Product bridge not implemented in Phase 1.'
Record 'Product SQLite save/restore' 'SKIP' 'Integration not implemented in Phase 1.'
Record 'Product rendering / performance' 'SKIP' 'Requires integrated simulator and hardware benchmark.'
Write-Host "`n=== SETUP PREFLIGHT ONLY ==="
$results | Format-Table -AutoSize -Wrap
if (@($results | Where-Object Result -eq 'FAIL').Count -gt 0) {
    Write-Host 'Mandatory check or selected probe failed. Review before implementation.' -ForegroundColor Red
    exit 1
}
Write-Host 'No preflight failures. SKIP entries remain unverified; product not certified.' -ForegroundColor Yellow
exit 0
