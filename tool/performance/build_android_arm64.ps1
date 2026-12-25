<#
.SYNOPSIS
Builds the current client with a process-scoped, matching libclang toolchain.
.DESCRIPTION
Use an existing stable LLVM libclang.dll whose major version matches the
project's pinned Android NDK clang. Extracting the official LLVM Windows
package is sufficient; no installer or system environment change is needed.
The output directory must be outside the repository. This script neither
cleans caches nor changes the Android project's toolchain configuration.
.EXAMPLE
.\tool\performance\build_android_arm64.ps1 `
  -OutputDirectory <outside-repository-directory> `
  -LibClangDirectory <stable-LLVM-bin-directory>
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$OutputDirectory,
  [Parameter(Mandatory = $true)][string]$LibClangDirectory,
  [string]$SdkDirectory,
  [switch]$ValidateOnly
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$manifest = Get-Content -LiteralPath (Join-Path $repo 'android/app/build.gradle.kts') -Raw
$ndkMatch = [regex]::Match($manifest, 'ndkVersion\s*=\s*"([^"]+)"')
$apiMatch = [regex]::Match($manifest, 'minSdk\s*=\s*(\d+)')
if (!$ndkMatch.Success -or !$apiMatch.Success) {
  throw 'Cannot determine the pinned Android NDK version and minimum API.'
}
if (!$SdkDirectory) {
  $properties = Get-Content -LiteralPath (Join-Path $repo 'android/local.properties')
  $sdkProperty = $properties | Where-Object { $_ -match '^sdk\.dir=' } | Select-Object -First 1
  if ($sdkProperty) {
    $SdkDirectory = $sdkProperty.Substring(8).Replace('\\', '\').Replace('\:', ':')
  } else {
    $SdkDirectory = $env:ANDROID_SDK_ROOT
    if (!$SdkDirectory) { $SdkDirectory = $env:ANDROID_HOME }
  }
}
if (!$SdkDirectory) { throw 'Pass -SdkDirectory or configure android/local.properties.' }
$sdk = (Resolve-Path -LiteralPath $SdkDirectory).Path
$ndkVersion = $ndkMatch.Groups[1].Value
$api = $apiMatch.Groups[1].Value
$llvm = Join-Path $sdk "ndk/$ndkVersion/toolchains/llvm/prebuilt/windows-x86_64"
$clang = Join-Path $llvm 'bin/clang.exe'
$sysroot = Join-Path $llvm 'sysroot'
if (!(Test-Path -LiteralPath $clang) -or !(Test-Path -LiteralPath $sysroot)) {
  throw "The project-pinned NDK $ndkVersion is not installed."
}
$clangVersion = (& $clang --version | Select-Object -First 1)
if ($LASTEXITCODE) { throw 'Cannot run the pinned NDK clang.' }
$majorMatch = [regex]::Match($clangVersion, 'clang version (\d+)')
if (!$majorMatch.Success) { throw 'Cannot determine the pinned NDK clang major version.' }
$clangMajor = [int]$majorMatch.Groups[1].Value
$resource = Join-Path $llvm "lib/clang/$clangMajor"
if (!(Test-Path -LiteralPath (Join-Path $resource 'include/stdint.h'))) {
  throw 'The pinned NDK clang resource headers are missing.'
}
$libClang = Get-Item -LiteralPath (Join-Path $LibClangDirectory 'libclang.dll')
if ($libClang.VersionInfo.FileMajorPart -ne $clangMajor) {
  throw "libclang major $($libClang.VersionInfo.FileMajorPart) must match pinned NDK clang major $clangMajor."
}
$output = [IO.Path]::GetFullPath($OutputDirectory)
$separator = [IO.Path]::DirectorySeparatorChar
if ($output.Equals($repo, [StringComparison]::OrdinalIgnoreCase) -or
    $output.StartsWith($repo + $separator, [StringComparison]::OrdinalIgnoreCase)) {
  throw 'Build logs and toolchain evidence must be outside the repository.'
}
New-Item -ItemType Directory -Force -Path $output | Out-Null
$output = (Resolve-Path -LiteralPath $output).Path
if ($output.Equals($repo, [StringComparison]::OrdinalIgnoreCase) -or
    $output.StartsWith($repo + $separator, [StringComparison]::OrdinalIgnoreCase)) {
  throw 'Resolved build output must be outside the repository.'
}
$tempDirectory = Join-Path $output 'temp'
New-Item -ItemType Directory -Force -Path $tempDirectory | Out-Null
$sysrootArg = $sysroot.Replace('\', '/')
$resourceArg = $resource.Replace('\', '/')
# An API-versioned target and explicit NDK headers prevent host libclang from
# choosing its own sysroot or the unversioned Rust target's Android defaults.
$commonArgs = "--sysroot=`"$sysrootArg`" -resource-dir=`"$resourceArg`""
$scoped = @{
  LIBCLANG_PATH = $libClang.DirectoryName
  BINDGEN_EXTRA_CLANG_ARGS_aarch64_linux_android = "$commonArgs --target=aarch64-linux-android$api"
  BINDGEN_EXTRA_CLANG_ARGS_i686_linux_android = "$commonArgs --target=i686-linux-android$api"
  BINDGEN_EXTRA_CLANG_ARGS_x86_64_linux_android = "$commonArgs --target=x86_64-linux-android$api"
  BINDGEN_EXTRA_CLANG_ARGS_armv7_linux_androideabi = "$commonArgs --target=armv7a-linux-androideabi$api"
  TARGET_ARFLAGS = '--format=gnu'
  # Kotlin's cross-drive incremental caches are unnecessary for one validation
  # build; keep this workaround local instead of deleting global caches.
  GRADLE_OPTS = ($env:GRADLE_OPTS + ' -Dorg.gradle.daemon=false -Dorg.gradle.project.kotlin.incremental=false -Dorg.gradle.project.kotlin.incremental.useClasspathSnapshot=false -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process').Trim()
  TEMP = $tempDirectory
  TMP = $tempDirectory
}
$previous = @{}
$started = Get-Date
$exitCode = $null
$evidence = [ordered]@{
  started_at = $started.ToString('o')
  ndk_version = $ndkVersion
  ndk_clang = $clangVersion
  minimum_api = [int]$api
  libclang_file_version = $libClang.VersionInfo.FileVersion
  libclang_sha256 = (Get-FileHash -LiteralPath $libClang.FullName -Algorithm SHA256).Hash
  process_environment = $scoped
  command = 'flutter build apk --debug --target-platform android-arm64 --split-per-abi --no-pub'
  validation_only = $ValidateOnly.IsPresent
}
try {
  foreach ($name in $scoped.Keys) {
    $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
    [Environment]::SetEnvironmentVariable($name, $scoped[$name], 'Process')
  }
  if (!$ValidateOnly) {
    Push-Location $repo
    try {
      $priorErrorPreference = $ErrorActionPreference
      $ErrorActionPreference = 'Continue'
      try {
        & flutter build apk --debug --target-platform android-arm64 --split-per-abi --no-pub 2>&1 |
          Tee-Object -FilePath (Join-Path $output 'android-arm64-debug.log')
        $exitCode = $LASTEXITCODE
      } finally { $ErrorActionPreference = $priorErrorPreference }
    } finally { Pop-Location }
    if ($exitCode -eq 0) {
      $apk = Get-Item -LiteralPath (Join-Path $repo 'build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk')
      if ($apk.LastWriteTimeUtc -lt $started.ToUniversalTime()) {
        throw 'The APK predates this build; refusing to count it as a new build.'
      }
      $evidence.apk = @{
        path = $apk.FullName
        bytes = $apk.Length
        sha256 = (Get-FileHash -LiteralPath $apk.FullName -Algorithm SHA256).Hash
      }
    }
  }
} finally {
  foreach ($name in $previous.Keys) {
    [Environment]::SetEnvironmentVariable($name, $previous[$name], 'Process')
  }
  $evidence.finished_at = (Get-Date).ToString('o')
  $evidence.exit_code = $exitCode
  $evidence | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $output 'android-toolchain.json') -Encoding utf8
}
if (!$ValidateOnly -and $exitCode -ne 0) {
  throw "Android arm64 build failed with exit code $exitCode. See the external build log."
}
