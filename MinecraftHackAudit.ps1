# =========================================
#  MINECRAFT HACK AUDIT — PRECISION MODE
#  Detects EXECUTED Minecraft cheat clients
# =========================================

$mc = "$env:APPDATA\.minecraft"
$detections = @()

# -------- MODERN CHEAT CLIENT SIGNATURES --------
$clients = @{
    "meteordevelopment" = "Meteor Client"
    "meteor-client"     = "Meteor Client"
    "liquidbounce"      = "LiquidBounce"
    "wurst"             = "Wurst Client"
    "impact"            = "Impact Client"
    "aristois"          = "Aristois"
    "prestige"          = "Prestige Client"
    "doomsday"          = "Doomsday Client"
    "asteria"           = "Asteria"
    "krypton"           = "Krypton"
    "argon"             = "Argon"
    "hellion"           = "Hellion"
    "xenon"             = "Xenon"
    "donut"             = "Donut"
    "grim"              = "Grim"
    "gambleclient"      = "GambleClient"
}

# -------- HACK-ONLY PVP MODULES --------
$modules = @(
    "autocrystal","inventorytotem","autototem","velocity",
    "antiknockback","reach","hitbox","flight",
    "freecam","pingspoof","fakenick","packspoof"
)

# -------- CONFIG FOLDERS CREATED ONLY BY HACKS --------
$configMarkers = @(
    "meteor-client","liquidbounce","wurst",
    "aristois","prestige","doomsday"
)

# =========================================
# 1) LOG ANALYSIS (PRIMARY EVIDENCE)
# =========================================
$logPath = "$mc\logs"
if (Test-Path $logPath) {
    Get-ChildItem $logPath -Filter "*.log" | ForEach-Object {
        $content = Get-Content $_.FullName -ErrorAction SilentlyContinue
        foreach ($id in $clients.Keys) {
            if ($content -match $id) {
                $detections += "Client signature: $($clients[$id]) (logs)"
            }
        }
        foreach ($m in $modules) {
            if ($content -match $m) {
                $detections += "PvP module detected: $m (logs)"
            }
        }
    }
}

# =========================================
# 2) RESIDUAL CONFIG CHECK (SECONDARY)
# =========================================
$configPath = "$mc\config"
if (Test-Path $configPath) {
    foreach ($c in $configMarkers) {
        if (Test-Path (Join-Path $configPath $c)) {
            $detections += "Residual config folder: $c"
        }
    }
}

# =========================================
# OUTPUT — CLEAN, VISUAL, SS-READY
# =========================================
Clear-Host
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   MINECRAFT CLIENT ENVIRONMENT AUDIT" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Scan time: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "----------------------------------------`n"

if ($detections.Count -gt 0) {
    Write-Host "[ 🔴 CHEAT CLIENTS DETECTED ]" -ForegroundColor Red
    $detections | Sort-Object -Unique | ForEach-Object {
        Write-Host "- $_" -ForegroundColor Red
    }

    Write-Host "`n----------------------------------------"
    Write-Host "[ SUMMARY ]"
    Write-Host "Critical detections : $($detections.Count)"
    Write-Host "`nFINAL STATUS: ❌ CHEAT CLIENT DETECTED" -ForegroundColor Red
} else {
    Write-Host "[ 🟢 RESULT ]" -ForegroundColor Green
    Write-Host "No Minecraft cheat evidence found."
    Write-Host "`nFINAL STATUS: ✅ CLEAN" -ForegroundColor Green
}

Write-Host "========================================"
