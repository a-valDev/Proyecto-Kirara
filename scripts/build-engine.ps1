$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$engine = Join-Path $root "engine"
$binary = Join-Path $engine "bin\kirara.exe"

function Invoke-Blood {
    param([string[]]$Arguments)

    & blood @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "Blood failed: $($Arguments -join ' ')"
    }
}

Push-Location -LiteralPath $engine

try {
    Write-Host "`n=== VERSION ===" -ForegroundColor Cyan
    Invoke-Blood -Arguments @("--version")

    Write-Host "`n=== CHECK ===" -ForegroundColor Cyan
    Invoke-Blood -Arguments @("check")

    Write-Host "`n=== TEST ===" -ForegroundColor Cyan

    $output = @(Invoke-Blood -Arguments @("test"))
    $summary = $output -join "`n"

    Write-Host $summary

    $passed = $summary -match `
        '\bpassed=[1-9][0-9]*\b|\b[1-9][0-9]* passed\b'

    $failed = $summary -match `
        '(?<!\S)(failed|refused|skipped)=[1-9][0-9]*\b|(?<!\S)[1-9][0-9]* (failed|refused|skipped)\b'

    if (-not $passed -or $failed) {
        throw "Blood tests were not fully successful."
    }

    Write-Host "[PASS] Tests" -ForegroundColor Green

    Write-Host "`n=== LINT ===" -ForegroundColor Cyan
    Invoke-Blood -Arguments @("lint")

    Write-Host "`n=== BUILD ===" -ForegroundColor Cyan

    New-Item -ItemType Directory `
        -Path (Join-Path $engine "bin") `
        -Force | Out-Null

    Invoke-Blood -Arguments @(
        "build", "--dev", "-o", $binary
    )

    if (-not (Test-Path -LiteralPath $binary)) {
        throw "Executable not generated."
    }

    Write-Host "`n=== RUN ===" -ForegroundColor Cyan

    $result = & $binary

    if ($LASTEXITCODE -ne 0) {
        throw "Engine execution failed."
    }

    Write-Host $result

    if (($result -join "`n").Trim() -ne `
        "Project Kirara | Core preflight OK") {
        throw "Unexpected preflight output."
    }

    Write-Host "`nENGINE PREFLIGHT PASS" -ForegroundColor Green
    Write-Host "Executable: $binary"
}
finally {
    Pop-Location
}