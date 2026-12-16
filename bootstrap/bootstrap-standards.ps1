#requires -Version 5.1
<#
.SYNOPSIS
    Detects the project stack and imports Personal Engineering Standards from GitHub.

.DESCRIPTION
    Place this script in a project folder (next to bootstrap-standards.bat for a
    double-click experience) and run it. It fetches the playbook from GitHub into
    a temporary folder, detects the project stack, and runs init-project.ps1.

    If no stack is detected, the script asks for the stacks interactively. Pass
    -Stacks to skip detection and provide them explicitly.

.EXAMPLE
    .\bootstrap-standards.ps1

.EXAMPLE
    .\bootstrap-standards.ps1 -Stacks dotnet,angular -Ai codex,claude

.EXAMPLE
    .\bootstrap-standards.ps1 -PlaybookPath ..\rules -DryRun
#>
[CmdletBinding()]
param(
    [string]$Path = (Get-Location).Path,

    [string]$Name,

    [string[]]$Stacks = @(),

    [string[]]$Ai = @(),

    [ValidateSet('jira', 'github', 'linear', 'azure')]
    [string]$TaskTool = 'jira',

    [string]$JiraKey,

    [string]$Repo = 'https://github.com/phscezario/rules.git',

    [string]$Ref = 'main',

    [string]$PlaybookPath,

    [switch]$Force,

    [switch]$DryRun,

    [switch]$KeepScript
)

$ErrorActionPreference = 'Stop'

$validStacks = @('dotnet', 'node', 'javascript', 'typescript', 'react', 'angular', 'vue', 'docker', 'kubernetes', 'terraform', 'gh-actions')
$validAi = @('codex', 'opencode', 'claude', 'copilot', 'cursor', 'gemini', 'ia')

function ConvertTo-NormalizedList {
    param([string[]]$Items)

    $result = New-Object System.Collections.Generic.List[string]
    foreach ($item in $Items) {
        foreach ($part in ($item -split ',')) {
            $value = $part.Trim().ToLowerInvariant()
            if ($value -and -not $result.Contains($value)) {
                $result.Add($value)
            }
        }
    }

    return $result.ToArray()
}

$stacksProvided = $Stacks.Count -gt 0
$aiProvided = $Ai.Count -gt 0
$Stacks = @(ConvertTo-NormalizedList -Items $Stacks)
$Ai = @(ConvertTo-NormalizedList -Items $Ai)

if ($stacksProvided -and $Stacks.Count -eq 1 -and $Stacks[0] -eq 'none') {
    $Stacks = @()
}

foreach ($stack in $Stacks) {
    if ($validStacks -notcontains $stack) {
        throw "Unknown stack '$stack'. Valid stacks: $($validStacks -join ', ')"
    }
}

foreach ($agent in $Ai) {
    if ($validAi -notcontains $agent) {
        throw "Unknown AI adapter '$agent'. Valid adapters: $($validAi -join ', ')"
    }
}

if ([System.IO.Path]::IsPathRooted($Path)) {
    $targetPath = [System.IO.Path]::GetFullPath($Path)
}
else {
    $targetPath = [System.IO.Path]::GetFullPath((Join-Path (Get-Location).Path $Path))
}

if (-not (Test-Path -LiteralPath $targetPath -PathType Container)) {
    throw "Target directory not found: $targetPath"
}

