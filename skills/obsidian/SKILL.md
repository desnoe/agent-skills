---
name: obsidian
description: >
  Use whenever reading, creating, organizing, or updating notes in the personal
  Obsidian vault (~/obsidian), or when deciding where documentation and tasks
  belong across Obsidian, GitHub repositories, and YouTrack (VIE and CODE).
---

# Obsidian

The personal vault `Perso` is available at **`~/obsidian`** in every environment (macOS symlink to Dropbox, `rclone` FUSE mount on Antigravity Cloud). Edit its Markdown files directly; never run sync commands.

**Before touching the vault or deciding where something belongs, read `~/obsidian/AGENTS.md`** and follow it. It is the single source of truth for:

- the Obsidian / GitHub / YouTrack boundaries,
- the vault structure, frontmatter and link conventions,
- safety guardrails.

If `~/obsidian` is missing or empty, the mount is not up: tell the user instead of creating files there.
