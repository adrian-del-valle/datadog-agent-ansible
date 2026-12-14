<#
.SYNOPSIS
    Configures WinRM over HTTPS (port 5986) for Ansible management on Windows Server.
.DESCRIPTION
    Run this script as Administrator on On-Premises or Azure Windows VMs before running Ansible.
#>
[CmdletBinding()]
param(
    [string]$CertSubject = $env:COMPUTERNAME
)

$ErrorActionPreference = "Stop"

Write-Host "[1/4] Enabling WinRM service..."
Enable-PSRemoting -Force -SkipNetworkProfileCheck

Write-Host "[2/4] Creating self-signed certificate for WinRM HTTPS..."
$cert = New-SelfSignedCertificate -DnsName $CertSubject -CertStoreLocation "Cert:\LocalMachine\My"

Write-Host "[3/4] Configuring WinRM HTTPS listener on port 5986..."
Get-ChildItem WSMan:\Localhost\Listener | Where-Object { $_.Keys -contains "Transport=HTTPS" } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
New-Item -Path WSMan:\LocalHost\Listener -Transport HTTPS -Address * -CertificateThumbPrint $cert.Thumbprint -Force | Out-Null

Set-Item -Path WSMan:\LocalHost\Service\Auth\Basic -Value $false
Set-Item -Path WSMan:\LocalHost\Service\Auth\Negotiate -Value $true
Set-Item -Path WSMan:\LocalHost\Service\Auth\Kerberos -Value $true
Set-Item -Path WSMan:\LocalHost\Service\AllowUnencrypted -Value $false

Write-Host "[4/4] Opening Windows Firewall port 5986 (WinRM HTTPS)..."
New-NetFirewallRule -DisplayName "Ansible WinRM HTTPS" -Direction Inbound -LocalPort 5986 -Protocol TCP -Action Allow -ErrorAction SilentlyContinue | Out-Null

Restart-Service WinRM
Write-Host "WinRM HTTPS configured successfully on $CertSubject (Port 5986)." -ForegroundColor Green