if ([string]::IsNullOrWhiteSpace($Name)) {
    $trimmed = $targetPath.TrimEnd('\', '/')
    $Name = Split-Path -Leaf $trimmed
}

if ([string]::IsNullOrWhiteSpace($Name)) {
    $Name = 'Project'
}

function Get-ProjectFiles {
    param([Parameter(Mandatory = $true)][string]$Root)

    $excluded = @(
        '.git', 'node_modules', 'bin', 'obj', 'dist', 'build', 'out', 'artifacts',
        'coverage', '.next', '.nuxt', '.angular', '.venv', 'venv', '.terraform',
        '__pycache__', '.opencode'
    )
    $files = New-Object System.Collections.Generic.List[string]
    $pending = New-Object System.Collections.Generic.Stack[string]
    $prefixLength = $Root.TrimEnd('\', '/').Length + 1
    $pending.Push($Root)

    while ($pending.Count -gt 0) {
        $directory = $pending.Pop()
        try {
            foreach ($file in [System.IO.Directory]::GetFiles($directory)) {
                $relative = $file.Substring($prefixLength) -replace '\\', '/'
                $files.Add($relative)
            }

            foreach ($child in [System.IO.Directory]::GetDirectories($directory)) {
                $childName = [System.IO.Path]::GetFileName($child)
                if ($excluded -notcontains $childName) {
                    $pending.Push($child)
                }
            }
        }
        catch {
            continue
        }
    }

    return $files.ToArray()
}

function Test-FilePattern {
    param(
        [Parameter(Mandatory = $true)][string]$Pattern,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$FileList
    )

    foreach ($file in $FileList) {
        if ($file -match $Pattern) {
            return $true
        }
    }

    return $false
}

$fileList = @(Get-ProjectFiles -Root $targetPath)
$packageJsonPath = Join-Path $targetPath 'package.json'
$hasPackageJson = Test-Path -LiteralPath $packageJsonPath -PathType Leaf
$packageText = ''
if ($hasPackageJson) {
    $packageText = [System.IO.File]::ReadAllText($packageJsonPath)
}

function Test-AnyDependency {
    param([string[]]$Names)

    foreach ($dependency in $Names) {
        $pattern = '"' + [regex]::Escape($dependency) + '"\s*:'
        if ($packageText -match $pattern) {
            return $true
        }
    }

    return $false
}

function Add-DetectedStack {
    param(
        [Parameter(Mandatory = $true)][string]$Stack,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$List
    )

    if (-not $List.Contains($Stack)) {
        $List.Add($Stack)
    }
}

$detectedStacks = New-Object System.Collections.Generic.List[string]

if (Test-FilePattern -Pattern '\.(sln|slnx|csproj|fsproj|vbproj)$' -FileList $fileList) {
    Add-DetectedStack -Stack 'dotnet' -List $detectedStacks
}

if ($hasPackageJson) {
    $hasAngular = (Test-Path -LiteralPath (Join-Path $targetPath 'angular.json')) -or (Test-AnyDependency -Names @('@angular/core'))
    $hasReact = (Test-AnyDependency -Names @('react', 'react-dom', 'next', 'expo', 'react-native')) -or (Test-FilePattern -Pattern '(^|/)next\.config\.' -FileList $fileList)
    $hasVue = (Test-AnyDependency -Names @('vue', 'nuxt')) -or (Test-FilePattern -Pattern '(^|/)(nuxt|vue)\.config\.' -FileList $fileList)
    $hasAnyFramework = $hasAngular -or $hasReact -or $hasVue

    $hasServerDependencies = Test-AnyDependency -Names @('express', 'fastify', 'koa', '@nestjs/core', '@hapi/hapi', 'hapi', 'hono', 'socket.io')
    $hasTypeScript = (Test-Path -LiteralPath (Join-Path $targetPath 'tsconfig.json')) -or (Test-AnyDependency -Names @('typescript')) -or (Test-FilePattern -Pattern '\.(ts|tsx|mts|cts)$' -FileList $fileList)
    $hasBrowserHint = (Test-FilePattern -Pattern '(^|/)(public/)?index\.html$' -FileList $fileList) -or (Test-AnyDependency -Names @('vite', 'webpack', 'parcel', 'esbuild', 'react-scripts')) -or (Test-FilePattern -Pattern '(^|/)vite\.config\.' -FileList $fileList)

    if ($hasAnyFramework) {
        if ($hasAngular) {
            Add-DetectedStack -Stack 'angular' -List $detectedStacks
        }
        if ($hasReact) {
            Add-DetectedStack -Stack 'react' -List $detectedStacks
        }
        if ($hasVue) {
            Add-DetectedStack -Stack 'vue' -List $detectedStacks
        }
        if ($hasServerDependencies) {
            Add-DetectedStack -Stack 'node' -List $detectedStacks
        }
    }
    elseif ($hasServerDependencies -or -not $hasBrowserHint) {
        Add-DetectedStack -Stack 'node' -List $detectedStacks
        if ($hasTypeScript) {
            Add-DetectedStack -Stack 'typescript' -List $detectedStacks
        }
    }
    else {
        Add-DetectedStack -Stack 'javascript' -List $detectedStacks
        if ($hasTypeScript) {
            Add-DetectedStack -Stack 'typescript' -List $detectedStacks
        }
    }
}

if (Test-FilePattern -Pattern '(^|/)dockerfile(\..*)?$|(^|/)(docker-)?compose(\..*)?\.ya?ml$' -FileList $fileList) {
    Add-DetectedStack -Stack 'docker' -List $detectedStacks
}

if (Test-FilePattern -Pattern '(^|/)(k8s|kubernetes|helm|charts)/|(^|/)(chart\.ya?ml|kustomization\.ya?ml)$' -FileList $fileList) {
    Add-DetectedStack -Stack 'kubernetes' -List $detectedStacks
}

if (Test-FilePattern -Pattern '\.(tf|tfvars)$' -FileList $fileList) {
    Add-DetectedStack -Stack 'terraform' -List $detectedStacks
}

if (Test-FilePattern -Pattern '^\.github/workflows/.+\.ya?ml$' -FileList $fileList) {
    Add-DetectedStack -Stack 'gh-actions' -List $detectedStacks
}

if (-not $stacksProvided) {
    $ordered = New-Object System.Collections.Generic.List[string]
    foreach ($stack in $validStacks) {
        if ($detectedStacks.Contains($stack)) {
            $ordered.Add($stack)
        }
    }
    $Stacks = $ordered.ToArray()

    if ($Stacks.Count -eq 0) {
        Write-Host ''
        Write-Host 'No project type was detected automatically.'
        Write-Host "Available stacks: $($validStacks -join ', ')"
        if ([Console]::IsInputRedirected) {
            throw 'No stacks detected. Pass -Stacks (for example -Stacks dotnet,angular) or -Stacks none.'
        }

        $answer = Read-Host 'Enter stacks separated by commas (or "none")'
        if ([string]::IsNullOrWhiteSpace($answer)) {
            throw 'No stacks provided.'
        }

        if ($answer.Trim().ToLowerInvariant() -eq 'none') {
            $Stacks = @()
        }
        else {
            $Stacks = @(ConvertTo-NormalizedList -Items @($answer))
            foreach ($stack in $Stacks) {
                if ($validStacks -notcontains $stack) {
                    throw "Unknown stack '$stack'. Valid stacks: $($validStacks -join ', ')"
                }
            }
        }
    }
}

if (-not $aiProvided) {
    $detectedAi = New-Object System.Collections.Generic.List[string]
    if ((Test-Path -LiteralPath (Join-Path $targetPath '.opencode')) -or (Test-Path -LiteralPath (Join-Path $targetPath 'opencode.json')) -or (Test-Path -LiteralPath (Join-Path $targetPath 'opencode.jsonc'))) {
        $detectedAi.Add('opencode')
    }
    if ((Test-Path -LiteralPath (Join-Path $targetPath '.claude')) -or (Test-Path -LiteralPath (Join-Path $targetPath 'CLAUDE.md'))) {
        $detectedAi.Add('claude')
    }
    if (Test-Path -LiteralPath (Join-Path $targetPath '.cursor')) {
        $detectedAi.Add('cursor')
    }
    if ((Test-Path -LiteralPath (Join-Path $targetPath 'GEMINI.md')) -or (Test-Path -LiteralPath (Join-Path $targetPath '.gemini'))) {
        $detectedAi.Add('gemini')
    }
    if (Test-Path -LiteralPath (Join-Path $targetPath '.github/copilot-instructions.md')) {
        $detectedAi.Add('copilot')
    }
    if (Test-Path -LiteralPath (Join-Path $targetPath '.ia')) {
        $detectedAi.Add('ia')
    }
    if ($detectedAi.Count -eq 0) {
        $detectedAi.Add('ia')
    }
    $Ai = $detectedAi.ToArray()
}

$stacksLabel = 'none'
if ($Stacks.Count -gt 0) {
    $stacksLabel = $Stacks -join ', '
}

Write-Host ''
Write-Host "Project: $Name"
Write-Host "Target:  $targetPath"
Write-Host "Stacks:  $stacksLabel"
Write-Host "AI:      $($Ai -join ', ')"
Write-Host ''

$tempRoot = $null

try {
    if (-not [string]::IsNullOrWhiteSpace($PlaybookPath)) {
        if ([System.IO.Path]::IsPathRooted($PlaybookPath)) {
            $playbookRoot = (Resolve-Path -LiteralPath $PlaybookPath).Path
        }
        else {
            $playbookRoot = (Resolve-Path -LiteralPath (Join-Path (Get-Location).Path $PlaybookPath)).Path
        }
    }
    else {
        $git = Get-Command git -ErrorAction SilentlyContinue
        if (-not $git) {
            throw 'git is required to fetch the playbook from GitHub. Install git or pass -PlaybookPath.'
        }

        $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('phscezario-rules-' + [System.Guid]::NewGuid().ToString('N'))
        Write-Host "Fetching playbook from $Repo ($Ref)..."

        # Windows PowerShell 5.1 turns native stderr into NativeCommandError when
        # ErrorActionPreference is Stop, so check the exit code instead.
        $ErrorActionPreference = 'Continue'
        $cloneOutput = & git clone --quiet --depth 1 --branch $Ref $Repo $tempRoot 2>&1
        $cloneExitCode = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'

        if ($cloneExitCode -ne 0) {
            $details = ($cloneOutput | ForEach-Object { $_.ToString() }) -join "`n"
            throw "Failed to fetch playbook from $Repo (ref '$Ref').`n$details"
        }

        $playbookRoot = $tempRoot
    }

    $initScript = Join-Path $playbookRoot 'tooling\scripts\init-project.ps1'
    if (-not (Test-Path -LiteralPath $initScript -PathType Leaf)) {
        throw "Playbook init script not found: $initScript"
    }

    $initArgs = @{
        Path     = $targetPath
        Name     = $Name
        Ai       = $Ai
        TaskTool = $TaskTool
    }
    if ($Stacks.Count -gt 0) {
        $initArgs['Stacks'] = $Stacks
    }
    if (-not [string]::IsNullOrWhiteSpace($JiraKey)) {
        $initArgs['JiraKey'] = $JiraKey
    }
    if ($Force) {
        $initArgs['Force'] = $true
    }
    if ($DryRun) {
        $initArgs['DryRun'] = $true
    }

    & $initScript @initArgs
}
finally {
    if ($tempRoot -and (Test-Path -LiteralPath $tempRoot)) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Remove the bootstrap copy after a successful run. Keep it on dry-run, on
# failure, when -KeepScript is passed, or when running inside the playbook repo.
if (-not $DryRun -and -not $KeepScript -and -not [string]::IsNullOrWhiteSpace($PSCommandPath)) {
    $scriptFullPath = [System.IO.Path]::GetFullPath($PSCommandPath)
    $scriptDirectory = Split-Path -Parent $scriptFullPath
    $isPlaybookCheckout = $false

    if ((Split-Path -Leaf $scriptDirectory) -eq 'bootstrap') {
        $repoCandidate = Split-Path -Parent $scriptDirectory
        $hasInitScript = Test-Path -LiteralPath (Join-Path $repoCandidate 'tooling\scripts\init-project.ps1') -PathType Leaf
        $hasVersionFile = Test-Path -LiteralPath (Join-Path $repoCandidate 'VERSION') -PathType Leaf
        if ($hasInitScript -and $hasVersionFile) {
            $isPlaybookCheckout = $true
        }
    }

    if (-not $isPlaybookCheckout -and (Test-Path -LiteralPath $scriptFullPath -PathType Leaf)) {
        try {
            Remove-Item -LiteralPath $scriptFullPath -Force -ErrorAction Stop
            Write-Host "Removed bootstrap script: $scriptFullPath"
        }
        catch {
            Write-Warning "Could not remove bootstrap script: $($_.Exception.Message)"
        }
    }
}
