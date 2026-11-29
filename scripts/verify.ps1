# scripts/verify.ps1 - Harness verification feedback loop
# Auto-detects the toolchain (root or monorepo backend/ + frontend/) and runs tests.
# Override with env var VERIFY_CMD.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/verify.ps1
# Exit: 0 = all checks passed (or no toolchain detected, with warning); 1 = failure

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location -Path $root

$script:failed = $false
$script:ran = 0

function Write-Step([string]$Name) {
    Write-Host ""
    Write-Host "==> $Name" -ForegroundColor Cyan
}

function Invoke-Check([string]$Name, [string]$Command, [string[]]$Arguments) {
    Write-Step $Name
    $script:ran++
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $Name (exit $LASTEXITCODE)" -ForegroundColor Red
        $script:failed = $true
    } else {
        Write-Host "PASSED: $Name" -ForegroundColor Green
    }
}

function Has-Command([string]$Name) {
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

# Prefer npm.cmd on Windows: npm.ps1 may be blocked by ExecutionPolicy (see design.md R6).
function Get-NpmCommand() {
    if (Has-Command 'npm.cmd') { return 'npm.cmd' }
    return 'npm'
}

# 0) Explicit override
if ($env:VERIFY_CMD) {
    Write-Step "Custom VERIFY_CMD"
    $script:ran++
    Invoke-Expression $env:VERIFY_CMD
    if ($LASTEXITCODE -ne 0) { $script:failed = $true }
}

# 1) Node.js (package.json with a test script)
if ((Test-Path 'package.json') -and (Has-Command 'npm')) {
    $pkg = Get-Content 'package.json' -Raw | ConvertFrom-Json
    $testScript = $null
    if ($pkg.scripts) { $testScript = $pkg.scripts.test }
    if ($testScript -and $testScript -notmatch 'no test specified') {
        if (-not (Test-Path 'node_modules')) {
            Write-Host "WARN: node_modules missing, run npm install first" -ForegroundColor Yellow
        } else {
            Invoke-Check 'npm test' (Get-NpmCommand) @('test', '--silent')
        }
    } else {
        Write-Host "SKIP: package.json has no test script" -ForegroundColor Yellow
    }
}

# 2) Maven
if (Test-Path 'pom.xml') {
    if (Has-Command 'mvn') {
        Invoke-Check 'mvn test' 'mvn' @('-q', '-B', 'test')
    } else {
        Write-Host "WARN: pom.xml found but mvn not on PATH, skipped" -ForegroundColor Yellow
    }
}

# 3) Gradle
if ((Test-Path 'build.gradle') -or (Test-Path 'build.gradle.kts')) {
    if (Test-Path 'gradlew.bat') {
        Invoke-Check 'gradlew test' '.\gradlew.bat' @('test', '--console=plain')
    } elseif (Has-Command 'gradle') {
        Invoke-Check 'gradle test' 'gradle' @('test', '--console=plain')
    } else {
        Write-Host "WARN: Gradle project found but gradlew/gradle missing, skipped" -ForegroundColor Yellow
    }
}

# 4) .NET
$dotnetProject = Get-ChildItem -File -Recurse -Depth 2 -Include *.sln,*.csproj -ErrorAction SilentlyContinue | Select-Object -First 1
if ($dotnetProject) {
    if (Has-Command 'dotnet') {
        Invoke-Check 'dotnet test' 'dotnet' @('test', '--nologo', '-v', 'q')
    } else {
        Write-Host "WARN: .NET project found but dotnet missing, skipped" -ForegroundColor Yellow
    }
}

# 5) Python
if ((Test-Path 'pyproject.toml') -or (Test-Path 'pytest.ini') -or (Test-Path 'tests') -or (Test-Path 'test')) {
    if (Has-Command 'python') {
        Write-Step 'pytest'
        $script:ran++
        python -m pytest -q
        if ($LASTEXITCODE -ne 0) {
            Write-Host "FAILED: pytest (exit $LASTEXITCODE)" -ForegroundColor Red
            Write-Host "HINT: if pytest is not installed, run: python -m pip install pytest" -ForegroundColor Yellow
            $script:failed = $true
        } else {
            Write-Host "PASSED: pytest" -ForegroundColor Green
        }
    } else {
        Write-Host "WARN: Python project found but python missing, skipped" -ForegroundColor Yellow
    }
}

# 6) Monorepo: backend (Maven)
if (Test-Path 'backend/pom.xml') {
    if (Has-Command 'mvn') {
        Invoke-Check 'mvn test (backend)' 'mvn' @('-f', 'backend/pom.xml', '-q', '-B', 'test')
    } else {
        Write-Host "WARN: backend/pom.xml found but mvn not on PATH, skipped" -ForegroundColor Yellow
    }
}

# 7) Monorepo: frontend (Node)
if (Test-Path 'frontend/package.json') {
    $fePkg = Get-Content 'frontend/package.json' -Raw | ConvertFrom-Json
    $feTest = $null
    if ($fePkg.scripts) { $feTest = $fePkg.scripts.test }
    if (-not $feTest -or $feTest -match 'no test specified') {
        Write-Host "SKIP: frontend/package.json has no test script" -ForegroundColor Yellow
    } elseif (-not (Has-Command 'npm')) {
        Write-Host "WARN: frontend/package.json found but npm not on PATH, skipped" -ForegroundColor Yellow
    } elseif (-not (Test-Path 'frontend/node_modules')) {
        Write-Host "WARN: frontend/node_modules missing, run: npm --prefix frontend install" -ForegroundColor Yellow
    } else {
        Invoke-Check 'npm test (frontend)' (Get-NpmCommand) @('--prefix', 'frontend', 'test', '--', '--run')
    }
}

# Summary
Write-Host ""
if ($script:ran -eq 0) {
    Write-Host "WARN: no runnable test toolchain detected (Node/Maven/Gradle/.NET/Python)." -ForegroundColor Yellow
    Write-Host "HINT: this script takes over once code exists; or set VERIFY_CMD to a custom command." -ForegroundColor Yellow
    exit 0
}

if ($script:failed) {
    Write-Host "RESULT: FAIL - fix failures before claiming completion." -ForegroundColor Red
    exit 1
} else {
    Write-Host "RESULT: PASS - $script:ran check group(s) executed." -ForegroundColor Green
    exit 0
}
