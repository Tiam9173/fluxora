param(
  [Parameter(Mandatory = $true)][string]$OutputDirectory,
  [switch]$Measure,
  [int]$Rounds = 30,
  [int]$Launches = 5,
  [string]$Scenarios = 'nodes,import,warm,navigation,scroll,idle,hidden',
  [int]$HoldSeconds = 0,
  [int]$SampleMs = 1000,
  [int]$StageSeconds = 60,
  [int]$RunTimeoutSeconds = 0,
  [int]$WindowCycles = 1,
  [int]$RestoreSeconds = 0,
  [switch]$NoForcedGc,
  [string]$AtlIncludeDirectory,
  [string]$AtlLibraryDirectory,
  [switch]$MeasureEachLaunch,
  [switch]$EagerTraffic,
  [switch]$Visual,
  [switch]$Trace
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$imageAssets = @(
  Get-ChildItem -LiteralPath (Join-Path $repo 'assets/images') -Directory -Recurse |
    ForEach-Object { [IO.Path]::GetRelativePath($repo, $_.FullName).Replace('\', '/') + '/' }
)
$output = [IO.Path]::GetFullPath($OutputDirectory)
if ($output.Equals($repo, [StringComparison]::OrdinalIgnoreCase) -or $output.StartsWith($repo + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
  throw 'Performance data and the disposable shell must be outside the repository.'
}
New-Item -ItemType Directory -Force -Path $output | Out-Null
$shellRoot = Join-Path $output 'shell'
# An isolated standard runner avoids production runner registry/single-instance work.
if (!(Test-Path -LiteralPath $shellRoot)) {
  & flutter create --no-pub --platforms windows,android --project-name fluxora_client_profile $shellRoot
  if ($LASTEXITCODE) { throw 'flutter create failed' }
  Set-Content -LiteralPath (Join-Path $shellRoot '.fluxora-profile-shell') -Value 'isolated-performance-shell'
}
if (!(Test-Path -LiteralPath (Join-Path $shellRoot '.fluxora-profile-shell'))) {
  throw 'Refusing to overwrite an unrecognized existing shell directory.'
}
$manifest = @{
  name = 'fluxora_client_profile'
  publish_to = 'none'
  environment = @{ sdk = '>=3.9.0 <4.0.0' }
  dependencies = @{
    flutter = @{ sdk = 'flutter' }
    fluxora = @{ path = $repo }
  }
  dependency_overrides = @{
    flutter_rust_bridge = '2.12.0'
    hotkey_manager_linux = @{ path = (Join-Path $repo 'plugins/hotkey_manager_linux') }
  }
  flutter = @{
    generate = $false
    'uses-material-design' = $true
    shaders = @('shaders/liquid_glass.frag')
    assets = @('assets/fonts/', 'assets/images/') + $imageAssets + @('assets/data/qure_icon_set.json')
    fonts = @(
      @{ family = 'JetBrainsMono'; fonts = @(@{ asset = 'assets/fonts/JetBrainsMono-Regular.ttf' }) }
      @{ family = 'Twemoji'; fonts = @(@{ asset = 'assets/fonts/Twemoji.Mozilla.ttf' }) }
      @{ family = 'Icons'; fonts = @(@{ asset = 'assets/fonts/Icons.ttf' }) }
      @{ family = 'HarmonyOS_Sans'; fonts = @(@{ asset = 'assets/fonts/HarmonyOS_Sans_SC_Regular.ttf' }) }
    )
  }
}
$utf8 = [Text.UTF8Encoding]::new($false)
[IO.File]::WriteAllText((Join-Path $shellRoot 'pubspec.yaml'), ($manifest | ConvertTo-Json -Depth 10), $utf8)
$entryUri = ([Uri](Join-Path $PSScriptRoot 'client_profile.dart')).AbsoluteUri
[IO.File]::WriteAllText((Join-Path $shellRoot 'lib/main.dart'), "import '$entryUri' as profile;`nFuture<void> main() => profile.main();`n", $utf8)
foreach ($directory in @('assets/fonts', 'assets/images', 'shaders')) {
  $target = Join-Path $shellRoot $directory
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
  Copy-Item -LiteralPath (Join-Path $repo $directory) -Destination (Split-Path -Parent $target) -Recurse -Force
}
New-Item -ItemType Directory -Force -Path (Join-Path $shellRoot 'assets/data') | Out-Null
Copy-Item -LiteralPath (Join-Path $repo 'assets/data/qure_icon_set.json') -Destination (Join-Path $shellRoot 'assets/data/qure_icon_set.json') -Force
$priorTemp = $env:TEMP
$priorTmp = $env:TMP
$priorInclude = $env:INCLUDE
$priorLib = $env:LIB
$priorCl = $env:CL
$priorLink = $env:LINK
if (($AtlIncludeDirectory -and !$AtlLibraryDirectory) -or
    (!$AtlIncludeDirectory -and $AtlLibraryDirectory)) {
  throw 'Provide both ATL include and library directories, or neither.'
}
if ($AtlIncludeDirectory) {
  $atlInclude = (Resolve-Path -LiteralPath $AtlIncludeDirectory).Path
  $atlLib = (Resolve-Path -LiteralPath $AtlLibraryDirectory).Path
  $env:INCLUDE = if ($priorInclude) { "$atlInclude;$priorInclude" } else { $atlInclude }
  $env:LIB = if ($priorLib) { "$atlLib;$priorLib" } else { $atlLib }
  $atlCompilerArgument = "/I`"$atlInclude`""
  $env:CL = if ($priorCl) { "$priorCl $atlCompilerArgument" } else { $atlCompilerArgument }
  $atlLinkArgument = "/LIBPATH:`"$atlLib`""
  $env:LINK = if ($priorLink) { "$priorLink $atlLinkArgument" } else { $atlLinkArgument }
}
try {
  $env:TEMP = $output
  $env:TMP = $output
  Push-Location $shellRoot
  try {
    & flutter pub get --offline
    if ($LASTEXITCODE) { throw 'Offline shell dependency resolution failed' }
    & flutter build windows --profile --no-pub --dart-define=FLUXORA_CLIENT_PERF=true
    if ($LASTEXITCODE) { throw 'Profile build failed' }
  } finally { Pop-Location }
  if ($Measure) {
    Push-Location $repo
    try {
      $driverArgs = @(
        "tool/performance/profile_driver.dart"
        "--exe=$shellRoot/build/windows/x64/runner/Profile/fluxora_client_profile.exe"
        "--out=$output/measurements"
        "--rounds=$Rounds"
        "--launches=$Launches"
        "--scenarios=$Scenarios"
        "--trace=$($Trace.IsPresent.ToString().ToLowerInvariant())"
        "--visual=$($Visual.IsPresent.ToString().ToLowerInvariant())"
        "--measure-each-launch=$($MeasureEachLaunch.IsPresent.ToString().ToLowerInvariant())"
        "--eager-traffic=$($EagerTraffic.IsPresent.ToString().ToLowerInvariant())"
      )
      if ($HoldSeconds -gt 0) {
        $driverArgs += "--hold-seconds=$HoldSeconds"
      }
      $driverArgs += "--sample-ms=$SampleMs"
      $driverArgs += "--stage-seconds=$StageSeconds"
      if ($RunTimeoutSeconds -gt 0) {
        $driverArgs += "--run-timeout-seconds=$RunTimeoutSeconds"
      }
      $driverArgs += "--window-cycles=$WindowCycles"
      $driverArgs += "--restore-seconds=$RestoreSeconds"
      $driverArgs += "--force-gc=$(!$NoForcedGc.IsPresent)".ToLowerInvariant()
      & dart run @driverArgs
      if ($LASTEXITCODE) { throw 'Profile measurements failed' }
    } finally { Pop-Location }
  }
} finally {
  $env:TEMP = $priorTemp
  $env:TMP = $priorTmp
  $env:INCLUDE = $priorInclude
  $env:LIB = $priorLib
  $env:CL = $priorCl
  $env:LINK = $priorLink
}
