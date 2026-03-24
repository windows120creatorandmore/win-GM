# ==========================================  
# WIN GM TERMINAL OS (GOLDEN MASTER FULL)  
# RELEASE DATE: MARCH 2026  
# ==========================================  

$ErrorActionPreference = "Stop"  
$root = Join-Path $PSScriptRoot "WinGM_Data"  
$marker = Join-Path $root "WinGM_Data_Marker.txt"  
$configFile = Join-Path $root "config.json"  
$keyFile = Join-Path $root "product_key.txt"  
$storageLimit = 128KB

# --- LOGO DATA ---  
$globalLogo = @(  
        "                 ###   ######",  
        "               ####   #######",  
        "              ####   ########",  
        "             ####   #########",  
        "                             ",  
        "           ####   ###########",  
        "          ####   ############",  
        "         ####   #############",  
        "        ####   ##############"  
)  

# --- BACKGROUND DATA (ENHANCED PRO FEATURES) ---
$bgNone = @()
$bgStars = @(
    "  * .         +          .      * .    " ,
    "    .      * .          .      +    " ,
    "  +      .      '      * .        .      " ,
    "     .      * .        +          * " ,
    "  * .        .      * .      .    "
)
$bgWaves = @(
    "                 .  .  .  .  .  .  .  .  .  . " ,
    "               _._ _._ _._ _._ _._ _._ _._ _._" ,
    "              (  (  (  (  (  (  (  (  (  (  ( " ,
    "            ._) _) _) _) _) _) _) _) _) _) _)" ,
    "            ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
)
$bgMountains = @(
    "                  / \                                 / \                " ,
    "                 /   \         _ _ _ _ _                /   \              " ,
    "            _   /  /\ \      /       \      _      /  /\ \      _      " ,
    "           / \ /  /  \ \    /         \    / \    /  /  \ \    / \     " ,
    "          /   \  /    \ \  /           \  /   \  /    \ \ \  /   \    " ,
    "       __/_____\/______\_\/_____________\/_____\/______\_\_\/_____\__ "
)
$bgMoon = @(
    "               _..._             " ,
    "             .:::::::..          " ,
    "            :::::::::::          " ,
    "            :::::::::::          " ,
    "             `::::::::'          " ,
    "               `'''`             "
)
$bgRainforest = @(
    "    _\|/_     _\|/_     _\|/_     _\|/_     _\|/_  " ,
    "     | |        | |        | |        | |        | |   " ,
    "    / | \      / | \      / | \      / | \      / | \  " ,
    "   /  |  \    /  |  \    /  |  \    /  |  \    /  |  \ " ,
    "  '-------' '-------' '-------' '-------' '-------'"
)  

# --- CORE UTILITIES ---  
function Get-PasswordHash($password) {  
     $bytes = [System.Text.Encoding]::UTF8.GetBytes($password)  
     $hash = [System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)  
     return [System.BitConverter]::ToString($hash) -replace "-"  
}  

function Generate-ProductKey {  
     $chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"  
     $k = ""  
     for ($i=1; $i -le 25; $i++) {  
         $k += $chars[(Get-Random -Maximum $chars.Length)]  
         if ($i % 5 -eq 0 -and $i -ne 25) { $k += "-" }  
     }  
     return $k  
}  

function StandardMenu($title, $items, $fg = "White") {  
     $i = 0  
     while ($true) {  
         Clear-Host  
         Write-Host "== $title ==" -ForegroundColor $fg  
         Write-Host ""  
         for ($x = 0; $x -lt $items.Count; $x++) {  
             if ($x -eq $i) { Write-Host "> $($items[$x])" -BackgroundColor $fg -ForegroundColor Black }  
             else { Write-Host "  $($items[$x])" -ForegroundColor $fg }  
         }  
         $k = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")  
         switch ($k.VirtualKeyCode) {  
             38 { $i = ($i - 1 + $items.Count) % $items.Count }  
             40 { $i = ($i + 1) % $items.Count }  
             13 { return $items[$i] }  
         }  
     }  
}  

