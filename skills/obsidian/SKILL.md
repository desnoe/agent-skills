---
name: obsidian
description: >
  Manages personal and cross-project Markdown documentation in the ~/obsidian
  vault and enforces the unified boundary between Obsidian (upstream ideas,
  cross-project and personal notes), GitHub repositories (code-level technical
  docs via gh), and YouTrack (task tracking in VIE and CODE via youtrack CLI).
  Use whenever reading, creating, organizing, or updating notes in Obsidian, or
  deciding where documentation and tasks belong across Obsidian, GitHub, and
  YouTrack.
---

# Obsidian Vault & Unified Project Workflow

The personal Obsidian vault is mounted at the universal path **`~/obsidian`** in every environment:
- **Local (macOS)**: symlink `~/obsidian` pointing to the Dropbox-synced `Perso` vault.
- **Antigravity Cloud**: `rclone mount` FUSE mount at `~/obsidian` backed by Dropbox (`--vfs-cache-mode full`).

Read, search, create, and edit Markdown files directly inside `~/obsidian` using standard file tools. Do not run manual sync, pull, or push commands for Obsidian.

## Source-of-Truth Boundaries (Zero Duplication)

Before writing documentation or tracking tasks, apply this strict separation:

1. **YouTrack (`youtrack` CLI) — Tasks & Execution Only**
   - **Never** use the YouTrack Knowledge Base (`youtrack article`).
   - **`VIE` (*My Life*)**: personal life, administrative tasks, and personal IT/data migrations.
   - **`CODE`**: all software and repository tasks.
     - Identify the target GitHub repository using the **`Repo`** enum custom field (exact GitHub repository name, e.g. `agent-skills`; leave empty for cross-repo tasks).
     - Use **`Epic`** strictly for time-bounded deliverable milestones that reach `Done`, never as a permanent container for a repository.
2. **GitHub Repository (`README.md`, `docs/`, via `gh` CLI) — Code Documentation**
   - Once a code repository exists, store everything tied to the code inside that repository: technical architecture, installation, configuration, CLI usage, and deployment. A cloned repository must be self-contained.
3. **Obsidian (`~/obsidian`) — Upstream, Cross-Project & Personal Knowledge**
   - Store project ideation before a repository exists, the overarching "why", cross-project architectures spanning multiple tools or life areas, personal notes, and migrated OneNote notebooks.
   - Do **not** maintain actionable task backlogs or duplicate code-level `README` instructions in Obsidian.

## Vault Structure & Conventions

- **Project Dashboard**: `~/obsidian/Projets.md` — master index grouping project cards by domain and priority.
- **Project Cards**: `~/obsidian/Projets/<Titre du Projet>.md` — flat directory under `Projets/` (avoid nested sub-folders by project type; migrations are projects in `Projets/`).
- **Frontmatter**: maintain clean YAML frontmatter on project notes:
  ```yaml
  ---
  tags:
    - projet
  priority: normale # or haute (add tag 'prioritaire' when priority is haute)
  status: idée      # idée | en-cadrage | actif | en-pause | terminé
  repo: desnoe/example # optional: linked GitHub repository when created
  youtrack_id: CODE-12 # optional: linked YouTrack Epic or ticket when applicable
  updated: YYYY-MM-DD
  ---
  ```
- **Links**: use Obsidian wikilinks relative to the vault root inside vault notes (e.g. `[[Projets]]`, `[[Projets/Coach Fitness Antigravity|Coach Fitness]]`). When merging or renaming notes, update all incoming wikilinks across `~/obsidian` so no broken links remain.

## Safety Guardrails

- Never store secrets, API tokens, passwords, or raw private credentials inside `~/obsidian`.
- Confirm with the user before deleting existing notes unless explicitly requested (such as merging two notes).
