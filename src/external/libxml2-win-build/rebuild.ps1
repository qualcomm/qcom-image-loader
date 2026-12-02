[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$SourceDirectory,

    [ValidateSet('x64', 'Win32', 'ARM64')]
    [ValidateNotNullOrEmpty()]
    [string[]]$Platform = @('x64', 'Win32', 'ARM64'),

    [switch]$RunTests
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-CheckedNative {
    param([string]$Command, [string[]]$Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Command failed with exit code $LASTEXITCODE."
    }
}

foreach ($command in @('git', 'cmake', 'ctest')) {
    Get-Command $command -ErrorAction Stop | Out-Null
}

$sourceRoot = (Resolve-Path -LiteralPath $SourceDirectory).Path
$expectedRevision = 'de918d45e1b2276a28a4cd32bcf556bef65284e4'
$revision = & git -C $sourceRoot rev-parse HEAD
if ($LASTEXITCODE -ne 0 -or $revision -ne $expectedRevision) {
    throw 'SourceDirectory must be the upstream libxml2 v2.13.5 checkout.'
}
$sourceChanges = & git -C $sourceRoot status --porcelain --untracked-files=no
if ($LASTEXITCODE -ne 0 -or $sourceChanges) {
    throw 'The upstream checkout must have no tracked modifications.'
}

foreach ($targetPlatform in $Platform) {
    $buildRoot = Join-Path $sourceRoot "build/qil-$targetPlatform"
    $nativeTests = if ($targetPlatform -eq 'ARM64') { 'OFF' } else { 'ON' }
    $configureArguments = @(
        '-S', $sourceRoot, '-B', $buildRoot,
        '-G', 'Visual Studio 16 2019', '-A', $targetPlatform, '-T', 'v142',
        '-DCMAKE_CONFIGURATION_TYPES=Release',
        '-DBUILD_SHARED_LIBS=OFF',
        '-DLIBXML2_WITH_ICONV=OFF', '-DLIBXML2_WITH_LZMA=OFF',
        '-DLIBXML2_WITH_ZLIB=OFF', '-DLIBXML2_WITH_ICU=OFF',
        '-DLIBXML2_WITH_PYTHON=OFF', '-DLIBXML2_WITH_HTTP=ON',
        '-DLIBXML2_WITH_ISO8859X=ON',
        "-DLIBXML2_WITH_TESTS=$nativeTests",
        "-DLIBXML2_WITH_PROGRAMS=$nativeTests",
        '-DCMAKE_INTERPROCEDURAL_OPTIMIZATION=OFF',
        '-DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDLL'
    )
    Invoke-CheckedNative cmake $configureArguments
    Invoke-CheckedNative cmake @('--build', $buildRoot, '--config', 'Release', '--parallel', '4')
    if ($RunTests -and $nativeTests -eq 'ON') {
        Invoke-CheckedNative ctest @('--test-dir', $buildRoot, '-C', 'Release', '--output-on-failure', '--timeout', '180')
    }
}

# Publish only after every requested build and test has succeeded.
foreach ($targetPlatform in $Platform) {
    $buildRoot = Join-Path $sourceRoot "build/qil-$targetPlatform"
    $destination = Join-Path $PSScriptRoot "build/$targetPlatform"
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $buildRoot 'Release/libxml2s.lib') -Destination (Join-Path $destination 'libxml2-static.lib')
}

$headerDestination = Join-Path $PSScriptRoot 'include/libxml'
Get-ChildItem -LiteralPath (Join-Path $sourceRoot 'include/libxml') -Filter '*.h' -File |
    Copy-Item -Destination $headerDestination
$generatedHeader = Join-Path $sourceRoot "build/qil-$($Platform[0])/libxml/xmlversion.h"
Copy-Item -LiteralPath $generatedHeader -Destination (Join-Path $headerDestination 'xmlversion.h')
Copy-Item -LiteralPath (Join-Path $sourceRoot 'Copyright') -Destination (Join-Path $PSScriptRoot 'Copyright.txt')

$checksumLines = Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'build') -Directory |
    ForEach-Object { Get-ChildItem -LiteralPath $_.FullName -Filter 'libxml2-static.lib' -File } |
    Sort-Object FullName | ForEach-Object {
        $relativePath = $_.FullName.Substring($PSScriptRoot.Length + 1).Replace('\', '/')
        '{0}  {1}' -f (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant(), $relativePath
    }
$checksumLines | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'SHA256SUMS') -Encoding ascii