function RecoveryMenu($title, $items) {  
     $i = 0  
     while ($true) {  
         Clear-Host  
         $startY = [math]::Floor(([console]::WindowHeight - ($items.Count + 2)) / 2)  
         $titleX = [math]::Max(0, [math]::Floor(([console]::WindowWidth - ("== $title ==").Length) / 2))  
         [console]::SetCursorPosition($titleX, $startY)  
         Write-Host "== $title ==" -ForegroundColor Cyan  
         for ($x = 0; $x -lt $items.Count; $x++) {  
             $itemText = if ($x -eq $i) { "> $($items[$x])" } else { "  $($items[$x])" }  
             $itemX = [math]::Max(0, [math]::Floor(([console]::WindowWidth - $itemText.Length) / 2))  
             [console]::SetCursorPosition($itemX, $startY + 2 + $x)  
             if ($x -eq $i) { Write-Host $itemText -BackgroundColor Cyan -ForegroundColor Black }  
             else { Write-Host $itemText -ForegroundColor Cyan }  
         }  
         $k = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")  
         switch ($k.VirtualKeyCode) {  
             38 { $i = ($i - 1 + $items.Count) % $items.Count }  
             40 { $i = ($i + 1) % $items.Count }  
             13 { return $items[$i] }  
         }  
     }  
}  

# --- APPS ---  
function App-WinVer {
    Clear-Host
    Write-Host "== ABOUT WIN GM ==" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Version: 2.04 (Golden Master)"
    Write-Host "Build: 2026.03.12"
    Write-Host "Edition: Enterprise Terminal"
    Write-Host ""
    Write-Host "Registered to: $($script:config.User)"
    Write-Host "Machine Name: $($script:config.PCName)"
    $status = if ($script:config.Activated) { "Activated" } else { "Unactivated" }
    Write-Host "Status: $status"
    Read-Host "`nPress Enter to return"
}

function App-Notepad {  
     while ($true) {  
         $c = StandardMenu "NOTEPAD" @("Create Text", "View Texts", "Exit")  
         if ($c -eq "Exit") { return }  
         Clear-Host  
         if ($c -eq "Create Text") {  
             $n = Read-Host "Filename"; $t = Read-Host "Content"  
             if ($n) { $t | Out-File (Join-Path $root "$n.txt") }  
         } elseif ($c -eq "View Texts") {  
             $files = Get-ChildItem $root -Filter *.txt  
             if ($files) { $files | ForEach-Object { Write-Host "- $($_.Name)" } }  
             else { Write-Host "No text files found." }  
             Read-Host "`nPress Enter"  
         }  
     }  
}  

function App-Calculator {  
     Clear-Host; Write-Host "== CALCULATOR =="  
     $input = Read-Host "Equation"  
     if ($input) {  
         try { Write-Host "`nResult: $(Invoke-Expression $input)" -ForegroundColor Green }  
         catch { Write-Host "`nInvalid Equation." -ForegroundColor Red }  
     }  
     Read-Host "`nPress Enter"  
}  

function Get-StorageUsage {
    $size = 0
    if (Test-Path $root) {
        $files = Get-ChildItem $root -Recurse -File
        foreach ($f in $files) { $size += $f.Length }
    }
    # Include the running script file size (Win GM) in total usage;
    # avoid null value when script executed from memory/session.
    $scriptPath = $MyInvocation.MyCommand.Path
    if (-not $scriptPath) { $scriptPath = $PSCommandPath }
    if ($scriptPath -and (Test-Path $scriptPath)) {
        $scriptFile = Get-Item $scriptPath
        $size += $scriptFile.Length
    }
    return $size
}

