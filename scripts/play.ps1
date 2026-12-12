# Starts the title with the settings this fork is played with (README.md, "How to run it").
#   scripts\play.ps1 -Exe <path of your own copy's executable>
# -Safe         without the newer, faster ways (the first thing to try when something is wrong)
# -RayTracing   the title's own ray-traced indirect light: lit interiors, about a third slower
# -Fsr4K        PC FidelityFX at 3840x2160 (quality, balanced or performance)
# -Build        target\diag (the default, the build all measurements are of) or target\release
#               Light DRED is requested by default for diag and requires --features diagnostics.
# -More         other settings: -More @{LARP_PANEL='1'}
# Run it from a normal window, not as administrator: the driver then keeps its shader cache elsewhere.
param(
    [Parameter(Mandatory)][string]$Exe,
    [switch]$Safe,
    [switch]$RayTracing,
    [ValidateSet('quality', 'balanced', 'performance')][string]$Fsr4K,
    [ValidateSet('diag', 'release')][string]$Build = 'diag',
    [hashtable]$More = @{}
)
$settings = @{
    LARP_TEXTURE_NO_WAIT = '1'; LARP_RELAY = '2'; LARP_WIDE_BACK = '1'; LARP_CARD_REHASH_RUNS = '1'
    LARP_JOIN_COPIES = '1'; LARP_INDIRECT_WINDOW = '1'; LARP_RELAY_COPY = '1'; LARP_CARD_STEPS = '2'
    LARP_INDIRECT_BATCH = '2'; LARP_MAP_THREADS = '1'; LARP_TITLE_PRIORITIES = '0'; LARP_CARD_AWAKE = '1'
    LARP_SHOW_AFTER = '1'; LARP_AMBIENT = '0.8'
}
if ($Build -eq 'diag') { $settings.LARP_D3D12_DRED = 'light' }
if ($Safe) {
    $settings.LARP_UNDER_WIDE = '0'; $settings.LARP_LAND_ECHO = '0'
} else {
    $settings.LARP_THIN = '1'; $settings.LARP_JOIN_PARTS = '8'; $settings.LARP_UPLOAD_AHEAD = '1'
}
if ($RayTracing) { $settings.LARP_BVH_BUILDER = '1' }
if ($Fsr4K) { $settings.LARP_FSR_4K = $Fsr4K.ToLowerInvariant() }
foreach ($k in $More.Keys) { $settings[$k] = $More[$k] }

$larp = Join-Path $PSScriptRoot "..\target\$Build\larp.exe"
if (-not (Test-Path $larp)) { Write-Host "No $larp. Build it first (README.md)."; exit 1 }
if (-not (Test-Path $Exe)) { Write-Host "No $Exe."; exit 1 }
# (Other settings left over in this window go; where your files are stays.)
$paths = 'LARP_CONFIG', 'LARP_GAME_DIR', 'LARP_CACHE_DIR', 'LARP_DATA_DIR', 'LARP_FIDELITYFX_DIR'
$inherited = @(Get-ChildItem Env:LARP_* | Where-Object { $_.Name -notin $paths })
foreach ($entry in $inherited) { Remove-Item "Env:$($entry.Name)" }
foreach ($k in $settings.Keys) { Set-Item "Env:$k" $settings[$k] }
$discarded = $inherited | Where-Object {
    $_.Name -notin $More.Keys -and -not $_.Value.Equals([Environment]::GetEnvironmentVariable($_.Name))
} | Sort-Object Name
if ($discarded) {
    Write-Host "Discarded inherited values for $($discarded.Name -join ', '). Use -More to pass them explicitly."
}
$Exe = (Resolve-Path $Exe).Path
Push-Location (Join-Path $PSScriptRoot '..')   # larp.toml is looked for here
try { & $larp run $Exe --execute } finally { Pop-Location }
