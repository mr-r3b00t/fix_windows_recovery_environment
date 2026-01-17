# PowerShell Script to Temporarily Suspend BitLocker (recommended) and Enable Windows Recovery Environment (WinRE)
# Run this script in an elevated PowerShell window (Run as Administrator)
# Note: Fully disabling BitLocker (decrypting the drive) is unnecessary for enabling WinRE and can take hours.
#       Suspending protection is the standard Microsoft-recommended approach for this task, as it allows WinRE configuration
#       while keeping your data encrypted. You can resume protection afterward.

# Check for Administrator privileges
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Error "This script must be run as Administrator."
    exit 1
}

$systemDrive = $env:SystemDrive  # Usually C:

Write-Host "Checking BitLocker status on $systemDrive..." -ForegroundColor Cyan

$bitLockerVolume = Get-BitLockerVolume -MountPoint $systemDrive -ErrorAction SilentlyContinue

if ($bitLockerVolume -and ($bitLockerVolume.ProtectionStatus -eq "On")) {
    Write-Host "BitLocker is enabled. Suspending protection to allow WinRE configuration..." -ForegroundColor Yellow
    Suspend-BitLocker -MountPoint $systemDrive -RebootCount 0 -Confirm:$false
    Write-Host "BitLocker protection suspended." -ForegroundColor Green
    Write-Host "   (To resume later: Resume-BitLocker -MountPoint $systemDrive)" -ForegroundColor Gray
} elseif ($bitLockerVolume) {
    Write-Host "BitLocker is not protecting $systemDrive. No suspension needed." -ForegroundColor Green
} else {
    Write-Host "BitLocker module not available or drive not found." -ForegroundColor Yellow
}

Write-Host "`nEnabling Windows Recovery Environment (WinRE)..." -ForegroundColor Cyan
reagentc /enable

if ($LASTEXITCODE -eq 0) {
    Write-Host "Windows RE enabled successfully!" -ForegroundColor Green
} else {
    Write-Host "Failed to enable WinRE." -ForegroundColor Red
    Write-Host "   Common causes:" -ForegroundColor Yellow
    Write-Host "   - WinRE image (winre.wim) is missing or corrupted." -ForegroundColor Yellow
    Write-Host "   - Insufficient space on the recovery partition." -ForegroundColor Yellow
    Write-Host "   Run 'reagentc /info' for details and consider repairing from Windows installation media."
}

Write-Host "`nChecking final status..." -ForegroundColor Cyan
reagentc /info

Write-Host "`nScript complete. Reboot may be required for changes to fully apply." -ForegroundColor Cyan

# Optional: If you truly want to FULLY DISABLE (decrypt) BitLocker instead of suspending,
# uncomment the lines below (warning: decryption can take a long time):
# Write-Host "`nFully disabling BitLocker (starting decryption)..." -ForegroundColor Yellow
# Disable-BitLocker -MountPoint $systemDrive -Confirm:$false
# Write-Host "Decryption in progress (check status with Get-BitLockerVolume)."
