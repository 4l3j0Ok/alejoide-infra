# Prepara un Windows para que Ansible pueda gestionarlo por SSH.
# Ejecutar UNA vez en PowerShell como administrador, dentro de la maquina:
#
#   Set-ExecutionPolicy -Scope Process Bypass
#   .\bootstrap.ps1 -PublicKey 'ssh-ed25519 AAAA... usuario@equipo'
#
# La cuenta con la que te conectes debe tener contrasena (RDP y SSH la exigen).
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$PublicKey
)
$ErrorActionPreference = 'Stop'

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
        ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Ejecuta este script como administrador.'
}

# Servidor OpenSSH
if ((Get-WindowsCapability -Online -Name 'OpenSSH.Server*').State -ne 'Installed') {
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 | Out-Null
}
Set-Service sshd -StartupType Automatic
Start-Service sshd

if (-not (Get-NetFirewallRule -Name 'sshd' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server' -Enabled True `
        -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 | Out-Null
}

# Los administradores no usan ~\.ssh\authorized_keys: sshd lee este archivo.
$keys = 'C:\ProgramData\ssh\administrators_authorized_keys'
if (-not (Test-Path $keys) -or -not (Select-String -Path $keys -SimpleMatch $PublicKey -Quiet)) {
    Add-Content -Path $keys -Value $PublicKey -Encoding ascii
}
icacls.exe $keys /inheritance:r /grant 'Administrators:F' /grant 'SYSTEM:F' | Out-Null
Restart-Service sshd

Write-Host 'Listo. Prueba desde el controlador: ansible -i inventory.ini windows -m ansible.windows.win_ping'
