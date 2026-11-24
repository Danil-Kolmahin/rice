# AGENTS.md — System Context & Guidelines for `rice`

## 1. Project Overview & Boundaries
- **Project:** `rice` — automated, opinionated, declarative system management framework (like Omarchy) for Arch Linux built with Ansible and Bash. Developed and maintained as a public personal system repository.
- **Core Intent:** A personal-first system definition focusing on reproducibility, strict isolation, and absolute control over every layer. General usability is secondary.
- **Dual Operating Modes:**
  1. *Live ISO Bootstrap:* Automated fresh-metal setup from an Arch live environment via `./apply` using an interactive console wizard (partitioning, encryption, base packages, and initial bootstrapping).
  2. *Idempotent Maintenance:* Running `./apply` (or `rice`) on an existing system applies declarative changes, highlighting only diffs.
- **Component Agnosticism:** While anchored around a minimal Wayland/terminal-centric stack (Arch, Sway, Qutebrowser, Alacritty, Zsh, Neovim), components are modular and decoupled so individual layers can be swapped without architectural rewrites.
- **Agent Self-Maintenance:** Any agent making major architectural changes, introducing new roles, or establishing new workflow conventions **must update `AGENTS.md`** as part of the change.

---

## 2. Security, Privacy & OPSEC (Priority Zero)
- **Threat Model & Surface Reduction:** Treat this public repository as accessible to adversaries and social engineers. Never commit personal identities, full names, locations, specific network configurations, or private operational details.
- **Secrets & Sensitive Overrides:**
  - All credentials, private environment variables, and proprietary configurations live strictly outside this repository in `../private-rice` (`~/projects/private-rice`), accessed conditionally via the `private` tag.
- **Hardened System Posture (WIP now, a lot of other hardening planned):**
  - Full-disk encryption (LUKS) under systemd-boot.
  - Locked root account.
  - Localized services (e.g. self-hosted search, local inference) to keep traffic off third-party platforms.
  - Built-in metadata cleansing and anti-fingerprinting scripts for data and media presharing obfuscation.
  - Specific security mechanisms should remain reflected directly in code/configs rather than detailed exhaustively here.

---

## 3. Design Philosophy
- **Radical Minimalism:** Ruthlessly eliminate UI noise. Determine the bare minimum interface a human brain needs to comfortably interact with computing environments. Strip interfaces down to the minimum viable feedback loop needed to interact efficiently.
- **CLI / TUI Primacy:** Maximize headless, terminal-driven workflows. Prioritize composable scripts, UNIX pipelines (`stdin`/`stdout`), and keyboard-driven navigation. Maximizes automation, scriptability, resource efficiency, and theme consistency.
- **Time-Tested FOSS:** Strongly prefer mature, architecturally sound open-source software over transient, trend-driven tooling. Adhere to the UNIX philosophy: small programs doing one job well.
- **Strict XDG Compliance:** Zero toleration for `$HOME` dotfile clutter. System environment files enforce standard XDG base paths (`~/.config`, `~/.local/share`, `~/.local/state`, `~/.cache`) across all runtime engines, SDKs, and user tools.
- **Centralized Palette Theming:** A single source of truth (CLI-like 16-color palette) coordinates base terminal colors across both CLI tools and GUI surfaces (WIP; keep implementations agile and avoid rigid color coupling).

---

## 4. Hardware Profiles & Roadmap

### Current Target Environment
- **Primary Machine:** Laptop with hybrid graphics (Intel CPU + discrete NVIDIA GPU).
  - *Constraint:* Discrete NVIDIA under Wayland introduces driver and power management complexity that requires explicit workarounds - with most painful being browser and gaming support at the moment. Future hardware shifts will intentionally move to AMD.
- **Virtualization:** Local QEMU / KVM Arch Linux guests.

