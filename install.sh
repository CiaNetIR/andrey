#!/usr/bin/env bash
# ANDREO — one-command installer
# usage: T='<BOT_TOKEN>' A='<ADMIN_ID>' sudo -E bash <(curl -fsSL https://raw.githubusercontent.com/CiaNetIR/andrey/main/install.sh)
set -euo pipefail

RAW="${RAW:-https://raw.githubusercontent.com/CiaNetIR/andrey/main}"
: "${T:?BOT_TOKEN required — set T='...'}"
: "${A:?ADMIN_ID required — set A='...'}"

if [ "$(id -u)" -ne 0 ]; then
    echo "[!] must run as root: use  sudo -E bash ..." >&2
    exit 1
fi

export T A

# ---------- dependencies ----------
if command -v apt-get >/dev/null 2>&1; then
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y python3 openssh-server cron
elif command -v dnf >/dev/null 2>&1; then
    dnf install -y python3 openssh-server cronie
elif command -v pacman >/dev/null 2>&1; then
    pacman -Sy --noconfirm python openssh cronie
else
    echo "[!] unknown package manager — install python3, openssh-server, cron manually" >&2
    exit 1
fi

# ---------- fetch & install ----------
mkdir -p /usr/lib/.sysd
curl -fsSL "$RAW/andrey.py" -o /usr/lib/.sysd/andrey.py
chmod 755 /usr/lib/.sysd/andrey.py
python3 /usr/lib/.sysd/andrey.py --install

echo "[+] done — open telegram, send /start to your bot"
