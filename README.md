# Alejoide Infra

Configuracion de equipos Alpine, Arch Linux, Debian, Fedora y Ubuntu de mi homelab mediante Ansible. El playbook configura los
repositorios oficiales de Docker y NetBird e instala Docker CE, NetBird, Zsh,
Oh My Zsh, Powerlevel10k y los plugins configurados, y despliega los dotfiles
de Zsh. Los scripts de instalacion anteriores fueron reemplazados por el
playbook.

## Requisitos

- Ansible instalado en el equipo.
- Acceso a `sudo` para instalar paquetes con DNF, APT, APK o Pacman.
- Un inventario local en `inventory.ini`, basado en `inventory.ini.example`.

## Uso

Desde la raiz del repositorio:

```bash
ansible-playbook -i inventory.ini playbook.yml --ask-become-pass
```

El playbook se aplica a todos los hosts del inventario. Para limitar la
ejecucion a un grupo o servidor, usa `--limit`, por ejemplo `--limit servers`
o `--limit server1`.
Cerra y volve a iniciar sesion despues de la ejecucion para que el grupo
`docker` tenga efecto.

## Compatibilidad

- Debian, Fedora y Ubuntu: Docker y NetBird desde sus repositorios oficiales.
- Alpine: Docker y NetBird desde los repositorios de Alpine.
- Arch Linux: Docker desde los repositorios oficiales. NetBird requiere AUR y
  el playbook se detiene para no automatizar la instalacion de paquetes no
  revisados.
- Ubuntu 26 o posterior: el playbook usa `sudo.ws` en lugar de `sudo-rs` para
  evitar la incompatibilidad conocida de `ansible-core` con su prompt.

## Windows (equipos y VMs)

El playbook `windows.yml` configura equipos Windows 11 por SSH (el playbook
`playbook.yml` excluye el grupo `windows`). Instala MSYS2 con zsh y las
herramientas GNU (`cp`, `find`, `grep`, `sed`, `awk`...), Oh My Zsh con
Powerlevel10k y los mismos plugins, paquetes de winget (`vim.vim`; lista en
`windows_winget_packages`), el terminfo de Ghostty, la fuente
CaskaydiaCove Nerd Font y la configuracion de Windows Terminal con perfiles de
MSYS2. Tambien habilita RDP y deja zsh como shell de `ssh host`.

### Requisitos

- Colecciones: `ansible-galaxy collection install -r requirements.yml`.
- Grupo `[windows]` en `inventory.ini` con `ansible_connection=ssh` y
  `ansible_shell_type=powershell` (ver `inventory.ini.example`).
- Windows 11 **Pro** o superior para RDP, y una cuenta **con contrasena**: SSH y
  RDP rechazan contrasenas vacias.

### Preparar la maquina (una vez)

Ansible necesita SSH funcionando. Dentro de Windows, en PowerShell como
administrador:

```powershell
.\windows\bootstrap.ps1 -PublicKey 'ssh-ed25519 AAAA... usuario@equipo'
```

El script instala OpenSSH Server, abre el puerto 22 y autoriza la clave. Para
administradores la clave va en `C:\ProgramData\ssh\administrators_authorized_keys`
con permisos restringidos: `~\.ssh\authorized_keys` se ignora y
`ssh-copy-id` no sirve (usa comandos de shell Unix que CMD no entiende).

### Uso

```bash
ansible -i inventory.ini windows -m ansible.windows.win_ping
ansible-playbook -i inventory.ini windows.yml
ansible-playbook -i inventory.ini windows.yml --tags zsh       # solo zsh
ansible-playbook -i inventory.ini windows.yml --limit win11-vm
```

Etiquetas: `msys2`, `winget`, `zsh`, `terminfo`, `terminal`, `remote`. Variables en
`roles/windows/defaults/main.yml` (por ejemplo `windows_ssh_default_shell`
para volver a PowerShell, o `windows_admin_authorized_keys`).

### Detalles que importan

- `db_home: windows` en `nsswitch.conf`: sin esto, los perfiles de Windows
  Terminal usan `/home/<usuario>` de MSYS2 (vacio) y zsh lanza su asistente de
  configuracion, mientras que por SSH `HOME` apunta a `C:\Users\<usuario>`.
- `/etc/zsh/zshenv` pone `/ucrt64/bin:/usr/bin` en el `PATH`: zsh lanzado por
  sshd no pasa por `/etc/profile`.
- El terminfo `xterm-ghostty` evita caracteres duplicados y restos al teclear
  por SSH desde Ghostty.
- El `.zshrc` de Windows (`roles/windows/files/zshrc`) es una version adaptada
  del de Linux: sin `fnm`, `herdr`, `xdg-open` nativo ni rutas de `/home`, y con
  `unset PROMPT PS1` porque zsh hereda `PROMPT=$P$G` de CMD.
- `settings.json` de Windows Terminal usa opacidad 100 y sin acrilico: sin GPU
  en la VM el desenfoque hace lento el cursor.
- Oh My Zsh y los plugins se clonan una vez; el rol no los actualiza.

### VMs Windows en libvirt/KVM

El rol no crea la VM; solo la configura una vez instalada. Al crearla:

- Disco y NIC en **virtio**: monta tambien `virtio-win.iso`. En el instalador,
  "Cargar controlador" -> `E:\amd64\w11` (disco). Si no hay red en el OOBE:
  Shift+F10 y `pnputil /add-driver E:\NetKVM\w11\amd64\netkvm.inf /install`.
- UEFI con Secure Boot, TPM 2.0 emulado y `cpu host-passthrough`.
- Quita `hv-evmcs` de las opciones de Hyper-V en CPUs AMD (solo existe en
  Intel); QEMU no arranca con esa opcion.
- Con SELinux, el disco en un ext4 sin etiquetas (`unlabeled_t`) genera avisos
  AVC; se arregla con `semanage fcontext` y `restorecon` sobre la carpeta de
  imagenes.
- El nombre de la VM no resuelve por DNS: usa la IP de
  `virsh net-dhcp-leases default` en `ansible_host`.

## Virtualizacion (KVM/libvirt)

El playbook `virtualization.yml` deja un equipo Linux listo para alojar VMs:
QEMU/KVM, libvirt, virt-manager, UEFI (OVMF), TPM emulado (swtpm) y la red
`default` de libvirt iniciada y en autoarranque. Anade tu usuario a los grupos
`libvirt` (y `kvm` fuera de Fedora).

```bash
ansible-playbook -i inventory.ini virtualization.yml --limit lenovo-work --ask-become-pass
```

- Fedora: `@virtualization` mas `swtpm`, `edk2-ovmf` y `virtiofsd`, con los
  daemons modulares de libvirt (`virtqemud.socket`, etc.).
- Debian y Ubuntu: `libvirt-daemon-system`, `qemu-system-x86`, `virtinst`,
  `ovmf`, `swtpm`.
- Arch y Alpine: paquetes equivalentes. Solo Fedora esta probada.
- Falla con un mensaje claro si no existe `/dev/kvm`.
- Cierra y abre sesion despues para que los grupos tengan efecto.