function Show-GlobalCharms {
    $global:charmsOpen = $true
    $global:needsCharmsRedraw = $true
    while ($global:charmsOpen) {
        if ($global:needsCharmsRedraw) {
            $w = [console]::WindowWidth; $h = [console]::WindowHeight
            $charmsWidth = 15
            $startX = $w - $charmsWidth
            for ($row=0; $row -lt $h; $row++) {
                [console]::SetCursorPosition($startX, $row); Write-Host ((" " * $charmsWidth)) -BackgroundColor Gray -NoNewline
            }
            $charmsApps = @("Settings", "Start", "Color", "Shut Down")
            if (-not $global:charmsSel) { $global:charmsSel = 0 }
            $startY = [math]::Floor(($h - ($charmsApps.Count * 2)) / 2)
            for ($cI=0; $cI -lt $charmsApps.Count; $cI++) {
                $label = if ($cI -eq $global:charmsSel) { ">$( $charmsApps[$cI] )<" } else { "  $($charmsApps[$cI])  " }
                $labelX = $startX + [math]::Max(0, [math]::Floor(($charmsWidth - $label.Length) / 2))
                [console]::SetCursorPosition($labelX, $startY + ($cI * 2))
                if ($cI -eq $global:charmsSel) { Write-Host $label -BackgroundColor Gray -ForegroundColor Blue }
                else { Write-Host $label -BackgroundColor Gray -ForegroundColor Black }
            }
            $clockStr = Get-Date -Format "HH:mm"
            $clockLabel = " $clockStr "
            $clockX = $startX + [math]::Max(0, [math]::Floor(($charmsWidth - $clockLabel.Length) / 2))
            $clockY = [math]::Min($h-1, $startY + ($charmsApps.Count * 2) + 2)
            [console]::SetCursorPosition($clockX, $clockY)
            Write-Host $clockLabel -BackgroundColor Gray -ForegroundColor Black
            $global:needsCharmsRedraw = $false
        }

        $k = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        switch ($k.VirtualKeyCode) {
            38 { $global:charmsSel = ($global:charmsSel - 1 + $charmsApps.Count) % $charmsApps.Count; $global:needsCharmsRedraw = $true }
            40 { $global:charmsSel = ($global:charmsSel + 1) % $charmsApps.Count; $global:needsCharmsRedraw = $true }
            13 { $global:charmsOpen = $false; return $charmsApps[$global:charmsSel] }
            27 { $global:charmsOpen = $false; return "CLOSE" }
        }
    }
}

function App-FileExplorer {
    while ($true) {
        $usage = Get-StorageUsage
        $usageKB = [math]::Round($usage / 1KB, 2)
        $leftKB = [math]::Round(($storageLimit - $usage) / 1KB, 2)
        Clear-Host
        Write-Host "== FILE EXPLORER ==" -ForegroundColor Yellow
        Write-Host "Directory: $root"
        Write-Host "Storage: $usageKB KB used, $leftKB KB left / 128 KB" -ForegroundColor Gray

        if ($usageKB -ge 120) {
            Write-Host "WARNING: Almost full. Please clear some stuff or you can risk slowness." -ForegroundColor Blue
        }
        Write-Host "--------------------------------"

        $files = Get-ChildItem $root
        if ($files) {
            foreach ($file in $files) {
                $fSize = [math]::Round($file.Length / 1KB, 2)
                Write-Host "[FILE] $($file.Name) ($fSize KB)"
            }
        } else {
            Write-Host "(Folder is empty)"
        }

        Write-Host "`n[R] Refresh | [D] Delete File | [B] Back"
        $k = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        if ($k.Character -eq 'c') {
            $cChoice = Show-GlobalCharms
            if ($cChoice -ne "CLOSE") {
                switch ($cChoice) {
                    "Settings" { App-Settings }
                    "Start" { $global:openStartMenu = $true; return }
                    "Color" {
                        if ($script:config.Activated) { $script:config.Color = StandardMenu "Pick Color" @("Cyan", "Green", "Yellow", "White", "Red", "Magenta", "Blue"); $script:config | ConvertTo-Json | Out-File $configFile }
                        else { Clear-Host; Write-Host "Activation required for personalization." -ForegroundColor Red; Start-Sleep 2 }
                    }
                    "Shut Down" { App-ShutDown }
                }
            }
            continue
        }
        if ($k.Character -eq 'b') { return }
        if ($k.Character -eq 'r') { continue }
        if ($k.Character -eq 'd') {
            $target = Read-Host "Enter filename to delete"
            $targetPath = Join-Path $root $target
            if (Test-Path $targetPath) { Remove-Item $targetPath -Force; Write-Host "Deleted." -ForegroundColor Green; Start-Sleep 1 }
        }
    }
}

