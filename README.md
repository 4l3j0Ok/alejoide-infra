# Personal Linux Setup

Configuracion de equipos Fedora mediante Ansible. El playbook configura los
repositorios oficiales de Docker y NetBird e instala Docker CE, NetBird, Zsh,
Oh My Zsh, Powerlevel10k y los plugins configurados, y despliega los dotfiles
de Zsh. Los scripts de instalacion anteriores fueron reemplazados por el
playbook.

## Requisitos

- Ansible instalado en el equipo.
- Acceso a `sudo` para instalar paquetes con DNF.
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
