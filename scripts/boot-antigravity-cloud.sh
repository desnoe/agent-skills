#!/usr/bin/env bash
set -euo pipefail

export PATH="/opt/antigravity/bin:$PATH"

# Charger les secrets utilisateur (byoc.env + byoc_raw.env) s'ils ne sont pas encore chargés au boot de la VM
for env_file in /opt/antigravity/tokens/byoc.env /opt/antigravity/tokens/byoc_raw.env; do
  if [ -r "$env_file" ]; then
    set -a
    # shellcheck source=/dev/null
    . "$env_file"
    set +a
  fi
done

# 1. Dépendances
command -v rclone >/dev/null || (sudo apt-get update && sudo apt-get install -y rclone fuse3)

# 2. Montage Obsidian (Dropbox)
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
else
  echo "WARN: DROPBOX_RCLONE_TOKEN absent, ~/obsidian non monté" >&2
fi

# 3. Installation YouTrack CLI
command -v youtrack >/dev/null || (curl -fsSL https://jb.gg/youtrack-cli/install | bash && sudo mv ~/.local/bin/youtrack /usr/local/bin/)
# Retire le garde interactif de ~/.bashrc (bloc "case $- in ... esac") pour que les variables soient visibles des shells non interactifs
sed -i '/case \$- in/,/esac/d' ~/.bashrc 2>/dev/null || true
if [ -n "${YOUTRACK_URL:-}" ]; then
  export YOUTRACK_BASE_URL="${YOUTRACK_URL%/}"
  grep -qxF 'export YOUTRACK_BASE_URL="${YOUTRACK_URL%/}"' ~/.bashrc || echo 'export YOUTRACK_BASE_URL="${YOUTRACK_URL%/}"' >> ~/.bashrc
fi

# 4. Installation + Auth gcx (Grafana)
command -v gcx >/dev/null || (
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  gh release download -R grafana/gcx -p "*linux_$(dpkg --print-architecture).tar.gz" -D "$tmp"
  sudo tar -xzf "$tmp"/gcx_*_linux_*.tar.gz -C /usr/local/bin gcx
)
# Stockage en clair (pas de trousseau sur la VM) : doit aussi s'appliquer aux futurs shells et à l'agent
export GCX_KEYCHAIN=off
grep -qxF 'export GCX_KEYCHAIN=off' ~/.bashrc || echo 'export GCX_KEYCHAIN=off' >> ~/.bashrc
if [ -n "${GRAFANA_TOKEN:-}" ]; then
  gcx login domus --server "${GRAFANA_SERVER:-https://domus.grafana.net}" --token "${GRAFANA_TOKEN}" --yes \
    || echo "WARN: gcx login a échoué (token ou réseau), poursuite du boot" >&2
fi

# 5. Installation automatique des Skills pour Antigravity
mkdir -p ~/.agents/skills
youtrack skill install -a antigravity
gcx agent skills install gcx --force
gh skill install desnoe/agent-skills --all --dir ~/.agents/skills --force