function App-Terminal {  
     Clear-Host; Write-Host "Win GM Terminal" -ForegroundColor Gray  
     Write-Host "Type 'back' to return to desktop.`n"  
     while ($true) {  
         $cmd = (Read-Host "WinGM:\$($script:config.User)>").ToLower().Trim()  
         if ($cmd -eq "back") { return }  
         if ($cmd -eq "product key") {  
             if (Test-Path $keyFile) { Write-Host "KEY: $(Get-Content $keyFile)" -ForegroundColor Yellow }  
             else { Write-Host "System activated or key missing." -ForegroundColor Red }  
         }  
         elseif ($cmd) { try { Invoke-Expression $cmd } catch { Write-Host "Error." -ForegroundColor Red } }  
     }  
}  

function App-Settings {  
     while ($true) {  
         $colorLabel = if ($script:config.Activated) { "Change Accent Color" } else { "Change Accent Color [LOCKED]" }  
         $taskbarLabel = if ($script:config.Activated) { "Taskbar Location" } else { "Taskbar Location [LOCKED]" }  
         $startScreenLabel = if ($script:config.Activated) { "Fullscreen Start Screen: $($script:config.FullscreenStart)" } else { "Fullscreen Start Screen [LOCKED]" }  
         
         $opts = @("Change PC Name", $colorLabel, $taskbarLabel, $startScreenLabel, "background")  
         if ($script:config.Activated -eq $false) { $opts += "Activate Win" }  
         $opts += @("Change Password", "Reset OS", "Exit")  
         
         $s = StandardMenu "SETTINGS" $opts  
         if ($s -eq "Exit") { return }  
         Clear-Host  
         
         if ($s.Contains("[LOCKED]")) {  
             Write-Host "you need to activate Win GM before you can personalize your pc" -ForegroundColor Red  
             Start-Sleep 3  
             continue  
         }  

         switch ($s) {  
             "Change PC Name" { $script:config.PCName = Read-Host "New PC Name" }  
             "Change Accent Color" { $script:config.Color = StandardMenu "Pick Color" @("Cyan", "Green", "Yellow", "White", "Red", "Magenta", "Blue") }  
             "Taskbar Location" { $script:config.TaskbarPos = StandardMenu "Position" @("Bottom", "Top", "Left", "Right") }  
             { $_ -like "Fullscreen Start Screen:*" } { $script:config.FullscreenStart = -not $script:config.FullscreenStart }  
             "Activate Win" {  
                 Write-Host "Enter Product Key:" -ForegroundColor Yellow  
                 $inputKey = (Read-Host "Key").ToUpper().Trim()  
                 $newKey = if (Test-Path $keyFile) { Get-Content $keyFile } else { "EXPIRED-OR-NONE" }  
                 if ($inputKey -eq $newKey.Trim()) {  
                     $script:config.Activated = $true; Remove-Item $keyFile -Force  
                     Write-Host "Success! Personalization features unlocked." -ForegroundColor Green; Start-Sleep 2  
                 } else { Write-Host "Invalid." -ForegroundColor Red; Start-Sleep 2 }  
             }  
             "background" {  
                 $backgroundOpts = @("None", "Stars", "Moon")  
                 if ($script:config.Activated) {  
                     $backgroundOpts += @("Waves", "Mountains", "Rainforest")  
                 } else {  
                     $backgroundOpts += @("Waves [LOCKED]", "Mountains [LOCKED]", "Rainforest [LOCKED]")  
                 }  
                 $bgChoice = StandardMenu "Select ASCII Background" $backgroundOpts  
                 if ($bgChoice.Contains("[LOCKED]")) {  
                     Write-Host "you need to activate Win GM before you can personalize your pc" -ForegroundColor Red  
                     Start-Sleep 3  
                 } else {  
                     $script:config.Background = $bgChoice  
                 }  
             }  
             "Change Password" { $script:config.PassHash = Get-PasswordHash (Read-Host "New Password") }  
             "Reset OS" { if ((Read-Host "Type YES to wipe") -eq "YES") { Remove-Item $root -Recurse -Force; exit } }  
         }  
         $script:config | ConvertTo-Json | Out-File $configFile  
     }  
}  