### Platform Expansion & Vision
- **Target Environments:**
  - Headless servers (GUI-less; hosting modular workloads like home automation, monitoring, or observability stacks).
  - Workstations / custom desktop PC.
  - Non-NVIDIA modern laptops (e.g. Framework).
  - Mobile devices (exploring postmarketOS / Arch ARM / Linux phones while navigating ARM package availability and ecosystem limits).
- **Automated Profile Detection:** Future bootstrap roadmap envisions auto-detecting hardware type (server, VM, laptop, desktop, mobile) during initial installation and presenting tailored role/tag defaults.

---

## 5. Repository Structure & Execution Model

### Directory Layout
```
rice/
├── apply                     # Bootstrap & run entrypoint (handles ISO live install & post-boot runs)
├── ansible.cfg               # Ansible defaults, collections path, task profiling
├── pyproject.toml / uv.lock  # Python dependencies managed by uv
├── playbook.yml              # Central orchestration playbook
├── group_vars/all/
│   ├── 10-defaults.yml       # Global vars and theme palette definitions
│   └── 99-local.yml          # Local machine-specific overrides (gitignored)
├── roles/
│   ├── bootstrap/            # Chroot & early-stage setup: sudoers, zsh, xdg, ly, plymouth, git
│   ├── base/                 # Core CLI/TUI system: base utilities, yay/aur, swap, maintenance, nvim
│   ├── gui/                  # Graphical environment: Sway, Alacritty, Qutebrowser, local search
│   ├── vivobook-laptop/      # Machine-specific quirks: audio firmware, hardware workarounds
│   ├── vm-platform/          # VM guest platform setup: openssh, sshd (tag: platform-specific)
│   ├── vm/                   # QEMU / KVM / libvirt stack (tag: vm-emulation, never by default)
│   ├── games/                # Gaming stack & multilib (tag: games, never by default)
│   └── local-llm/            # Local LLM service & acceleration (tag: local-llm, never by default)
└── CREDITS.md                # Attributions for third-party media assets
```

### Execution & Tags
- **Invocation:** Execute via `./apply` or the deployed wrapper `rice` (invokes `ansible-playbook -K -i localhost, -c local playbook.yml "$@"` inside the `uv` virtualenv).
- **Core Tags:**
  - `bootstrap`: Initial base system prep, core users, shells, display manager.
  - `base`: Core headless utilities, daemons, AUR helper, editor setup.
  - `gui`: Desktop compositor, terminal, browser, notification daemon (`never` by default unless specified).
  - `platform-specific`: Platform tier configuration (e.g. VM guest services).
  - `machine-specific`: Hardware-conditional role inclusion.
  - `private`: External hook for `../private-rice` containing non-public variables and assets.
  - Optional feature sets tagged with `never`: `vm-emulation`, `games`, `local-llm` (and future `server` / `orchestrator` profiles).

---

## 6. Implementation Conventions for Agents
1. **Idempotence Above All:**
   - Always prefer built-in Ansible modules (`ansible.builtin.copy`, `ansible.builtin.template`, `ansible.builtin.systemd_service`, `ansible.builtin.lineinfile`) over raw shell execution.
   - For package checks and custom commands, supply appropriate `changed_when`, `failed_when`, or `creates` attributes.
2. **Strict Palette Adherence:**
   - Never hardcode arbitrary RGB hex codes into GUI or shell configurations.
3. **Respect XDG Standards:**
   - Dotfiles must never be placed raw in `$HOME` unless required by stubborn third-party tools that lack XDG configuration options.
   - Keep user configuration in `~/.config/` and persistent state/data in `~/.local/share/` or `~/.local/state/`.
4. **Shell Script Quality:**
   - All custom scripts in `.local/bin` must start with `#!/usr/bin/env bash` and `set -euo pipefail`.
   - Prefer lightweight Unix utilities (`awk`, `sed`, `jq`) over heavyweight dependencies.
5. **Private Configurations:**
   - Under no circumstances should secrets, tokens, personal keys, or private identifiers be added to git-tracked files in this repo.
   - Private assets belong strictly in `../private-rice` via the `private` role hook.
