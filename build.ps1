<#
.SYNOPSIS
  Sestaví image Retro86 v Dockeru.
.EXAMPLE
  .\build.ps1                  # celé sestavení -> images\retro86.img
  .\build.ps1 menuconfig       # konfigurace Buildrootu
  .\build.ps1 linux-menuconfig # konfigurace jádra
  .\build.ps1 savedefconfig    # uloží konfiguraci zpět do external\configs
  .\build.ps1 86box-rebuild    # znovu sestaví jeden balíček
  .\build.ps1 shell            # shell v sestavovacím kontejneru
  .\build.ps1 -Profile dosbox-atom          # image jen s DOSBoxem pro Atom D525
                                           #   -> images\retro86-dosbox-atom.img
  .\build.ps1 -Profile dosbox-atom-fb       # DOSBox 0.74-3 na framebufferu, bez Mesy
  .\build.ps1 -Profile core2                # 86Box, DOSBox a všechny ostatní emulátory, Core 2
  .\build.ps1 -Profile mac-sun              # emulátory Mac + Sun -> images\retro86-mac-sun.img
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
