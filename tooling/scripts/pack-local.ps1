#requires -Version 5.1
<#
.SYNOPSIS
    Packs the npm config packages and the .NET standards package into artifacts/.

.DESCRIPTION
    Produces installable tarballs/NuGet packages for projects that use the
    playbook before the packages are published to npm and NuGet.

.EXAMPLE
    .\tooling\scripts\pack-local.ps1

.EXAMPLE
    .\tooling\scripts\pack-local.ps1 -Output C:\packages\phscezario
#>
[CmdletBinding()]
param(
    [string]$Output
)

$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if ([string]::IsNullOrWhiteSpace($Output)) {
    $Output = Join-Path $root 'artifacts'
}

$npmOutput = Join-Path $Output 'npm'
$nugetOutput = Join-Path $Output 'nuget'

New-Item -ItemType Directory -Path $npmOutput -Force | Out-Null
New-Item -ItemType Directory -Path $nugetOutput -Force | Out-Null

$packages = @('eslint-config', 'prettier-config', 'stylelint-config', 'commitlint-config')

foreach ($package in $packages) {
    $packageDir = Join-Path $root "tooling\packages\$package"
    Write-Host "Packing npm package $package..."
    Push-Location $packageDir
    try {
        # npm writes notices to stderr; Windows PowerShell 5.1 turns that into a
        # NativeCommandError when ErrorActionPreference is Stop, so check the exit code.
        $ErrorActionPreference = 'Continue'
        & npm pack --pack-destination $npmOutput --silent 2>&1 | Out-Null
        $exitCode = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($exitCode -ne 0) {
            throw "npm pack failed for $package (exit code $exitCode)"
        }
    }
    finally {
        Pop-Location
    }
}

$project = Join-Path $root 'tooling\dotnet\Phscezario.Engineering\Phscezario.Engineering.csproj'
Write-Host 'Packing NuGet package Phscezario.Engineering...'
& dotnet pack $project -c Release -o $nugetOutput -v minimal
if ($LASTEXITCODE -ne 0) {
    throw "dotnet pack failed (exit code $LASTEXITCODE)"
}

Write-Host ''
Write-Host "npm tarballs: $npmOutput"
Write-Host "NuGet package: $nugetOutput"