function App-ShutDown {
    Clear-Host
    $w = [console]::WindowWidth
    $h = [console]::WindowHeight
    for ($i=0; $i -lt $h; $i++) { Write-Host (" " * $w) -BackgroundColor Blue -NoNewline }
    $msg = "Shutting down"
    $mX = [math]::Max(0, [math]::Floor(($w - $msg.Length) / 2))
    $mY = [math]::Floor($h / 2)
    [console]::SetCursorPosition($mX, $mY)
    Write-Host $msg -BackgroundColor Blue -ForegroundColor White
    Start-Sleep 5
    exit
}

# --- RECOVERY ---  
function Invoke-Recovery {  
     while ($true) {  
         Clear-Host  
         $yLogo = [math]::Floor(([console]::WindowHeight / 2) - 8)  
         foreach ($line in $globalLogo) {  
             $xLogo = [math]::Max(0, [math]::Floor(([console]::WindowWidth - $line.Length) / 2))  
             [console]::SetCursorPosition($xLogo, [math]::Max(0, $yLogo++))  
             Write-Host $line -ForegroundColor Cyan  
         }  
         $msg = "Preparing Automatic Repair..."  
         [console]::SetCursorPosition([math]::Max(0, [math]::Floor(([console]::WindowWidth - $msg.Length)/2)), $yLogo + 1)  
         Write-Host $msg -ForegroundColor Cyan  
         Start-Sleep 3  

         $choice = RecoveryMenu "WIN GM RECOVERY ENVIRONMENT" @("Look Again", "Repair", "Reinstall Win", "Recovery Terminal", "Shut Down")  
         switch ($choice) {  
             "Look Again" { if (Test-Path $configFile) { return } }  
             "Repair" {  
                 Clear-Host; Write-Host "Checking system integrity..." -ForegroundColor Cyan; Start-Sleep 2  
                 if (!(Test-Path $root)) { New-Item -ItemType Directory $root | Out-Null }  
                 if (!(Test-Path $marker)) { New-Item -ItemType File $marker | Out-Null }  
                 if (!(Test-Path $configFile)) {  
                     @{ User="User"; PassHash=(Get-PasswordHash "password"); PCName="WinGMPC"; Color="White"; Activated=$false; TaskbarPos="Bottom"; FullscreenStart=$false; Background="None" } | ConvertTo-Json | Out-File $configFile  
                 }  
                 Write-Host "`nRepair complete. Default pass is: password" -ForegroundColor Green  
                 Read-Host "Press Enter to return"  
             }  
             "Reinstall Win" { Remove-Item $root -Recurse -Force; exit }  
             "Recovery Terminal" {  
                 Clear-Host  
                 while ($true) { $c = Read-Host "X:\RECOVERY>"; if ($c -eq "exit") { break }; try { Invoke-Expression $c } catch { Write-Host $_ } }  
             }  
             "Shut Down" { App-ShutDown }  
         }  
     }  
}  

# --- STARTUP LOGIC ---  
if ((Test-Path $marker) -and !(Test-Path $configFile)) { Invoke-Recovery }  

