#!/usr/bin/env bash
set -euo pipefail

# Charger les secrets bruts (raw_secret) s'ils ne sont pas encore dans l'environnement au boot de la VM
if [ -r /opt/antigravity/tokens/byoc_raw.env ]; then
  set -a
  # shellcheck source=/dev/null
  . /opt/antigravity/tokens/byoc_raw.env
  set +a
fi

# 1. Dépendances système (rclone + fuse3)
command -v rclone >/dev/null || (sudo apt-get update && sudo apt-get install -y rclone fuse3)

# 2. Montage FUSE Obsidian (Dropbox -> ~/obsidian)
if [ -n "${DROPBOX_RCLONE_TOKEN:-}" ]; then
  mkdir -p ~/.config/rclone ~/obsidian
  (
    umask 077
    printf '[dropbox]\ntype = dropbox\ntoken = %s\n' "${DROPBOX_RCLONE_TOKEN}" > ~/.config/rclone/rclone.conf
  )

  mountpoint -q ~/obsidian || rclone mount "dropbox:/Applications/Sync Engine for Obsidian/Perso" ~/obsidian \
    --vfs-cache-mode full \
    --vfs-write-back 2s \
    --dir-cache-time 30s \
    --daemon
fi

# 3. Installation & configuration YouTrack CLI
command -v youtrack >/dev/null || (
  curl -fsSL https://jb.gg/youtrack-cli/install | bash
  sudo mv ~/.local/bin/youtrack /usr/local/bin/
)
sed -i '/case \$- in/,/esac/d' ~/.bashrc 2>/dev/null || true
if [ -n "${YOUTRACK_URL:-}" ]; then
  grep -qxF 'export YOUTRACK_BASE_URL="${YOUTRACK_URL%/}"' ~/.bashrc || echo 'export YOUTRACK_BASE_URL="${YOUTRACK_URL%/}"' >> ~/.bashrc
  export YOUTRACK_BASE_URL="${YOUTRACK_URL%/}"
fi

# 4. Installation & authentification gcx (Grafana Cloud)
if command -v gh >/dev/null; then
  command -v gcx >/dev/null || (
    tmp=$(mktemp -d)
    gh release download -R grafana/gcx -p "*linux_$(dpkg --print-architecture).tar.gz" -D "$tmp"
    sudo tar -xzf "$tmp"/gcx_*_linux_*.tar.gz -C /usr/local/bin gcx
    rm -rf "$tmp"
  )
fi

if command -v gcx >/dev/null && [ -n "${GRAFANA_TOKEN:-}" ]; then
  GRAFANA_URL="${GRAFANA_SERVER:-https://domus.grafana.net}"
  if [ -n "${GRAFANA_CLOUD_TOKEN:-}" ]; then
    gcx login domus --server "${GRAFANA_URL}" --token "${GRAFANA_TOKEN}" --cloud-token "${GRAFANA_CLOUD_TOKEN}" --yes
  else
    gcx login domus --server "${GRAFANA_URL}" --token "${GRAFANA_TOKEN}" --yes
  fi
fi

# 5. Installation unifiée des Skills Agents (~/.agents/skills)
mkdir -p ~/.agents/skills
command -v youtrack >/dev/null && youtrack skill install -a github-copilot
command -v gcx >/dev/null && gcx agent skills install gcx --force
command -v gh >/dev/null && gh skill install desnoe/agent-skills --all --dir ~/.agents/skills --force
