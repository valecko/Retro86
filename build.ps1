<#
.SYNOPSIS
  Builds the Retro86 image in Docker.
.EXAMPLE
  .\build.ps1                  # full build -> images\retro86.img
  .\build.ps1 menuconfig       # Buildroot configuration
  .\build.ps1 linux-menuconfig # kernel configuration
  .\build.ps1 savedefconfig    # save the configuration back to external\configs
  .\build.ps1 86box-rebuild    # rebuild a single package
  .\build.ps1 shell            # shell inside the build container
  .\build.ps1 -Profile dosbox-atom          # DOSBox-only image for Atom D525
                                           #   -> images\retro86-dosbox-atom.img
  .\build.ps1 -Profile dosbox-atom-fb       # DOSBox 0.74-3 on the framebuffer, no Mesa
  .\build.ps1 -Profile core2                # 86Box, DOSBox and all other emulators, Core 2
  .\build.ps1 -Profile mac-sun              # Mac + Sun emulators -> images\retro86-mac-sun.img
#>
param(
    [ValidateSet("full", "dosbox-atom", "dosbox-atom-fb", "core2", "mac-sun", "virtualbox")][string]$Profile = "full",
    [Parameter(Position = 0)][string]$Command = "build",
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest = @()
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$image = "retro86-builder"

docker build -q -t $image (Join-Path $root "docker") | Out-Null
if ($LASTEXITCODE -ne 0) { throw "docker build failed" }

New-Item -ItemType Directory -Force (Join-Path $root "images") | Out-Null

$tty = @("-i")
if (-not [Console]::IsOutputRedirected -and -not [Console]::IsInputRedirected) { $tty += "-t" }

docker run --rm @tty `
    -e "RETRO_PROFILE=$Profile" `
    -v retro86-work:/work `
    -v "${root}:/src" `
    -v "$(Join-Path $root 'images'):/out" `
    $image bash /src/scripts/br.sh $Command @Rest
exit $LASTEXITCODE