if (!(Test-Path $root)) {  
     Clear-Host; $y = [math]::Floor(([console]::WindowHeight - $globalLogo.Count) / 2)  
     foreach ($line in $globalLogo) { [console]::SetCursorPosition([math]::Max(0, [math]::Floor(([console]::WindowWidth - $line.Length) / 2)), [math]::Max(0, $y++)); Write-Host $line }  
     Start-Sleep 8  

     New-Item -ItemType Directory $root | Out-Null; New-Item -ItemType File $marker | Out-Null  
     Clear-Host; Write-Host "Win GM Setup - Enterprise" -ForegroundColor Cyan  
     if ((StandardMenu "License" @("Accept", "Decline")) -eq "Decline") { exit }  

     Clear-Host; Write-Host "Partitioning VFS-X..." -ForegroundColor Gray; Start-Sleep 2  
     $user = Read-Host "User"; $pass = Read-Host "Pass"; $pc = Read-Host "PC Name"  

     $newKey = Generate-ProductKey; $newKey | Out-File $keyFile  
     $isActivated = $false  
     Clear-Host; Write-Host "WIN GM ACTIVATION" -ForegroundColor White   
     if ((StandardMenu "Activation" @("ENTER ACTIVATION KEY", "I DONT HAVE A KEY")) -eq "ENTER ACTIVATION KEY") {  
         Clear-Host; Write-Host "KEY: $newKey" -ForegroundColor Yellow  
         if ((Read-Host "Verify").ToUpper().Trim() -eq $newKey) { $isActivated = $true; Remove-Item $keyFile -Force }  
     }  

     $color = "White"  
     if ($isActivated) {  
         $color = StandardMenu "Accent" @("Cyan", "Green", "Yellow", "White", "Red", "Magenta", "Blue")  
     } else {  
         Clear-Host; Write-Host "you need to activate Win GM before you can personalize your pc" -ForegroundColor Red  
         Write-Host "Defaulting to White accent." -ForegroundColor Gray; Start-Sleep 3  
     }  

     foreach ($s in @("Unpacking files...", "Installing components...", "Finishing...")) { Clear-Host; Write-Host $s -ForegroundColor Cyan; Start-Sleep 3 }  

     $oM = @("Hi", "We're currently setting everything up for you", "Installing apps", "Almost there")  
     $oT = @(2, 20, 10, 10)  
     for ($i=0;$i -lt 4;$i++) {  
         Clear-Host;  
         # OOBE BACKGROUND BLUE  
         $w = [console]::WindowWidth; $h = [console]::WindowHeight;  
         for ($j=0; $j -lt $h; $j++) { [console]::SetCursorPosition(0,$j); Write-Host (" " * $w) -BackgroundColor Blue -NoNewline }  
         
         $mX = [math]::Max(0, [math]::Floor(($w - $oM[$i].Length)/2))  
         [console]::SetCursorPosition($mX, [math]::Floor($h/2))  
         Write-Host $oM[$i] -ForegroundColor White -BackgroundColor Blue  
         Start-Sleep $oT[$i]  
     }  
     @{ User=$user; PassHash=(Get-PasswordHash $pass); PCName=$pc; Color=$color; Activated=$isActivated; TaskbarPos="Bottom"; FullscreenStart=$false; Background="None" } | ConvertTo-Json | Out-File $configFile  
} else {  
     Clear-Host; $y = [math]::Floor(([console]::WindowHeight - $globalLogo.Count) / 2)  
     foreach ($line in $globalLogo) { [console]::SetCursorPosition([math]::Max(0, [math]::Floor(([console]::WindowWidth - $line.Length) / 2)), [math]::Max(0, $y++)); Write-Host $line }  
     Start-Sleep 8  
}

