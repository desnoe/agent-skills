# agent-skills

Personal AI agent skills (`skills/*/SKILL.md`) and Cloud VM bootstrap scripts for a unified **Antigravity Local & Cloud** workflow.

## Included Skills

- **`obsidian`** (`skills/obsidian/SKILL.md`): conventions for reading/editing the universal `~/obsidian` vault and enforcing the boundary between **Obsidian** (upstream/cross-project/personal notes), **GitHub repositories** (code documentation via `gh`), and **YouTrack** (`VIE` & `CODE` task management via `youtrack`).

Vendor CLI skills are installed directly from their respective binaries rather than duplicated here:
- `youtrack skill install -a github-copilot` (`youtrack-cli`)
- `gcx agent skills install gcx --force` (`gcx`)

## Installation

### Antigravity Cloud (ephemeral VM boot)

See [`scripts/boot-antigravity-cloud.sh`](scripts/boot-antigravity-cloud.sh), or install the custom skills directly with `gh`:

```bash
gh skill install desnoe/agent-skills --all --dir ~/.agents/skills --force
```

Required secrets in `/opt/antigravity/tokens/byoc_raw.env`:
- `DROPBOX_RCLONE_TOKEN` — Dropbox rclone OAuth JSON token for mounting `~/obsidian`
- `YOUTRACK_URL` & `YOUTRACK_TOKEN` — YouTrack Cloud URL and permanent token
- `GRAFANA_TOKEN` (and optional `GRAFANA_SERVER`, `GRAFANA_CLOUD_TOKEN`) — Grafana service account token (`glsa_...`)

### Local Development (macOS)

Symlink skills directly into `~/.agents/skills/` so local edits take effect immediately:

```bash
mkdir -p ~/.agents/skills
ln -sfn ~/git/github.com/desnoe/agent-skills/skills/obsidian ~/.agents/skills/obsidian
youtrack skill install -a github-copilot
gcx agent skills install gcx --force
```

Validate skill format before pushing:

```bash
gh skill publish --dry-run
```
