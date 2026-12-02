param(
  [Parameter(Mandatory = $true)][string]$LazarusDir,
  [string]$Compiler,
  [switch]$Preview
)
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$lazarusRoot = (Resolve-Path -LiteralPath $LazarusDir).Path
if (-not $Compiler) {
  $candidates = @(Get-ChildItem -LiteralPath (Join-Path $lazarusRoot 'fpc') -Filter fpc.exe -Recurse)
  if ($candidates.Count -ne 1) { throw 'Specify -Compiler explicitly.' }
  $Compiler = $candidates[0].FullName
}
$buildDir = Join-Path $projectRoot 'build'
New-Item -ItemType Directory -Force $buildDir | Out-Null
& (Join-Path $lazarusRoot 'lazbuild.exe') "--lazarusdir=$lazarusRoot" "--compiler=$Compiler" "--pcp=$buildDir/pcp" (Join-Path $projectRoot 'lazopenfile.lpk')
if ($LASTEXITCODE -ne 0) { throw 'Package build failed.' }
$cpu = (& $Compiler -iTP | Select-Object -Last 1).Trim()
$os = (& $Compiler -iTO | Select-Object -Last 1).Trim()
$target = "$cpu-$os"
$common = @("-Fu$projectRoot/src", "-Fu$lazarusRoot/components/lazutils/lib/$target", "-FU$buildDir", "-FE$buildDir", '-gl', '-Cr', '-Co', '-Sa')
& $Compiler @common (Join-Path $projectRoot 'tests/testcore.lpr')
if ($LASTEXITCODE -ne 0) { throw 'Tests build failed.' }
& (Join-Path $buildDir 'testcore.exe') (Join-Path $buildDir 'tests-data')
if ($LASTEXITCODE -ne 0) { throw 'Tests failed.' }
if ($Preview) {
  $gui = @("-Fu$lazarusRoot/lcl/units/$target", "-Fu$lazarusRoot/lcl/units/$target/win32",
    "-Fu$lazarusRoot/components/ideintf/units/$target/win32",
    "-Fu$lazarusRoot/components/buildintf/units/$target",
    "-Fu$lazarusRoot/components/lazcontrols/lib/$target/win32",
    "-Fu$lazarusRoot/components/lazdebuggers/lazdebuggerintf/lib/$target",
    "-Fu$lazarusRoot/components/debuggerintf/lib/$target",
    "-Fu$lazarusRoot/components/freetype/lib/$target")
  & $Compiler @common @gui '-dLCL' '-dLCLwin32' (Join-Path $projectRoot 'tests/dialogpreview.lpr')
  if ($LASTEXITCODE -ne 0) { throw 'Preview build failed.' }
}