while ($true) {

# --- LOGIN ---  
$script:config = Get-Content $configFile | ConvertFrom-Json  
while ($true) {  
     Clear-Host; Write-Host "Win GM Login"; $entered = Read-Host "Password for $($config.User)"  
     if ((Get-PasswordHash $entered) -eq $config.PassHash) { break }  
     else { Write-Host "Incorrect. If you just repaired, try 'password'" -ForegroundColor Red; Start-Sleep 2 }  
}  

# --- DESKTOP LOOP ---  
$menuOpen = $false; $sel = 0  
$startVert = @("M")  

while ($true) {
     # ADDED WINVER TO APP LIST
     $apps = if ($config.FullscreenStart) { @("WinVer", "Explorer", "Notepad", "Calculator", "Terminal", "Settings", "Desktop", "Shut Down") } else { @("WinVer", "Explorer", "Notepad", "Calculator", "Terminal", "Settings", "Shut Down") }  
     Clear-Host; $w = [console]::WindowWidth; $h = [console]::WindowHeight; $uiColor = $config.Color  
     
     if ($menuOpen -and $config.FullscreenStart) {  
         Clear-Host  
         $title = "--- START MENU ---"  
         [console]::SetCursorPosition([math]::Max(0, [math]::Floor(($w - $title.Length)/2)), 2)  
         Write-Host $title -ForegroundColor $uiColor  
         
         $cols = 3   
         $cellW = 22  
         $totalW = ($cellW * $cols) + ($cols * 2)  
         $startX = [math]::Max(0, [math]::Floor(($w - $totalW) / 2))  
         $startY = [math]::Max(0, [math]::Floor(($h / 2) - 2))  

         for ($i=0; $i -lt $apps.Count; $i++) {  
            $row = [math]::Floor($i / $cols)  
            $col = $i % $cols  
            
            [console]::SetCursorPosition($startX + ($col * ($cellW + 2)), $startY + ($row * 4))  
            
            $btn = if ($i -eq $sel) { "[*] $($apps[$i]) [*]" } else { "    $($apps[$i])    " }  
            
            $padding = [math]::Max(0, [math]::Floor(($cellW - $btn.Length) / 2))  
            $displayBtn = (" " * $padding) + $btn + (" " * ($cellW - $btn.Length - $padding))  

            if ($i -eq $sel) { Write-Host $displayBtn -BackgroundColor White -ForegroundColor Black }  
            else { Write-Host $displayBtn -ForegroundColor $uiColor }  
         }  
     }  
     else {  
         # Render Pro Backgrounds
         $bgData = switch($config.Background) { 
            "Stars" {$bgStars} 
            "Waves" {$bgWaves} 
            "Mountains" {$bgMountains}
            "Moon" {$bgMoon}
            "Rainforest" {$bgRainforest}
            Default {$bgNone} 
         }

         if ($bgData) {
            for ($i=0; $i -lt [math]::Min($h-2, 16); $i++) {
                $pattern = $bgData[$i % $bgData.Count]
                [console]::SetCursorPosition(0, $i + 2)
                $repeats = [math]::Ceiling($w / $pattern.Length)
                $line = ($pattern * $repeats).Substring(0, $w)
                Write-Host $line -ForegroundColor Gray
            }
         } else {
             $y0 = [math]::Floor(($h - 11) / 2)  
             for ($i=0; $i -lt $globalLogo.Count; $i++) { 
                [console]::SetCursorPosition([math]::Max(0,[math]::Floor(($w - $globalLogo[$i].Length) / 2)), [math]::Max(0,$y0 + $i))
                Write-Host $globalLogo[$i] -ForegroundColor $uiColor 
             }
         }

         if ($config.Activated -eq $false) {  
             $markY = if($config.TaskbarPos -eq "Bottom") {$h - 6} else {$h - 3}  
             [console]::SetCursorPosition([math]::Max(0,$w - 20), $markY); Write-Host "Activate Win GM" -ForegroundColor Gray  
             [console]::SetCursorPosition([math]::Max(0,$w - 27), $markY + 1); Write-Host "Go to Settings to activate" -ForegroundColor Gray  
         }  

         $pos = if ($config.Activated) { $config.TaskbarPos } else { "Bottom" }  
         switch ($pos) {  
             "Bottom" { [console]::SetCursorPosition(0, $h-2); Write-Host (" " * $w) -BackgroundColor $uiColor; [console]::SetCursorPosition(0, $h-2); Write-Host "[M]" -BackgroundColor $uiColor -ForegroundColor Black; [console]::SetCursorPosition($w-8, $h-2); Write-Host (Get-Date -Format "HH:mm") -BackgroundColor $uiColor -ForegroundColor Black }  
             "Top"    { [console]::SetCursorPosition(0, 0); Write-Host (" " * $w) -BackgroundColor $uiColor; [console]::SetCursorPosition(0, 0); Write-Host "[M]" -BackgroundColor $uiColor -ForegroundColor Black; [console]::SetCursorPosition($w-8, 0); Write-Host (Get-Date -Format "HH:mm") -BackgroundColor $uiColor -ForegroundColor Black }  
             "Left"   { for ($i=0;$i -lt $h;$i++) { [console]::SetCursorPosition(0, $i); Write-Host "  " -BackgroundColor $uiColor }; for ($i=0;$i -lt $startVert.Length;$i++) { [console]::SetCursorPosition(0, $i); Write-Host " $($startVert[$i])" -BackgroundColor $uiColor -ForegroundColor Black } }  
             "Right"  { for ($i=0;$i -lt $h;$i++) { [console]::SetCursorPosition($w-2, $i); Write-Host "  " -BackgroundColor $uiColor }; for ($i=0;$i -lt $startVert.Length;$i++) { [console]::SetCursorPosition($w-2, $i); Write-Host " $($startVert[$i])" -BackgroundColor $uiColor -ForegroundColor Black } }  
         }  

         if ($menuOpen) {  
             $mX = 0; $mY = 0  
             switch ($pos) { "Bottom"{$mX=0;$mY=$h-2-$apps.Count} "Top"{$mX=0;$mY=1} "Left"{$mX=3;$mY=0} "Right"{$mX=$w-15;$mY=0} }  
             for ($i=0;$i -lt $apps.Count;$i++) { [console]::SetCursorPosition($mX, $mY+$i); if ($i -eq $sel) { Write-Host "> $($apps[$i])" -BackgroundColor White -ForegroundColor Black } else { Write-Host "  $($apps[$i])" } }  
         }  
     }  

     $k = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")  
     switch ($k.VirtualKeyCode) {  
         77 { $menuOpen = -not $menuOpen; $sel = 0 }   
         38 { if ($menuOpen) { if ($config.FullscreenStart) { if ($sel -ge 3) { $sel -= 3 } } else { $sel = ($sel - 1 + $apps.Count) % $apps.Count } } } # Up  
         40 { if ($menuOpen) { if ($config.FullscreenStart) { if ($sel + 3 -lt $apps.Count) { $sel += 3 } } else { $sel = ($sel + 1) % $apps.Count } } } # Down  
         37 { if ($menuOpen -and $config.FullscreenStart) { $sel = ($sel - 1 + $apps.Count) % $apps.Count } } # Left  
         39 { if ($menuOpen -and $config.FullscreenStart) { $sel = ($sel + 1) % $apps.Count } } # Right  
         13 {  
             if ($menuOpen) {  
                 $choice = $apps[$sel]  
                 $menuOpen = $false   
                 switch ($choice) {  
                     "Desktop" { }  
                     "WinVer" {App-WinVer}
                     "Explorer" {App-FileExplorer}
                     "Notepad"{App-Notepad}  
                     "Calculator"{App-Calculator}  
                     "Terminal"{App-Terminal}  
                     "Settings"{App-Settings}  
                     "Shut Down"{App-ShutDown}  
                 }  
             }  
         }  
     }  
}

}