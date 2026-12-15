$ErrorActionPreference = 'Stop'

$dockerDir = $PSScriptRoot
$buildRoot = Split-Path -Parent $dockerDir
$outDir = Join-Path $buildRoot 'out'

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'docker command not found. Install Docker Desktop and start it first.'
}

New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$image = 'pxserialization-linux:4.1.2'

& docker build -t $image -f (Join-Path $dockerDir 'Dockerfile') $buildRoot
if ($LASTEXITCODE -ne 0) { throw 'docker build failed' }

& docker run --rm -v "${outDir}:/out" $image cp /src/build/cmake/libPxSerialization.so /out/libPxSerialization.so
if ($LASTEXITCODE -ne 0) { throw 'docker run failed' }

$so = Join-Path $outDir 'libPxSerialization.so'
Get-Item -LiteralPath $so | Select-Object FullName, Length, LastWriteTime | Format-List
