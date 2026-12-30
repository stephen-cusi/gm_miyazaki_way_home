param(
    [Parameter(Mandatory = $true)]
    [string]$AudioFile,
    [string]$AddonDir = "D:\Program Files (x86)\Steam\steamapps\common\GarrysMod\garrysmod\addons\gm_miyazaki_way_home"
)

if (-not (Test-Path $AudioFile)) {
    Write-Error "File not found: $AudioFile"
    exit 1
}

$ext = [System.IO.Path]::GetExtension($AudioFile).ToLowerInvariant()
if ($ext -notin @(".mp3", ".wav", ".ogg")) {
    Write-Error "Unsupported audio format '$ext'. Please provide .mp3, .wav, or .ogg."
    exit 1
}

$targetDir = Join-Path $AddonDir "sound\miyazaki_home"
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null

# Remove previous custom_bgm.* so the newly imported track always takes precedence
foreach ($oldExt in @(".mp3", ".wav", ".ogg")) {
    $old = Join-Path $targetDir ("custom_bgm" + $oldExt)
    if (Test-Path $old) { Remove-Item $old -Force }
}

$dest = Join-Path $targetDir ("custom_bgm" + $ext)
Copy-Item $AudioFile $dest -Force
Write-Host "OK: Installed custom BGM -> $dest"
Write-Host "Launch Garry's Mod and load gm_miyazaki_way_home — it will auto-play your custom BGM!"
