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
