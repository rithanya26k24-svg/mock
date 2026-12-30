# Run this script in an elevated (Administrator) PowerShell prompt to allow
# physical Android devices on your local Wi-Fi to reach the SeniorSync backend.

$ruleName = "SeniorSync API (TCP 3000)"
if (Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue) {
  Write-Host "Firewall rule '$ruleName' already exists."
} else {
  New-NetFirewallRule -DisplayName $ruleName `
    -Direction Inbound `
    -Protocol TCP `
    -LocalPort 3000 `
    -Action Allow `
    -Profile Private,Domain
  Write-Host "Added inbound Windows Firewall rule for TCP port 3000."
}
