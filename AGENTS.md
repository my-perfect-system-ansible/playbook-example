# AGENTS.md — my-perfect-system ecosystem

This file documents the `odem.*` Ansible-collection ecosystem plus the
`mps.*` config/tool repos, and serves as the repo doc of **playbook-example**
— the common-playbooks + tooling repo. It is the canonical home of the
cross-collection conventions: both folder roots symlink their `AGENTS.md`
here (`my-perfect-system-ansible/AGENTS.md` → `playbook-example/AGENTS.md`,
`my-perfect-system/AGENTS.md` → the same file). The former `manage/` repo —
which held the cross-repo `Justfile` and this documentation — was retired
2026-11-26; every one of its targets moved into this repo (see
[Justfile](#justfile)).

## Repos

Each `odem-*` subdirectory is its own Git repository, published on GitHub
under `github.com/my-perfect-system-ansible`, and intended to be published
to Ansible Galaxy as the long-term distribution path.

| Repo | Galaxy name | Version | Depends on | Purpose |
|---|---|---|---|---|
| `odem-os/` | `odem.os` | 0.7.1 | ansible.posix | Operating system init **plus the shared per-user identity model, system tweaks, and per-user backup restore** — package sources, unattended-upgrades, locale/keyboard/timezone, core CLI tooling, the merged `odem.os.user` role (users, groups, SSH keys, sudoers, group folders, `user_*` model, `odem_*` filter plugins), the merged `odem.os.tweaks` role (zram, tmpfs ramdisks, kmscon), and the merged `odem.os.backup` role (SSH keys/config/authorized_keys, Brave bookmarks, home directory). Debian 13 + Fedora 45. |
| `odem-terminal/` | `odem.terminal` | 0.3.4 | odem.os, ansible.posix | Shell and editor environment — bash, vim, nvim, tmux, kitty, fonts, python, rust, scripts, skeletons. Mostly per-user. Debian 13 + Fedora 45. |
| `odem-development/` | `odem.development` | 0.3.7 | odem.os, ansible.posix | Per-user development tooling — opencode, java, dotnet, espidf, latex, lmstudio, unity, pi, omp, **gdb** (mps-development-gdb heap-debugging & RE kit). |
| `odem-desktop/` | `odem.desktop` | 0.6.4 | odem.os, ansible.posix | Desktop GUI / window manager environment — grubmenu and browser (firefox + brave), plus per-user qtile/rofi/thunar/trayhub/essentials (incl. gnome tools)/kanata/lightdm/hyprland (greeter + x11 + wm) and system-level thunderbird/spotify. Debian 13 + Fedora 45. |
| `odem-hardening/` | `odem.hardening` | 0.4.0 | odem.os, ansible.posix, community.crypto | System-level hardening — firewall (iptables), apparmor, auditd, AIDE, fail2ban, Wazuh agent, CIS lockdown (clones `ansible-lockdown/DEBIAN13-CIS`). |
| `odem-services/` | `odem.services` | 0.4.5 | odem.os, ansible.posix, community.docker | Service deployment and configuration — docker (via the `mps-services-docker` repo), openvpn (from the `mps-services-openvpn` repo), monitoring (mps-services-monitoring stack), openwebui, umi (UMI Tools from `mps-services-umi`), artex (self-hosted agent platform from third-party `BaaRai/ARTEX`, all-Docker installer run inside a `docker:cli` container). |
| `odem-alloy/` | `odem.alloy` | 0.2.0 | odem.os, ansible.posix | Observability collection — Alloy agent install plus host, docker, monitoring, and fail2ban log collection, blackbox, proxy, and sms exporters. |

The `odem-base`, `odem-users`, `odem-optimize`, and `odem-backup` collections were deleted (2026-11): their content merged into `odem.os` — `odem.base.identity` + `odem.users.*` into the `user` role + `plugins/filter/`, `odem.optimize.{zram,ramdisks,kmscon}` into the `tweaks` role, `odem.backup.backup` into the `backup` role. The conventions documentation lives in this file. Old GitHub URLs 301-redirect.

Collections `odem-os`, `odem-terminal`, `odem-desktop`, `odem-development`, and `odem-hardening` are Fedora-ready — see [Platform support conventions](#platform-support-conventions). `odem-services` is partially Fedora-ready (`docker` + `umi` declare Fedora and carry Fedora install paths; `artex` is distro-agnostic — it only needs a Docker socket); `monitoring`/`openvpn`/`openwebui` and all of `odem-alloy` are still Debian 13 only.

`playbook-example/` (this repo) consolidates the **common playbooks** (inventory-agnostic, every play `hosts: all`) beside `inventories/<name>/` — one subfolder per inventory, each with its own `inventory.ini` + `ansible.cfg` — plus ALL cross-repo tooling: playbook runs, collection build/install, git ops, Galaxy publish, lint/molecule/list-roles/list-collections. `mps-container-docker/` (in the my-perfect-system org) builds the self-contained mps container image — public repo links only, local ansible provider.

## Standalone `mps-container-*` / `mps-terminal-*` / `mps-desktop-*` / `mps-services-*` repos

Non-collection Git repositories versioned in the sibling
`../../my-perfect-system/` folder (GitHub org `my-perfect-system`) — plain
configuration and tool repos, each self-contained: standalone `install.sh`
works without Ansible, and the odem roles can rely on the repo installers
(`odem.terminal.bash`/`nvim`/`vim` for the respective repos).

Each repo ships: `bootstrap.sh` — the `curl | bash` entry point shown atop each
README; `install.sh` — idempotent deploy: distro detection, then the matching
`install-<distro>.sh` for OS-specific packages (best-effort, config deploys
even without sudo), then the per-user config deploy; `install-debian.sh` /
`install-fedora.sh` — the apt/dnf package lists and system tools, gated by
`MPS_<NAME>_ENABLE_*` env toggles mirroring the role toggles. The bootstrap
clones the repo via https to
`${MPS_REPO_DIR:-${REPO_DIR_DEFAULT}}/<repo>` — `REPO_DIR_DEFAULT` is the
per-repo variable at the top of each `bootstrap.sh` (default
`/srv/repo/github/my-perfect-system/mps`, matching `odem.os.user`'s
`user_default_repo_dir_mps`), overridable per invocation with the
`MPS_REPO_DIR` env var — one clone per host, shared by all users, so the
ansible role and standalone installs converge on the same clone. Clone/pull
run through `sudo` (the dir is root-owned); a failed pull falls back to the
existing clone, so non-admin users install from whatever an admin cloned.
`install.sh` then runs as the invoking user (per-user `$HOME`, or `/etc` and
system tools with `sudo`).

| Repo | Purpose |
|---|---|
| `mps-terminal-bash/` | Bash shell configuration — `~/.bashrc` loader plus `~/.config/bashrc/` (main config, prompt, colors, distro detection, logout). |
| `mps-terminal-bash-aliases/` | System-wide bash alias files `.bashrc_alias_*`, deployed to `/etc/bash_aliases.d/` and sourced alphabetically by the bash config. Supersedes the former `mps-bash-aliases` repo. |
| `mps-terminal-nvim/` | Neovim configuration (lazy.nvim, native `vim.lsp`, blink.cmp) in `config/nvim/`, deployed to `~/.config/nvim/`. Authoring rules in its `AGENTS.md`. Supersedes the former `mps-nvim` repo. |
| `mps-terminal-vim/` | Lean Vim config — `config/vim/.vimrc` deployed to `~/.vimrc`, plus a `~/.NERDTreeBookmarks` seed (only-if-absent). Supersedes the former `mps-vim` repo. |
| `mps-terminal-fonts/` | System-wide font installer — Nerd Fonts (JetBrainsMono) and icon fonts (codicon) downloaded to `/usr/share/fonts`, `fc-cache` rebuild. Installed by the `odem.terminal.fonts` role via its `install.sh`. |
| `mps-terminal-kitty/` | Kitty terminal config — `config/kitty/kitty.conf` deployed to `~/.config/kitty/`. Supersedes the role's embedded copy. |
| `mps-terminal-scripts/` | CLI helper scripts — `scripts/` deployed per-user to `~/.local/bin` (mode 0700). Supersedes the former `mps-scripts` repo; hosts `merge-ansible-configs.bash`. |
| `mps-terminal-skeletons/` | Project skeleton templates — `skeletons/` deployed system-wide to `/etc/mps/skeletons/`. Supersedes the role's embedded copy. |
| `mps-terminal-tmux/` | tmux + tmuxinator config — `config/tmux/` and `config/tmuxinator/` deployed to `~/.config/`. Supersedes the role's embedded copy. |

| Repo | Purpose |
|---|---|
| `mps-desktop-kanata/` | kanata keyboard remapper config — `config/kanata/` deployed to `~/.config/kanata/`; install.sh also sets up the uinput group + udev rule and (optionally) installs kanata via rustup/cargo. |
| `mps-desktop-qtile/` | qtile window manager config — plain `config/qtile/` Python modules (single config spot `config/qtile/settings.py`) copied per user by the `odem.desktop.qtile` role, plus `home/` dotfiles, `etc/qtile.desktop` (xsession) and `scripts/` (autostart + startup/reload/restart helpers). |
| `mps-desktop-rofi/` | Rofi launcher config — `config/rofi/` (config.rasi + themes) deployed to `~/.config/rofi/`, themes also to `/usr/share/rofi/themes`, `scripts/rofi-boot-*.bash` to `~/.local/bin`. |
| `mps-desktop-thunar/` | Thunar file manager config — `config/{Thunar,xfce4}` deployed to `~/.config/`. |
| `mps-desktop-trayhub/` | mps-trayhub — modular pluggable system-tray application (PyQt6): `tray_hub/` package + `main.py`, `user_plugins/` seeds → `~/.config/mps-trayhub/plugins/`; `install.sh` deploys per user (app to `~/.local/share/mps-trayhub`, launcher, rofi wiring, desktop entries) — run per user by the `odem.desktop.trayhub` role; PyQt6 runtime via `install-{debian,fedora}.sh` (`python3-pyqt6`) or the role's `trayhub_packages`. |
| `mps-container-docker/` | self-contained mps container image — Debian base, odem.* collections via public git links (`requirements.yml`), playbook-example clone, build-time apply via the local provider; `install.sh` = `docker compose build`; its own Justfile (build/run/shell/config/up/down) took over the former manage `docker-*` targets. |

| Repo | Purpose |
|---|---|
| `mps-services-docker/` | Docker Engine installer — Debian: official Docker apt repo (`docker-ce` suite, `docker-compose-plugin` included); Fedora: packaged `moby-engine` + `docker-compose` (version-checked, official dnf repo as fallback) — Fedora needs no `docker-compose-plugin` package: the `docker-compose` package ships the Compose v2 CLI plugin natively at `/usr/libexec/docker/cli-plugins/docker-compose` (`/usr/bin/docker-compose` is only a re-exec shim — NEVER link it into a plugin discovery dir, that makes every `docker compose` call an infinite exec loop). The engine is never started by the installer (the `odem.services.docker` role owns service management + daemon.json). |
| `mps-services-openvpn/` | OpenVPN docker-compose stack (server/client/networks/PKI generation) — cloned and driven by `odem.services.openvpn`. |
| `mps-services-monitoring/` | Prometheus + Loki + Grafana (+ optional Wazuh) docker-compose stack — cloned and driven by `odem.services.monitoring`. |
| `mps-services-umi/` | UMI Tools (`unattend_my_iso`) — Python CLI that turns stock distro ISOs into fully unattended installs (answer files, initramfs/squashfs patching, xorriso repack, QEMU/KVM boot with managed networking). Curl-installable standalone (`bootstrap.sh` + `install.sh` + `install-debian.sh`/`install-fedora.sh`, per-user venv); cloned and driven by `odem.services.umi`. Moved 2026-12 from `odem/unattend-my-iso` (kept for a transition period). |
| `mps-development-gdb/` | gdb heap-debugging & reverse-engineering kit — per-feature installers + Makefile (peda/Pwngdb+angelheap/gef/pwndbg clone to the **common repo location** with the peda six fix + glibc ≥ 2.41 angelheap tracemalloc patch, `~/.gdbinit` multiplexer with `init-*` + `pwn` defines + guarded gdbrpc source, heapview/stackview auto-refresh view panes, test binaries). Curl-installable standalone (`bootstrap.sh` + `install.sh` + `install-debian.sh`/`install-fedora.sh`); cloned + driven by `odem.development.gdb`. Moved 2026-12 from `odem/heap-tools`. |

The sibling-repo list these tables describe lives in `scripts/git.bash`
(`REPOS`) — `just git-{clone,status,pull}` / `just git-commit 'msg'` iterate
it; the `odem-*` subset (`COLLECTIONS`, derived in the same script) drives
`just lint` / `list-roles` / `molecule`, and `publish.bash` sources the same
library. All of these targets moved here from the retired `manage/` repo
(2026-11-26).

## Per-repo layout

```
odem-<col>/
├── galaxy.yml                  # collection metadata + dependencies
├── changelogs/                 # changelog fragments + compiled changelog.yaml
├── meta/                       # collection-level runtime.yml
└── roles/                      # the actual roles
    └── <role>/
        ├── defaults/main.yml   # role-specific defaults + per-role toggle vars
        ├── files/              # static files deployed to hosts (optional)
        ├── meta/
        │   ├── main.yml        # galaxy_info + role dependencies
        │   └── argument_specs.yml
        └── tasks/
            ├── main.yml        # orchestrator: include install.yml / facts.yml / configure.yml etc.
            ├── install.yml     # system package installation
            ├── configure.yml   # per-user config deployment
            └── facts.yml       # role-internal set_fact computations (see below)
```

## Role structure conventions

Every role follows the same flow inside `tasks/main.yml`:

```yaml
- include_tasks: install.yml      # system-level installation
- include_tasks: facts.yml        # role-internal set_fact computations
- include_tasks: configure.yml    # per-user config deployment
```

Some roles also include:

- Inline conversion blocks inside a subpart file (e.g. the tmpfs conversion block in `odem.os.tweaks` `tasks/ramdisks.yml`) — multi-step operations too large for a single task block, gated by a task-level `when:`.

## Task naming convention

Every `name:` field in `tasks/*.yml` and `handlers/*.yml` is a **bare action phrase** describing what the task does — no role-name prefix, no quoted string wrappers.

Examples:

```yaml
- name: Install bash-completion when enabled
- name: Deploy per-user .bashrc
- name: Configure net.ipv4.ip_forward for NAT
- name: Rebuild font cache
```

Rules:
- No `<ROLE>_MAIN - …`, no `<ROLE> - …`, no `DESK_BRAVE_INSTALL - …`. The role context is already implied by the file path.
- Names are unquoted (no `"..."`).
- They correspond 1:1 to the action — quick to scan in ansible-playbook output.
- `notify:` references match the bare name of the handler task. Handler files (`handlers/main.yml`) follow the same convention.

Do **not** reintroduce the historical `<ROLE_NAME> - <message>` prefix. The first thing a future reader of a play log needs is the action, not the file path.

## Platform support conventions

`odem.*` roles support the **Debian** and **RedHat** platform families. The platform gate lives exactly once, in `odem.os.user` (`tasks/identity.yml`):

```yaml
- name: Assert supported target platform
  ansible.builtin.assert:
    that:
      - ansible_facts['os_family'] in ['Debian', 'RedHat']
    fail_msg: "This role supports Debian and RedHat family distributions only"
    quiet: true
```

The assert lives in `identity.yml`, so it fires wherever identity is resolved — in `odem.os.user` itself and in every consuming role's lazy guard (see [Identity resolution protocol](#identity-resolution-protocol)) — not only where the role is applied explicitly. Leaf roles do **not** re-assert the platform — they branch per family with `when: ansible_facts['os_family'] == 'Debian'` / `== 'RedHat'` conditions. Debian-only features (debconf, `/etc/default/*`, tasksel, `update-alternatives`, apt sources templates) are gated to `== 'Debian'` and skipped on Fedora.

### Package installation — dnf CLI pattern on RedHat

All RedHat-family package installs go through the **`dnf` CLI** (`ansible.builtin.command: dnf install -y ...`), never `ansible.builtin.package`. Reason:

- Fedora 45 ships Python 3.15, which breaks ansible-core 2.19 module execution (`dataclasses._is_type` removed) — the interpreter must be pinned (`ansible_python_interpreter: /usr/bin/python3.13`).
- A pinned 3.13 interpreter lacks the `libdnf5` Python bindings the ansible `dnf` backend needs — `ansible.builtin.package` fails regardless of which interpreter is used.
- The `dnf` CLI runs under the system Python (3.15) and is immune to both problems.

Idempotency is approximated with `changed_when: "'Nothing to do' not in <register>.stdout"` — `dnf install -y` is a no-op when everything is already present. Do not switch RedHat paths back to `ansible.builtin.package`.

### Per-family differences already encoded

| Topic | Debian | RedHat (Fedora) |
|---|---|---|
| auto-upgrades | `unattended-upgrades` + apt-daily timers | `dnf-automatic.timer` |
| locale | `/etc/locale.gen` + `/etc/default/locale` + debconf | `glibc-langpack-<lang>` + `/etc/locale.conf` |
| keyboard | `keyboard-configuration` + `/etc/default/keyboard` | `/etc/vconsole.conf` + `/etc/X11/xorg.conf.d/00-keyboard.conf` |
| console font | `console-setup` (Debian only) | — (skipped) |
| admin group for sudo | `sudo` | `wheel` |
| root shell/gecos | `chsh` / `chfn` (usermod refuses root) | `usermod -s` / `usermod -c` (Fedora 45 removed `chfn`/`chsh` from shadow-utils) |
| vim | `vim-nox` + addon packages | `vim-enhanced` |
| tmuxinator | apt package | `gem install tmuxinator` |
| npm global root | `/usr/lib/node_modules` | `/usr/local/lib/node_modules` (`nvim_npm_global_root` default) |

### Fedora 45 interpreter pinning

Fedora 45 hosts need `dnf install -y python3.13` as a manual bootstrap prerequisite, then in host vars:

```yaml
ansible_python_interpreter: /usr/bin/python3.13
```

Until ansible-core supports Python 3.15, this pin is required on Fedora 45+.

## `odem.os.user` — merged per-user role

`odem.os.user` (in `odem-os/roles/user/`) is the **single source of truth** for the per-user identity data model and resolve protocol, and the merged home of the former `odem.base.identity`, `odem.users.users`, `groups`, `ssh`, and `sudo` roles. No per-user role meta-depends on it — every consuming role resolves identity lazily via a first-task guard (see [Identity resolution protocol](#identity-resolution-protocol)); there is neither a per-role `resolve.yml` nor a meta dependency. The role's account management (groups, users, SSH, sudo, folders) only runs where the role is applied explicitly, e.g. `playbooks/bootstrap.yml`.

Orchestrator `tasks/main.yml`: platform assert → `identity.yml` → `folders.yml` (gated) → `groups.yml` → `users.yml` → `ssh.yml` → `sudo.yml`.

It produces four facts:

| Fact | Description |
|---|---|
| `user_resolved` | List of dicts, one per `user_list` entry: `id`, `name`, `state`, `user_roles`, plus every other field from the matching `user_catalog` entry. |
| `user_present` | `user_resolved` filtered to `state == 'present'`. |
| `user_absent` | `user_resolved` filtered to `state == 'absent'`. |
| `user_group_names` | Flat, deduplicated list of all group names referenced by present users (sourced from each user's `group` and `groups` fields). |

Each consuming role filters `user_resolved` by its own `user_roles.<key>` flag inline in its task loops:

```yaml
loop: "{{ user_resolved | odem.os.odem_filter_users('terminal_bash') }}"
loop_control:
  loop_var: entity
```

or with plain `when: entity.user_roles.<key> | default(false)` conditions.

### `user_catalog` and `user_list` — single source of truth

Both inputs to the identity model are declared and defaulted **exactly once** in `odem-os/roles/user/`:

- `odem-os/roles/user/meta/argument_specs.yml` — canonical spec, including the **full single-entity schema** for a `user_catalog` entry (every supported field: `name`, `uid`, `group`, `groups`, `append_groups`, `comment`, `shell`, `home`, `create_home`, `system`, `expires`, `password`, `ssh_keys`, `authorized_keys`, `sudo`, `user_roles`).
- `odem-os/roles/user/defaults/main.yml` — canonical defaults, including the ecosystem-wide `user_default_*` globals, per-user field defaults (`user_shell`, `user_create_home`, `user_system`, `user_expires`, `user_groups`, `user_admin_groups`, `user_append_groups`, `user_password`), two role-set profiles (`user_roles_default`, `user_roles_minimal`), group management (`user_groups_list`, `user_enable_group_extraction`), sudo macros (`user_sudo_macros`, `user_sudo_macros_files`), and empty `user_catalog: {}` / `user_list: []` ready to be overridden per host.

Per-user roles **do not** declare `user_catalog` or `user_list` in their own `argument_specs.yml` or `defaults/main.yml` — they flow through the play scope into the lazy identity guard. Re-declaring them would duplicate the schema and risk drift.

### Filter plugins

Data-shaping lives in `odem-os/plugins/filter/` (one filter per file), referenced fully-qualified because Ansible does not resolve bare filter names via a play's `collections:` list: `odem.os.odem_resolve_users`, `odem.os.odem_user_groups`, and `odem.os.odem_filter_users` (the per-user-role opt-in filter used by leaf collections).

### Identity resolution protocol

The historical per-role `resolve.yml` was removed from every role. The steps now live exclusively in `odem.os.user` (`tasks/identity.yml`):

1. **Validate** — assert `item.name in user_catalog` for each present user
2. **Resolve** — combine catalog entry with id/name/state/user_roles into `user_resolved`
3. **Split** — filter into present/absent lists
4. **Extract** — flatten each present user's `group` and `groups` fields into `user_group_names`

Consumer roles invoke the protocol via the **lazy identity guard** — the first task of every identity-consuming role (`tasks/main.yml`):

```yaml
- name: Resolve identity facts when missing
  ansible.builtin.include_role:
    name: odem.os.user
    tasks_from: identity.yml
    public: true
  when: user_resolved is not defined or user_default_repo_dir_mps is not defined
```

- `tasks_from: identity.yml` — resolve facts only; no account management.
- `public: true` — exposes `odem.os.user`'s `user_default_*` ecosystem globals to the play.
- The `when` clause needs BOTH conditions: `user_resolved` facts persist across the plays of one run, role defaults do not — the second clause forces a re-include in every play.
- Roles that consume no identity data (`odem.os.{settings,packages,tools}`, most `odem.development` roles) carry neither guard nor meta dependency.
- **Argument-spec validation renders role defaults and spec defaults BEFORE any role task** — it cannot rely on the guard. Two rules follow: `argument_specs.yml` `default:` fields are literals (never `{{ user_* }}` templates), and every consuming role whose `defaults/main.yml` templates a `user_default_*` global mirrors the canonical value in its own defaults file (inventory overrides still beat role defaults). Verify spec health with one `ansible-playbook --check --tags always` sweep over all roles — it runs only the `always`-tagged validation tasks.

### Shared group folders

The role also creates collaborative group folders. Configurable via `user_group_folders` (list of dicts: `path` + `group` + optional `mode`), gated by `user_enable_group_folders` (default `true`, empty list = no-op). Each folder is root-owned with the entry's group and the setgid bit (`user_group_folders_mode`, default `2770`) so new subfolders inherit the group; referenced groups are ensured present.

## Toggle variable pattern

Every yes/no subcomponent toggle is named `<role>_enable_<component>: bool`. Lists and config values keep their existing names; their execution is gated by the corresponding `enable_*` toggle.

Examples:

```yaml
bash_enable_bash_completion: true      # was: bash_install_bash_completion
bash_enable_aliases: true              # was: bash_install_aliases
bash_enable_fun_packages: true         # new gate for the bash_fun_packages list
firewall_enable_icmp: true             # was: firewall_allow_icmp
firewall_enable_nat_ip_forwarding: false # was: firewall_nat_enable_ip_forwarding
lockdown_enable_execute: false         # was: lockdown_execute
packages_enable_repos_main: true
tools_enable_archives: true
```

Role `defaults/main.yml` lists the toggles. Tasks apply them via `when:` clauses. `meta/argument_specs.yml` documents them for runtime validation.

## Identity user roles (denylist model)

Per-user roles are **disabled by default**. Users opt in via `user_roles.<key>: true` in their catalog entry. Keys are prefixed with the collection name:

```yaml
user_catalog:
  user01:
    user_roles:
      terminal_bash: true
      terminal_vim: true
      desktop_qtile: true
      desktop_rofi: true
      development_opencode: true
      os_backup: true
```

The convention is: `user_roles_default` defines the global default per-user role set in `odem-os/roles/user/defaults/main.yml`, and per-user catalog entries reference it via `"{{ user_roles_default }}"`. A second preset `user_roles_minimal` is provided for restricted users.

## This repo — layout

```
playbook-example/
├── Justfile                    # thin wrappers — logic in scripts/
├── scripts/                   # run-playbook / check-playbooks / install-collections / install-galaxy / vault / git / machine bootstrap / publish / lint / list-roles / molecule
│   ├── run-playbook.bash      # cd inventory + vault pw resolution + ansible-playbook
│   ├── check-playbooks.bash   # --syntax-check every playbook
│   ├── install-collections.bash # odem-* build + force-install (install-repo)
│   ├── install-galaxy.bash    # current Galaxy versions of every odem.* (install-galaxy)
│   ├── git.bash               # cross-repo git ops clone|status|pull|commit + shared REPOS/COLLECTIONS list (moved from manage/)
│   ├── bootstrap-machine.bash # fresh-machine bootstrap: prereqs + anchor clone + fetch every repo (sources git.bash)
│   ├── publish.bash           # ansible-galaxy collection publish per odem-* (moved from manage/; sources git.bash)
│   ├── lint.bash              # yamllint + ansible-lint per collection (moved from manage/)
│   ├── list-roles.bash        # role listing per collection (moved from manage/)
│   ├── molecule.bash          # molecule/default scenario per role (moved from manage/)
│   └── vault.bash             # vault lifecycle; also the shared pw-resolution lib (sourced by run-playbook.bash)
├── playbooks/                  # COMMON playbooks — hosts: all
│   ├── bootstrap.yml           #   odem.os.user + settings + packages + tools
│   ├── terminal_minimal.yml   #   bootstrap + bash/vim/tmux
│   ├── terminal_full.yml      #   bootstrap + 10 terminal roles
│   ├── desktop_minimal.yml    #   qtile/hyprland/rofi/thunar/essentials/lightdm/browser
│   ├── desktop_full.yml       #   terminal_full + qtile..spotify
│   ├── workstation_minimal.yml
│   ├── workstation_full.yml
│   ├── services.yml           #   odem.services.docker + openwebui (+ commented umi)
│   ├── alloy.yml              #   odem.alloy stack
│   ├── hardening.yml          #   odem.hardening.firewall (+ commented rest)
│   ├── wazuh.yml              #   wazuh agent (ad-hoc)
│   ├── development_minimal.yml #   odem.development.omp
│   ├── backup.yml             #   odem.os.backup restore (SSH keys, bookmarks, home)
│   ├── all.yml                #   bootstrap → terminal_full → services → alloy → hardening
│   └── testing.yml            #   ad-hoc role testing (mostly commented)
└── inventories/
    ├── home/                  # testvm (ssh) + inventory_local.ini (in-place)
    └── srv/                   # dsktest ([local] group) + srvtest ([srv] group)
```

## This repo — conventions

- **The `home` inventory is the default** — playbook runs always target it unless explicitly told otherwise; never run against `srv`. Role application and testing go through `playbooks/testing.yml` (`just testing home`, the just default): wire the role under test ACTIVE into the testing playbook, run, and leave the tier playbooks (`services.yml`, …) commented unless a tier run is explicitly wanted.
- **Playbooks are common.** No inventory-specific playbooks; environment differences live in `group_vars`/`host_vars`, never in `playbooks/`.
- **Every play targets `all`** hosts of the selected inventory. Narrow by passing `--limit <hosts,groups>` through the justfile's extra args (e.g. `just bootstrap srv --limit local`).
- **One `inventory.ini` per inventory** (`ansible.cfg` sets `inventory = ./inventory.ini`). Where one host has multiple connection modes under the SAME name (home: testvm local vs ssh), a secondary `inventory_local.ini` is kept and selected via `-i`; where modes map to distinct hosts (srv: dsktest/srvtest), both are groups in `inventory.ini` (`local`, `srv`); `--limit` picks.
- **`group_vars/all/odem_<collection>.yml`** are commented-out dumps of every collection's role defaults — the override surface. **`odem_all.yml`** holds the active cross-collection vars (`ansible_user`). Refresh the dumps with `merge-ansible-configs.bash` (mps-terminal-scripts).
- **`host_vars/<host>.yml`** holds per-host values.
- **ansible.cfg**: `collections_path = ./../../../.ansible:~/.ansible/collections` → picks up the `just install-repo` / `install-galaxy` output from this repo.
- No `galaxy.yml` — an overlay consuming the collections, not a collection.
- **Vault**: secrets live encrypted at `inventories/<name>/group_vars/all/vault.yml` (auto-loaded for every host; the encrypted file is committed — nothing sensitive is in the repo). The password file lives INSIDE its inventory at `inventories/<name>/vault-pass` (mode 0600, **gitignored** via `.gitignore` — never commit it; written by `just vault-pass-create <inv>`); `VAULT_ASK=1` prompts instead. `ansible.cfg` deliberately sets NO `vault_password_file` — a missing file there fails EVERY ansible run eagerly (verified ansible-core 2.16: startup error even with no encrypted content, `--syntax-check` included). The Justfile passes `--vault-password-file` conditionally instead.

## Machine bootstrap

`scripts/bootstrap-machine.bash` is the single entry point for a fresh
machine — one command fetches every repo of the ecosystem (28: the 7
`odem-*` collections + `playbook-example` + 20 `mps-*` repos):

```bash
curl -fsSL https://raw.githubusercontent.com/my-perfect-system-ansible/playbook-example/main/scripts/bootstrap-machine.bash | bash
```

Two phases, one file:

1. **standalone** (piped from curl, no sibling `git.bash`): installs
   prerequisites — `git`, plus the `python3.13` interpreter pin on Fedora 45+
   (the manual bootstrap prerequisite from
   [Platform support conventions](#platform-support-conventions), now encoded
   here) — clones the anchor repo `playbook-example` (the only hardcoded URL;
   this repo owns the cross-repo tooling), then re-execs the cloned copy. A
   clone predating the script falls back to plain `git.bash clone`.
2. **from clone** (sibling `git.bash` present): sources `scripts/git.bash`
   and clones every missing sibling — the REPOS list stays single-sourced
   there.

Layout created — the root is overridable with `MPS_REPO_BASE` (default
`/srv/repo/github`, the canonical repo root per `user_default_repo_dir`; pass
a custom path for dedicated data disks):

```
${MPS_REPO_BASE}/my-perfect-system-ansible/{odem-*,playbook-example}
${MPS_REPO_BASE}/my-perfect-system/mps-*
```

Requires sudo rights (package installs; root-owned base creation).
Idempotent — present repos are skipped, safe to re-run; `just git-clone`
remains the in-tree resync, `just git-pull` the update. Provisioning is NOT
part of the bootstrap — accounts/config stay with the playbooks
(`just bootstrap <inv>`); the script prints the next steps. The roles' own mps
clones under `user_default_repo_dir_mps` are independent of this development
tree — they clone/update themselves during playbook runs.

## Justfile

Recipes are thin wrappers — the logic lives in `scripts/`:
`run-playbook.bash` (run), `check-playbooks.bash` (check),
`install-collections.bash` (install-repo), `install-galaxy.bash`
(install-galaxy), `vault.bash` (the
`vault-*` targets), `git.bash` (the `git-*` targets, subcommands
`clone|status|pull|commit`), `bootstrap-machine.bash` (the fresh-machine
bootstrap; sources `git.bash`), `publish.bash` (Galaxy publish), and — moved
from `manage/` 2026-11-26 — `lint.bash` / `list-roles.bash` /
`molecule.bash` (collection tooling). Shared libraries sourced under their
`BASH_SOURCE` main guards: `vault.bash` (`resolve_vault_password`) and
`git.bash` (`REPOS` + `repo_url` + derived `COLLECTIONS` — sourced by
`publish.bash`, `lint.bash`, `list-roles.bash`, `molecule.bash`).

- `just <playbook> [inventory] [args…]` — one target per playbook,
  `inventory` defaults to `home`.
- `just run <inventory> <playbook> [args…]` — generic form; extra args pass
  through to ansible-playbook (`--limit <subset>` narrows to groups/hosts).
  **`run` depends on `install-repo`**: every playbook run force-rebuilds +
  force-installs the sibling collections first, so plays always execute
  against current collection sources — a committed change lands on the next
  run without a manual rebuild.
- `just check <inventory>` — syntax-check every playbook;
  `just graph <inventory>` — inventory tree; `just list` — inventories +
  playbooks.
- `just install-repo [collections_path]` — force build + force-install
  every sibling `odem-*` repo into `../.ansible/ansible_collections`.
- `just install-galaxy [collections_path]` — install the current Galaxy
  versions of every `odem.*` collection into the same path (consumer mode).
- `just list-collections [inventory]` — installed collections of that
  inventory.
- `just list-roles` — every role in every `odem-*` collection with its
  description.
- `just lint` — yamllint + ansible-lint per collection (skips repos without
  lint configs; exits non-zero if any collection fails).
- `just molecule <role>` — run a role's molecule/default scenario (role name
  or `odem.<col>.<role>` FQN).
- `just bootstrap-machine` — fresh-machine bootstrap: prerequisites + clone
  playbook-example (when missing) + fetch every sibling repo. Curl-able
  standalone entry (`scripts/bootstrap-machine.bash`; see
  [Machine bootstrap](#machine-bootstrap)).

- `just git-{clone,status,pull}` / `just git-commit 'msg'` — cross-repo git
  ops over every sibling repo, and `just publish [server]` —
  `ansible-galaxy collection publish` per `odem-*` collection (token from
  `GALAXY_API_TOKEN` or `.env`). All moved from `manage/` (2026-11-26).
- `just vault-{pass-create,create,edit,view,rekey,encrypt,decrypt,status}` —
  manage `inventories/<inv>/group_vars/all/vault.yml`; password file at
  `inventories/<inv>/vault-pass` (gitignored), `VAULT_ASK=1` to prompt;
  `encrypt`/`decrypt` take a path relative to `inventories/<inv>/`.

## Build, install, run

All targets run from this repo; paths are relative to the sibling collections:

```bash
just                            # default → usage (just --list)
just <playbook> [inv] [args…]   # playbooks/<playbook>.yml → inventories/<inv> (default: home)
just run <inv> <playbook> …     # generic form; args pass through (--limit, -K, --check, -i)
just check <inv>                # --syntax-check every playbook
just install-repo              # build + install every ../odem-* into ../.ansible/ansible_collections
just install-galaxy            # install the current Galaxy versions of every odem.*
just list-collections [inv]     # installed collections of inventories/<inv>
just list-roles                 # every role in every odem-* collection with its description
just lint                       # yamllint + ansible-lint per collection
just molecule <role>            # a role's molecule/default scenario
just git-clone                  # clone every missing sibling repo from GitHub (fresh install)
just git-status / git-pull      # status -sb + last commit / ff-only pull per repo
just git-commit 'msg'           # add + commit + push, every dirty repo
just publish [server]           # Galaxy publish per collection (GALAXY_API_TOKEN, or .env)
just vault-*                    # vault lifecycle (see Justfile section)
```

The default install path (`../.ansible/ansible_collections`) matches the first `collections_path` entry in `inventories/<name>/ansible.cfg`.

## Molecule

Every role of every collection carries a `molecule/default` scenario — a
**lightweight dual-platform smoke test** (`just molecule <role>` or
`just molecule odem.<col>.<role>`; docker daemon required):

- **Platforms**: `geerlingguy/docker-debian13-ansible` +
  `geerlingguy/docker-fedora44-ansible`, names `<col>-<role>-{debian,fedora}`.
  Both families run on every scenario — Fedora paths get real coverage.
- **Converge** applies the role once; molecule's idempotence phase asserts a
  second run changes nothing. Per-user roles opt a synthetic `molecule_user`
  into exactly their own role via `user_roles.<key>: true`.
- **Verify** = 2-3 basic assertions (stat / package_facts) — deliberately
  minimal; deeper tests come later.
- **Container-safety toggles** (defaults `true`, scenarios set `false`):
  `settings_enable_console` / `settings_enable_time` (systemd + timedatectl),
  `tweaks_enable_zram` / `tweaks_enable_ramdisks`,
  `kanata_enable_udev_reload` / `kanata_enable_kernel_module` /
  `kanata_enable_service`, `grubmenu_enable_regenerate` (no real `/boot`),
  `lightdm_enable_service` (containers have no systemd).
  The deploys (files, configs, packages) stay ungated.
- **kmscon** needs `trixie-backports` on Debian — the tweaks scenario
  self-configures that pocket in a `pre_tasks` step (Fedora 44 ships kmscon).
- Tooling: `~/.venvs/molecule` (molecule + molecule-docker, `ansible-core`
  pinned `2.19.11`, passlib for controller-side `password_hash`);
  `scripts/molecule.bash` prepends the venv, sets
  `ANSIBLE_ALLOW_BROKEN_CONDITIONALS=1` (molecule-docker 2.1.0 bundled
  playbooks predate core 2.19 strict conditional typing) and
  `ANSIBLE_COLLECTIONS_PATH` (our build dir + `~/.ansible` for ansible.posix).

State (2026-12-06): all 28 roles of os/terminal/desktop pass on both
platforms, and services `docker` + `umi` + `artex` are dual-platform too (the artex converge toggles the installer off — no Docker socket in a container). Hardening (6) + development (7 of 9) scenarios are still the old single-platform generated stubs (development `omp` + `gdb` are dual-platform — the gdb converge runs ALL feature toggles off, container-safe); no scenario yet: `wazuh`, `pi`, `monitoring`, `openvpn`, `openwebui`, and all 9 alloy roles.

## Publishing path to Galaxy

Every collection is built locally and installed into `../.ansible/ansible_collections/` via `just install-repo` in this repo (or `just install-galaxy` for the published Galaxy versions). To publish:

1. Push each `odem-<col>/` repo to GitHub under `github.com/my-perfect-system-ansible/odem-<col>` (one repo per collection) — done.
2. Either configure a Galaxy import on each repo and tag a release (e.g. `0.3.0`) — Galaxy auto-builds the tarball and publishes — or run `just publish`, which builds each tarball and calls `ansible-galaxy collection publish` with `GALAXY_API_TOKEN` (loaded from `.env` at this repo's root when present; template in `.env.example`).
3. Consumers then run `ansible-galaxy collection install odem.os odem.terminal odem.alm ...`.

## Merge provenance (2026-11)

- `bootstrap.yml` = home's full role list (srv's variant had
  settings/packages/tools commented out — the server host_vars carry
  `settings_*` values, so the roles are wanted there too).
- `services.yml` = union of both variants (home: docker active; srv: openwebui
  active → both active).
- srv `terminal.yml` dropped — a subset of `terminal_full.yml`.
- srv `dsktest.yml` → `wazuh.yml` (deploys the wazuh agent to `all` hosts).
- srv `ansible.cfg` default inventory fixed to `./inventory.ini` (was a
  stale `./inventory_vm.ini`).
- `install-forced` moved here from `manage/` (2026-11-26) — this repo owns the
  collection build + install step.
- The cross-repo git targets (`git-clone` / `git-status` / `git-pull` /
  `git-commit`) and `publish` moved here from `manage/` (2026-11-26), the four
  git actions merged into the one `scripts/git.bash`.
- `run-example` retired from `manage/` — covered here by `run` + the
  per-playbook targets (`--limit` / `-i` passthrough).
- Vault infrastructure (2026-11-26): the `vault-*` targets + the
  password-file convention; no variables moved into the vault yet.
  `ansible.cfg` `vault_password_file` intentionally omitted (eager failure
  on a missing file — the Justfile resolves the password source instead).
- Justfile logic extracted into `scripts/*.bash` (2026-11-26) — recipes are
  one-line wrappers; vault password resolution lives once in `vault.bash`
  (was duplicated inline across `run`, `check` and every vault recipe).
- The **`manage` repo retired** (2026-11-26): its remaining Justfile targets
  (`lint` / `list-roles` / `molecule` / `list-collections` / `usage`) moved
  here as `scripts/{lint,list-roles,molecule}.bash` + recipes; the canonical
  conventions doc (`manage/AGENTS.md`) merged into this file; the GitHub repo
  + local directory were deleted; the folder-root `AGENTS.md` symlinks
  repointed here.

## Recent refactoring notes

The following cleanup passes have been committed to the local repos:

- **`odem.os.user` meta dependencies replaced by the lazy identity guard (2026-11-26)** — all 36 `role: odem.os.user` meta deps across the 7 collections were removed. The 25 identity-consuming roles (terminal ×10, desktop ×7, services ×4, alloy `base`+`install`, `development.pi`, `hardening.lockdown`, `os.backup`) now resolve `user_resolved`/`user_present`/`user_absent`/`user_group_names` plus the `user_default_*` globals lazily via a first-task `include_role { name: odem.os.user, tasks_from: identity.yml, public: true }` guard (see [Identity resolution protocol](#identity-resolution-protocol)). Account management (groups/users/ssh/sudo/folders) now runs ONLY where `odem.os.user` is an explicit role — `playbooks/bootstrap.yml`; identity-free roles (`os.{settings,packages,tools}`, most `development` roles) carry neither guard nor dep. Consequence: a fresh host MUST be bootstrapped before any per-user role play (the guard does not create accounts), and the platform assert likewise only runs where the user role applies.
- **Validation-render follow-up (same day)** — argument-spec validation renders role `defaults/main.yml` AND spec defaults BEFORE any role task, so it cannot rely on the guard: the first live `desktop_full` run died on qtile's spec default. Fixed by (a) literal `default:` values in all 8 `argument_specs.yml` files that templated `user_default_*` (alloy sms; desktop kanata/qtile/rofi/thunar/trayhub; terminal fonts/skeletons), and (b) mirroring the canonical `user_default_repo_dir(_mps)` value in the 18 consuming roles whose `defaults/main.yml` template it. Verified with the `--tags always` sweep: 55/55 roles validate.
- **Fedora (RedHat family) support added to `odem-base`, `odem-os`, `odem-users`, `odem-terminal`** — the Debian-13-only assert in `odem.base.identity` was replaced by a family-based gate (`os_family in ['Debian', 'RedHat']`). Every Debian-specific task is now gated per family; RedHat paths install via the `dnf` CLI (see [Platform support conventions](#platform-support-conventions)). Affected roles: `package_manager`, `system_settings`, `system_tools` (os); `users` root block, `sudo` wheel mapping (users); `bash`, `fonts`, `kitty`, `nvim`, `python`, `rust`, `tmux`, `vim` (terminal). Fedora 45 added to every `meta/main.yml` platform list.
- **`odem.users.sudo` — shared macros file** — the sudo macros are no longer expanded inline into each per-user sudoers file. A shared macros file (`sudo_macros_file`, default `/etc/sudoers.d/00_macros`) renders every `sudo_macros` entry as a `Cmnd_Alias`; each per-user file references the aliases by name (`alice ALL=(ALL) ADMIN_DEFAULT, ADMIN_DEBUG`). Both files are validated with `validate: visudo -cf %s` (visudo accepts cross-file alias references). `community.general` dependency dropped from `odem-users` (sudo was its only consumer) — rules are plain `ansible.builtin.copy` with mode `0440`.
- **`odem.users.users` root block per-family** — root's shell/gecos edits use `chsh`/`chfn` on Debian (where usermod refuses root) and `usermod -s`/`-c` on RedHat (Fedora 45 removed `chfn`/`chsh` from shadow-utils). `chpasswd -e` and `chage -E` work on both.
- **`odem.terminal.nvim` fixes** — `nvim_enable_apt_deps` renamed to `nvim_enable_deps` (per-family dependency lists now); `nvim_npm_global_root` default added (`/usr/local/lib/node_modules` on RedHat vs `/usr/lib/node_modules` on Debian — the `creates:` idempotency check needs it); per-user nvim config dir is pre-created at `0700` before the `remote_src` tree copy (with `remote_src` + directory src, `copy` applies `mode` to the destination dir itself — a `mode: "0600"` on the copy produced `drw-------` nvim dirs; `mode` dropped from the copy since it never reaches files under `remote_src`).
- **`odem.terminal.vim` toggle rename** — `vim_enable_vim_nox` → `vim_enable_packages` (Fedora has no vim-nox; RedHat path installs `vim-enhanced` via dnf).
- **`examples` inventory fix** — `admin_groups: [user_default_admin_group, user_default_config_group]` in `group_vars/all/odem_users.yml` was unquoted, so users' `groups` fields carried the literal strings instead of resolving to `admin`/`config` — the groups role created junk groups named `user_default_*` and the real `admin` group never existed (surfaced on a fresh Fedora VM as `chgrp failed: failed to look up group admin`). Fixed to `admin_groups: ["{{ user_default_admin_group }}", "{{ user_default_config_group }}"]`.
- **`manage/Justfile` `run-example` passthrough** — extra args after the playbook name are passed through to `ansible-playbook` (`just run-example home vm bootstrap -K`).
- **Task name prefix removed** — every `name:` field in `tasks/*.yml` and `handlers/*.yml` across all 9 collections had its `<ROLE> -` prefix stripped (140 files, 429 names). `notify:` references rewired to the new bare names.
- **Dead options removed** from `argument_specs.yml` + matching defaults:
  - `odem-desktop/qtile`: `qtile_keepass_bin`, `qtile_keepass_db_path`, `qtile_screenlayout_hive_cmd` (keepass integration dropped; screenlayout cmd unused).
  - `odem-hardening/aide`: `aide_conf_file` (never referenced).
  - `odem-hardening/lockdown`: `lockdown_ssh_port`, `lockdown_cis_vars` (ssh_port hardcoded in `hosts.j2`; cis_vars.yml wiring was missing).
- **`users_catalog` / `users_list` centralised** — removed from every per-user role's `argument_specs.yml`. The canonical home is now `odem-base/roles/identity/meta/argument_specs.yml` (with full single-entity schema) and `odem-base/roles/identity/defaults/main.yml` (with sensible defaults and example shapes).
- **`changelogs/` folders repopulated** — fragments + compiled `changelog.yaml` exist again in the 9 original collections; `odem-services` + `odem-alloy` followed 2026-12-06 (placeholder `changelog.yaml` alongside their fragments — real compilation happens at release time).
- **Per-user roles merged into `odem.users.user`** — `odem.base.identity` (platform assert, `identity_default_*` globals, resolve protocol, group folders) and `odem.users.users`/`groups`/`ssh`/`sudo` were merged into the single role `odem.users.user` (one tasks file per subpart — `identity.yml`, `folders.yml`, `groups.yml`, `users.yml`, `ssh.yml`, `sudo.yml` — behind one orchestrator; add/del/facts logic folded into task-level `when:` checks, no `_add`/`_del`/`_facts` splits). Variables renamed to the unified `user_*` prefix (`identity_default_*`→`user_default_*`, `users_catalog`/`users_list`→`user_catalog`/`user_list`, facts `identity_users_{resolved,present,absent}`→`user_{resolved,present,absent}`, `identity_user_groups`→`user_group_names`, `admin_groups`→`user_admin_groups`, `sudo_macros*`→`user_sudo_macros*`, `groups_*`→`user_groups_*`). Filter plugins moved `odem-base/plugins/filter`→`odem-users/plugins/filter` (refs `odem.base.odem_*`→`odem.users.odem_*`). `odem.base` is now a docs-only anchor: every leaf collection's Galaxy dependency swapped `odem.base`→`odem.users`, every per-user role's meta dependency is `odem.users.user`. odem-base 0.4.0, odem-users 0.4.0.
- **`odem-meta` collection added then removed** — `odem-meta` was initially introduced as composition-only meta roles (`bootstrap`, `terminal_full`/`terminal_minimal`, `desktop_full`/`desktop_minimal`, `workstation_full`/`workstation_minimal`) that bundled leaf roles from the other collections into host classes. Each meta role was `meta/main.yml` listing `dependencies:` plus a no-op `tasks/main.yml`. The whole collection was subsequently deleted and replaced with 7 tier playbooks under `examples/inventories/home/playbooks/` (`bootstrap.yml`, `terminal_minimal.yml`, `terminal_full.yml`, `desktop_minimal.yml`, `desktop_full.yml`, `workstation_minimal.yml`, `workstation_full.yml`) using `import_playbook` chains — one less collection, no `odem.meta.*` namespace pollution, every leaf role visible at the play site.
- **`manage/Justfile` added** — cross-repo git ops (`git-status`, `git-pull`, `git-commit`), example runner (`run-example`), and force build/install (`install-forced` → `ansible-galaxy collection build --force && install --force` into `../.ansible/ansible_collections/`). Replaces the prior `odem-examples/` Make for local development loops. (The `manage` repo itself was retired 2026-11-26 — all of this lives in this repo now.)
- **Feature toggles hoisted to top of `defaults/main.yml`** — every role defaults file with `<rolename>_enable_*` toggles was restructured to put the toggles in a top section under `# Feature toggles — naming pattern: <rolename>_enable_<feature>`, followed by a `# Regular configuration` section. 13 of 49 role defaults files were affected (the rest have no toggles yet). Toggle grouping is now visually consistent across roles.
- **`examples/inventories/home/` reorganised** — `host_vars/testvm.yml` holds the host-specific `ansible_host`; `group_vars/all.yml` holds `ansible_user: deploy` (shared by every host); `group_vars/all/odem_*.yml` are commented-out reference dumps of every collection's role defaults, so users can see what they have available to override.
- **`odem.os.user` sudoers — per-group macro files + NOPASSWD (2026-11-27)** — the single shared Cmnd_Alias macros file (`user_sudo_macros_file`, `/etc/sudoers.d/00_macros`) was split per macro group: `user_sudo_macros_files` (dict alias → path) now renders one file per alias (`/etc/sudoers.d/00_macros_admin_default|admin_debug|admin_minimal`) via a looped copy task, and the legacy merged `00_macros` is removed. The per-user rule line now always carries the `NOPASSWD` flag — `sudo.nopasswd: true` → `user ALL=(ALL) NOPASSWD: ALL`, otherwise `user ALL=(ALL) NOPASSWD: <aliases>`; the macro branch previously rendered the bare aliases, which prompts for a password instead of running the commands password-free.
- **`odem.desktop.qtile` — config dir mode clobber (2026-11-27)** — the per-user config copy (`remote_src: true` + directory src) carried `mode: "0644"`, which `copy` applies to the destination directory itself — `~/.config/qtile` deployed as `drw-r--r--`, unstat-able by its owner, so `import settings` (and every `qtile-{restart,reload,autostart}` helper reading `settings.QTILE_VENV_REL`) died with `ModuleNotFoundError` and an empty venv path. `mode` dropped from that copy (pre-created `0700` + `directory_mode: "0700"` remain), mirroring the earlier `odem.terminal.nvim` fix.
- **`odem.desktop.lightdm` — autologin + Fedora service enable (2026-11-27)** — the role now covers the install-time steps the testvm session debugging surfaced. (a) Fedora ships no systemd preset for lightdm — a new `lightdm_enable_service`-gated task enables + starts the unit (RedHat-only; Debian's package postinst already enables it; molecule sets the toggle false). (b) New `tasks/autologin.yml` + `lightdm_enable_autologin` toggle configure passwordless graphical autologin: system `autologin` group + membership for the first present user opted into `user_roles.desktop_lightdm` (or `lightdm_autologin_user`), a group-gated `/etc/pam.d/lightdm-autologin` template (RedHat-only — Fedora's lightdm package ships none, and without it the autologin session dies; Debian's package ships its own), and a dropin `/etc/lightdm/lightdm.conf.d/99-mps-autologin.conf` — the `autologin-*` options must sit in `[Seat:*]`, lightdm silently ignores them in `[LightDM]` (logs "contains unknown option"). A new handler restarts lightdm when the dropin/PAM change. All four pieces were proven live on testvm (Fedora 45) before being written into the role.

- **`odem.desktop.lightdm` — graphical boot target (2026-11-28)** — enabling the lightdm unit only wires the `display-manager.service` alias; `graphical.target` is what pulls that alias in at boot. testvm (Fedora Server/Everything preset) booted `multi-user.target`, so after a reboot only a manual `systemctl restart lightdm` brought up the greeter. New `lightdm_enable_service`-gated task (family-agnostic) links `/etc/systemd/system/default.target` → `/usr/lib/systemd/system/graphical.target` via `ansible.builtin.file` (`state: link`, `force: true` — idempotent, replaces the `systemctl set-default` command). Molecule stays safe: scenarios keep setting the toggle false.

- **Machine bootstrap (2026-11-28)** — new `scripts/bootstrap-machine.bash` + `just bootstrap-machine`: the fresh-machine entry point — prerequisites (git; `python3.13` on Fedora 45+, the documented manual prerequisite now encoded), clone of the anchor repo `playbook-example` (the only hardcoded URL), then delegation to `scripts/git.bash clone` so the REPOS list stays single-sourced. Curl-able standalone, `MPS_REPO_BASE` root override (default `/srv/repo/github`). See [Machine bootstrap](#machine-bootstrap).

- **Mode-clobber round 2 + qtile helper sudo-safety (2026-11-28)** — two more instances of the `remote_src: true` + directory-`src` + `mode:` bug class (see the nvim/qtile notes above): `odem.desktop.kanata` deployed `~/.config/kanata` as `drw-------` (`mode: "0600"` on the tree copy) and `odem.terminal.skeletons` deployed `/etc/mps/skeletons` as `drw-r--r--` (`mode: "0644"`) — both fixed with the established pattern (pre-create the dir, drop `mode`, keep `directory_mode`). The `mps-desktop-qtile` helper scripts `qtile-{startup,reload,restart}.bash` now resolve the *session* user's home via `SUDO_USER`/`getent` instead of `~`/`$HOME` — running them via `sudo` previously died on `import settings` (`/root/.config/qtile` is deliberately never deployed). Documented on the lightdm enable task: starting lightdm mid-play seizes the console — a fresh-host `desktop_full` run died right after the enable task (graphical-default link, autologin dropin/PAM/group and every later role skipped); re-run and let it finish. odem.desktop 0.5.1, odem.terminal 0.3.4.

- **Desktop Fedora coverage: browser / spotify / essentials (2026-11-28)** — the last Debian-only `apt_repository` uses are gone from `odem.desktop`: (a) `browser` installs Brave on Fedora via its official RPM repo (`browser_brave_rpm_repo_url` → `/etc/yum.repos.d/brave-browser.repo`, repo file carries its own gpgkey — no separate key task) + dnf CLI install; (b) `spotify` has no official RPM repo — new `spotify_enable_flatpak`-gated RedHat path installs `com.spotify.Client` from flathub (`spotify_flatpak_{id,remote,remote_url}`); molecule converge sets the toggle false (flatpak install needs a real system, not a container); (c) `essentials` RedHat dnf lines are now defaults-driven (`essentials_packages_{base,sound,gnome}_redhat`, mirroring the Debian lists) instead of hardcoded — which had silently dropped `arandr`/`autorandr` from the Fedora install — and `picom` was added to both families' base lists. The commented `odem_desktop.yml` dumps in both inventories were refreshed. odem.desktop 0.5.2.
- **New role `odem.development.omp` (2026-11-28)** — installs the omp (oh-my-pi) coding agent per user, mirroring the `pi` role pattern: lazy identity guard → opt-in via `user_roles.development_omp` → pre-create `~/.local/bin` (0700) → `get_url` the installer (`omp_installer_url`, default `https://omp.sh/install`) → `sudo -u <user> bash <installer>` with `creates: ~/.local/bin/omp` idempotency (`omp_cli_bin`). New common playbook `playbooks/development_minimal.yml` (just the omp role) + matching `just development_minimal` recipe. Dual-platform molecule scenario (debian13 + fedora44) included — the first development role with one; prepare creates the synthetic `molecule_user` account (the guard does not create accounts). odem.development 0.3.5.

- **`odem.os.backup` — Brave bookmarks were never copied (2026-11-28)** — the restore task is gated by `backup_enable_persist_brave`, and the home inventory carried an *active* `false` (a leftover from the former odem-backup defaults dump that was merged into `odem_os.yml`) — so the task skipped silently while ssh/home restores ran. Flipped the active home override to `true` (the role default stays `false`; srv keeps the commented dump). Second bug found while reproducing: `ansible.builtin.copy` does NOT create missing destination parents — on a fresh profile `~/.config/BraveSoftware/Brave-Browser/Default/` does not exist until Brave first runs, so the copy would fail with "Destination directory does not exist". New preceding task ensures the profile dir (per user, `become_user`, 0700) under the same `backup_enable_persist_brave` gate. odem.os 0.7.1.

- **New role `odem.desktop.hyprland` (2026-11-28)** — Hyprland Wayland compositor for WM testing. Debian 13 has no hyprland in trixie main — only trixie-backports (0.55.x); the role ensures the backports pocket itself (deb822 list file, mirroring `odem.os.packages`) and installs via `default_release: trixie-backports` (`hyprland_packages`). Fedora 45 shipped only `hyprland-protocols` + the hypr* libs from main (verified on this host) — the compositor left the official repos. First live testvm run caught the COPR pick wrong: the official wiki's recommended `solopasha/hyprland` no longer builds fedora-45 (rawhide-only — `dnf copr enable` fails with "Chroot not found"); switched the default `hyprland_copr` to `nikromen/hyprland` (active, ecosystem-only — hyprland + `xdg-desktop-portal-hyprland` + the aquamarine/hypr* libs F45 main lacks), verified building fedora-45-x86_64. Per-user starter config (originally a static `hyprland.conf`; now the Lua template below), deployed to `~/.config/hypr` behind `user_roles.desktop_hyprland` + `hyprland_enable_config`. Container-safety toggles `hyprland_enable_{backports,copr}` (molecule sets both false; the config deploy stays). Dual-platform molecule scenario. odem.desktop 0.5.3 → 0.5.4.

- **`odem.desktop.hyprland` — Lua starter config, keyboard vars, waybar, playbook integration (2026-11-28)** — live hive (dsktest) testing showed the shipped `hyprland.conf` starter was never effective: (a) Hyprland 0.57 loads the Lua config (`~/.config/hypr/hyprland.lua`, which it autogenerates on first login when no config exists) and does not read the legacy conf file; (b) the role was wired into no playbook (it only reached dsktest via `testing.yml`); (c) no user was opted into `user_roles.desktop_hyprland`, so nothing was ever deployed — the first login produced the autogenerated us-layout example (English keyboard, no bar). The starter is now a template, `templates/hyprland.lua.j2`, with `hyprland_kb_{layout,variant,options}` vars (defaults `us`/empty): Hyprland does NOT inherit the system X11 keyboard from `odem.os.settings`, so dsktest mirrors its `localectl` values (`de`/`nodeadkeys`/`compose:menu`) in `host_vars/dsktest.yml`. A session bar ships with the role: `hyprland_packages_bar: [waybar]`, installed on Debian from main via a separate task (the backports `default_release` pin cannot resolve a main-repo package) and on Fedora through the same dnf CLI task, then autostarted by the starter config; the distro default waybar config (`/etc/xdg/waybar`) provides workspaces/clock/tray. Both package installs are now gated on their repo toggles (`hyprland_enable_backports`/`hyprland_enable_copr`) — without the repo there is no package source, and the molecule scenarios (which set both false) converge on the config deploy alone. `odem.desktop.hyprland` added to `playbooks/desktop_minimal.yml` + `playbooks/desktop_full.yml` (after qtile); `user_roles_default` in the srv inventory opts jb in; molecule verify asserts `hyprland.lua`. odem.desktop 0.5.5.

- **kanata service disabled on hive (2026-11-28)** — during Hyprland testing the dock USB tree (Lenovo USB-C Dock Gen2) reset in bursts and fresh logins froze keyboard and mouse until the dock cable was replugged; kanata (exclusive `EVIOCGRAB`s on all keyboard event nodes) was the first suspect, so `kanata.service` was stopped + disabled (user and global enablement removed). Later sessions reproduced the freeze with kanata fully off — kanata is exonerated for the *login* freeze; the real cause is the Hyprland startup-enumeration issue below. kanata stays disabled on hive by user decision; any `desktop_full` run re-enables it via `odem.desktop.kanata` (`kanata_enable_service: true` default) — set the toggle false in host_vars to keep it off.
- **kanata re-enable breaks the in-session USB re-probe (2026-12-19)** — a role run had re-enabled the unit (in **global** scope: `/etc/systemd/user/default.target.wants/` — plain `systemctl --user disable` cannot undo that, needs `systemctl --global disable`). With kanata in the chain (K95 → kanata EVIOCGRAB → uinput → Hyprland), a bar-click `hyprland-usb-rescan` tore the keyboard input down: kanata's log shows a ~5s re-attach window ("Failed to ungrab device: No such device") during which Hyprland races it for the fresh event nodes — in-session typing died after ~2 chars, while a TTY run + VT switch back healed it (VT re-entry re-opens input devices in Hyprland). The kernel cycle itself is clean (disconnect → re-auth → devices back within 6s, journal-verified) — the failure is purely the userland grab race. kanata stopped + `--global disable`d, `kanata_enable_service: false` pinned in both inventories' host_vars for this host.

- **`odem.desktop.hyprland` — USB input rescue at login (2026-11-28)** — live hive (dsktest, Lenovo USB-C Dock Gen2) debugging: every fresh Hyprland login started with keyboard AND mouse dead until the dock's USB-C cable was replugged — 100% reproducible, with kanata off, without waybar, on the packaged example config, with USB runtime-PM pinned `on` and the GPU power level pinned (all exonerated). Kernel/udev logs show no disconnect at login: Hyprland's startup libinput enumeration never opens the dock's late-settling input devices, and the replug uevents are what make its udev monitor add them. Driver-level unbind/bind proved NOT equivalent (mid-session test: the running compositor only re-added 1 of 9 devices) — the helper deauthorizes/reauthorizes instead (`echo 0/1 > .../authorized`, a true `usb_disconnect`). The role ships: root helper `hyprland-usb-rescan` (authorize cycle over `hyprland_input_rescan_usb_ids` vendor:product pairs — dsktest sets the dock's upstream USB2 hub `17ef:a392`), a sudoers drop-in `/etc/sudoers.d/99-odem-hyprland-rescan` granting passwordless runs to users opted into `user_roles.desktop_hyprland`, and a starter-config autostart calling `sudo -n` the helper ~5s into every session. Gate `hyprland_enable_input_rescan` (default true); inert while the id list is empty. Side finding: hive's RTC keeps local time (`timedatectl` → "RTC in local TZ: yes") — the clock steps ±1h at every NTP correction, mangling journal timestamps; fix separately via `timedatectl set-local-rtc 0`. odem.desktop 0.5.6.

- **`odem.desktop.hyprland` — keybind parity with the qtile config (2026-11-28)** — the starter template now carries the mps qtile bind set (verified against the live 0.57 parser with `Hyprland --config <file> --verify-config`): SUPER+hjkl/arrows focus, SUPER+SHIFT move (`hyprctl dispatch movewindow`), SUPER+CTRL resize (`resizeactive`, 50px), SUPER y/x/w fullscreen/float/close, SUPER+SHIFT+Return togglesplit, workspaces 1-10 + ALT+arrows prev/next, scratchpad on SUPER+S (`special:magic`), SUPER+CTRL+R/Q reload/exit (exit deliberately NOT on SUPER+M — qtile uses that for maximize), rofi launchers (SUPER+Space launcher, SUPER+D run, ALT+Space ssh, ALT+Tab window, SUPER+CTRL+Space tmux sessionizer), SUPER+CTRL+Delete powermenu, ALT+F1..F7 app spawns with `spawn_once` parity (pgrep guard) + workspace switch, bare F4-F9 dropdown cmds as plain spawns, SUPER+Print screenshot (grim — added to `hyprland_packages_bar`, now the "session extras" list with waybar), mouse drag/resize binds, and the media keys (wpctl/brightnessctl/playerctl). X11-only qtile binds (xset rate, autorandr, display_switcher, randomize wallpaper, layout cycling) are not ported. odem.desktop 0.5.7.

- **`odem.desktop.hyprland` — dispatcher syntax, qtile group semantics, scratchpad dropdowns (2026-12-04)** — live hive (dsktest, 2 monitors) testing showed the keybind-parity template's binds were dead at keypress while registering fine: on 0.57 `hyprctl dispatch <args>` splices its argument into a Lua chunk (`return hl.dispatch(<args>)`), so classic dispatcher syntax (`movewindow l`, `resizeactive -50 0`, `workspace 3`) is a **Lua parse error** — every bind shelling out to hyprctl did nothing. All binds now pass `hl.dsp.*` dispatcher objects directly: move → `window.move({direction})`, resize → `window.resize({x,y,relative=true})`, view switch → `focus({workspace, on_current_monitor=true})`. Group semantics fixed to qtile's: workspaces are NOT pinned to monitors (qtile groups are global); SUPER+N pulls desktop N to the CURRENT monitor (`on_current_monitor` = `group.toscreen()`), ALT+arrows cycle the same way, `persistent` keeps 1+2 alive when empty. Window rules: class regexes must be **anchored full-match** — `(?i)(spotify|pavucontrol)` never matched `org.pulseaudio.pavucontrol`; all are `(?i).*….*` now; apps land on their qtile-parity group (groups.py mapping: 2 thunar, 3 firefox/brave, 4 qemu, 5 gnome-system-monitor, 6 lm studio, 7 mail/voip, 8 games, 9 spotify/pavu) with `silent`. ALT+F1-3/F7: view switch FIRST, then spawn (windows map on the new view), `pgrep -x` comm-exact guards — `pgrep -f` **self-matches** the wrapper shell cmdline (`sh -c '… || brave-browser'` matches "brave"), so the spawn branch never fired; F1 guards on the picker's own comm `rofi` (script comm is `bash`, useless). Scratchpad parity (qtile `ScratchPad`/`DropDown`): SUPER+F4-F7 toggle per-app special workspaces (`special:pavu|term|calc|htop`, `float=true`), only the first press spawns — a `dropdown()` helper scans `hl.get_windows()` (sees hidden special-ws residents). kitty dropdowns need `kitty --class mps-drop-{term,htop}`: window-rule **title** matching races kitty's `initialTitle` (title settles to `~` after map — rule never fired, needle never matched), `--class` sets a stable Wayland app-id instead. Bare F-keys freed for TUIs (qtile bound them bare only in gaming mode; mc/htop claim them). Removed: SUPER+SHIFT+Return togglesplit (duplicate), SUPER+Q bare kitty (SUPER+Return already launches), ALT+F4-F6 (lmstudio/lutris/steam) and F8/F9 ssh-chat binds (host-specific). Template verified by ansible template-module render diff against the live-verified deployed config. odem.desktop 0.5.8.

- **`odem.desktop.hyprland` — dropdown row, screenshot bind, essentials packages (2026-12-04, session 2)** — the dropdown toggles moved to **SUPER+F1-F4** (pavucontrol, kitty bash, galculator, kitty htop) — with modifiers on the row, bare F-keys stay free for TUIs — and grew into a monitoring row: **SUPER+F5** disk (`watch -t -n 1 iostat -x` — the `-t` matters: bare `iostat -x 1` appends a new block per second and scrolls away), **SUPER+F6** net (`sudo -n iftop` — pcap needs CAP_NET_RAW; the passwordless grant is user-managed via the mps sudo macros `user_sudo_macros`, `/usr/sbin/iftop` in the ADMIN_* profile, NOT a role file), **SUPER+F7** syslog (`journalctl -f -n 50`), **SUPER+F8** dmesg (`journalctl -k -f -n 50`), **SUPER+F9** full journal (`journalctl -f -n 50 --no-hostname`). Journal instead of literal tail/dmesg: `/var/log/messages` is 0600 root-only and `kernel.dmesg_restrict=1` blocks bare `dmesg`, but the journal is user-readable and covers both. New tools in `hyprland_packages_bar` (both families): sysstat, iftop. Screenshot bind rebuilt from the broken plain `grim` (writes to stdout — exec_cmd discards it; nothing was ever saved): now `rofi -dmenu` prompts for a filename first (empty = timestamp, Esc = cancel), then `slurp` selects (drag = region, click = whole monitor), `grim -g` captures into `~/Pictures/Screenshots/<name>.png`; `tr` sanitizes slashes. Two quoting traps live-verified: `$(slurp)` MUST be double-quoted (exec_cmd wraps in `sh -c`; single quotes pass the literal string → `invalid geometry`), and `essentials` got slurp+grim **RedHat-only** (`essentials_packages_base_redhat`) per user call — the Debian list stays as-is. All verified live on hive: every dropdown's spawn/toggle/no-respawn cycle, screenshot round-trip, render-diff template↔deployed byte-parity. odem.desktop 0.5.8.

- **`odem.desktop.trayhub` — gdbrpc dependency install (2026-12-04)** — the trayhub repo ships `user_plugins/gdbrpc_dashboard.py` (committed with the app), and clicking the tray crashed the dashboard with `ModuleNotFoundError: No module named 'gdbrpc'`: the plugin's `_load_session_module()` reads `~/.config/gdbrpc/.env` and `site.addsitedir()`s `GDBRPC_SITE_PACKAGES` (the venv of a gdbrpc checkout — `addsitedir`, not `sys.path.insert`, because the editable install's `.pth` must be processed) — with gdbrpc never installed on the host there is no `.env`, and the import dies. The role now carries the dependency behind `trayhub_enable_gdbrpc` (default true): clone `some-random-tools/gdbrpc` to `/srv/repo/github/some-random-tools/gdbrpc` (different org — the dir is created beside the mps tree; no ecosystem global for it), run its `install.sh` per opted-in user (venv + editable pip install + `gdbrpc install` writing `~/.config/gdbrpc/{.env,bootstrap.py,plugins}` and one idempotent `~/.gdbinit` source line), AND deploy the plugin: the repo installer seeds only `example_status.py` into `~/.config/mps-trayhub/plugins/`, so the role copies `gdbrpc_dashboard.py` there itself (`remote_src`, from the trayhub clone's `user_plugins/`) — without that task the installed instance has no gdbrpc view at all (dev-mode `run.sh` works because it loads the repo dir). Gotchas seen live: a repo moved after `install.sh` leaves a stale `.venv` whose shebangs point at the old path (`bad interpreter`) — delete `.venv` and re-run; the plugin file imports `tray_hub.plugins.base`, which only resolves inside the app context (the launcher cds to `~/.local/share/mps-trayhub` — the script dir is what puts `tray_hub` on `sys.path`); and `install.sh` had an unquoted heredoc delimiter that aborted the whole install under `set -u` on missing `XDG_DATA_HOME` (fixed in the mps-desktop-trayhub repo — needs commit+push). Molecule converge sets the toggle false (venv+pip not container-safe). Verified on hive: exact loader replication imports `gdbrpc.session` from the /srv venv, deployed plugin `create_view()` builds the Dashboard widget offscreen in the installed-instance context. odem.desktop 0.5.8.

- **`odem.desktop.hyprland` — waybar session bar config + mps theme (2026-12-04, session 3)** — the bar until now ran on the distro default config (/etc/xdg/waybar) as a placeholder. New `hyprland_enable_bar_config`-gated per-user deploy (same gate set as the starter config) ships `~/.config/waybar/{config.jsonc,style.css}`: workspaces 1-10 always visible + click-to-switch (`hyprland_bar_workspaces`; 11px buttons — the user found the 13px base too large; NO window-title module — dropped per user preference; buttons show GLYPHS not numbers — `hyprland_bar_workspace_icons`, Nerd Font icons per purpose with a `default` fallback, plus `hyprland_bar_workspaces_tooltips` giving each workspace's purpose on hover: terminal/files/browser/tasks/sysmon/long-lived tasks/comms/games/audio/nirvana — the last five are the user's own names), launcher icon row (`hyprland_bar_icon_size` 24px in a 34px bar, `hyprland_bar_height` — 16px icons in a 30px bar read too small, 24px in 30px overflowed; 34/24 is the user-approved fit), and a `hyprland_enable_bar_hardware`-gated stats block on the right: CPU/RAM %, CPU temperature, NIC up/down throughput, DISK usage (`hyprland_bar_disk_paths` — a LIST, the singular "path" form is deprecated and warns on every start; `hyprland_bar_disk_format`), volume (`hyprland_bar_enable_audio`, default on — PipeWire/pulse, Nerd Font volume glyph, scroll changes, click mutes), battery (`hyprland_bar_enable_battery`, default OFF — desktop hosts; laptops enable via host_vars), and failed systemd units (`hyprland_bar_enable_failed_units`, default on and meant to stay on — the module renders NOTHING while all units are healthy, appearing only when a unit breaks; zero-cost health indicator for an admin host), then tray, qtile-parity clock format. All hardware labels render in the workspace accent blue `hyprland_bar_color_accent` and flip to the light-blue hover color on hover, same as the workspace glyphs. `hyprland_bar_network_min_width` 175px pins the network widget — variable-length bandwidth strings ("0 B/s" to "10.24Gb/s") were shifting the tray/clock back and forth on every update, pixel-verified stable after the fix. `hyprland_bar_position` puts it at the BOTTOM by default (user preference). The bar is TRANSPARENT end to end (user-approved stepwise): `hyprland_bar_color_bg: transparent` (A/B-tested frosted 50% vs full), PLAIN text with NO glow (a white text-shadow legibility crutch was live-tested and explicitly rejected — invisible around white text, a dirty halo around blue; the workspace widget's clean blue is the readability benchmark), NO accent border (`hyprland_bar_enable_border: false`; the 2px strip was an opaque-design holdover, user-rejected), NO clock pill — the clock renders as plain bold text in the same accent blue as every other widget (`hyprland_bar_color_accent`; first white, then the user unified it on the workspace blue) — and NO workspace pills: the buttons are bare glyphs on the wallpaper; BOTH the active workspace and the hovered one read as the LIGHT-BLUE glyph `#64a0ff` (`hyprland_bar_color_workspace_active` — the only state marker left after the pill experiments, light blue at 0.25/0.45, then 0.12/0.25, then 0.06/0.12, all removed by the user). Killing the last hover remnant took three attempts with a real GTK3 lesson: the system theme (Adwaita) paints `button:hover` effects — a KNOWN waybar issue, referenced in the distro's own /etc/xdg/waybar/style.css — and `border: none` on the base rule does not cover the pseudo-class; the first two resets failed SILENTLY because they used the CSS shorthand `background: transparent`, which GTK3 drops without complaint — the working reset pins every channel with individual GTK3-valid properties (`background-color`, `background-image`, `border`, `box-shadow`, `text-shadow`, all none/transparent), with the light-blue glyph color as a separate second `:hover` rule so the reset cannot be mistaken for the whole styling. The ONE pill that survives: the app-launcher hover (`hyprland_bar_color_launcher_hover`, `rgba(100,160,255,0.25)`), plus the urgent-workspace and temperature-critical alarm surfaces (`hyprland_bar_color_urgent` / `hyprland_bar_color_active` #e25f3e at 80°C+). Hover decision trail from live-testing every candidate: a background tint in the palette blue was invisible on the transparent bar over dark wallpaper, a solid orange pill worked but was too loud, a padding inflate (box grows, neighbors nudge) worked but was removed again, and true icon scaling is NOT achievable in waybar — `-gtk-icon-transform` is a no-op on the modules' pixbufs (proven live at scale(0.2): zero pixel change), and custom-module CSS `background-image` icons render fine but `:hover { background-size }` never reflows the bar (dead end, reverted). The temperature module reads a hwmon file (`hyprland_bar_temperature_hwmon`) and the network module watches one interface (`hyprland_bar_network_interface`) — both HOST-SPECIFIC (hive: AMD k10temp at hwmon3, no /sys/class/thermal zones at all, NIC enp6s0; defaults carry the hive-verified values, other hosts override in host_vars). Launcher icons are REAL app logos via waybar's `image#<name>` modules (`hyprland_bar_launchers`: name/icon-path/command) — qtile `widget.Image` parity, the same system hicolor icons the Debian bar used; a first draft used Nerd Font glyphs in `custom/` modules and the user rejected the look. Waybar gotchas hit live: the image module's instance separator is `#`, NOT `/` — `image/brave` logs `Unknown module` and silently drops the module (the man page examples show `image#name`); for STYLING, the instance id is a GTK class — `#image\#brave` in css matches NOTHING (the man page's "escape the #" advice is wrong for waybar 0.16; the working selector is `#image.brave`, proven by a magenta pixel test); the persistent-workspaces COUNT shorthand (`"*": 10`) auto-names buttons from the NEXT FREE Hyprland workspace id — on a session holding 1-9 it rendered 11-20, so the default lists explicit ids 1-10. Icon paths verified on Fedora 45; Debian hosts override per launcher (firefox-esr.png, gedit accessories-text-editor.png). A leading `~/` in a launcher command expands to the user's home at deploy time. Live-verified on hive (waybar 0.16, both outputs, pixel-checked). odem.desktop 0.5.9.

- **`odem.desktop.hyprland` — waybar hardware fold, overlays, updates widget (2026-12-05, session 4)** — the session bar's hardware readouts became a **collapsible block**: waybar native modules cannot hide on demand, so every hardware widget is now a custom module fed by a per-user script (`~/.local/bin/waybar-{expand,toggle,cpu,mem,disk,temp,net,overlay-toggle}`, deployed by the role from `templates/waybar-*.sh.j2`, mode 0700) that prints nothing while the fold flag `~/.cache/waybar/expand` is absent; the "HW" chevron widget (`custom/expand`) flips the flag and `pkill -42..47 -x waybar` (SIGRTMIN+8..13, one signal per module) for an instant refresh — poll intervals alone lagged up to 30s on the disk widget. Glyph readouts (user-picked after live comparison): tachometer `\uF0E4` CPU, bars `\uF0C9` RAM, drive `\uF0A0` DISK, thermometer `\uF2C9` temp; net shows live rx/tx (numfmt). New `hyprland_bar_enable_updates` widget counts pending dnf updates hourly (hidden at zero; click opens a terminal running `sudo dnf update` — in-terminal password prompt, no polkit agent in the session; Debian hosts override `hyprland_bar_updates_{command,click_command}`). Widget clicks open floating monitor overlays — CPU→htop, DISK→`watch -t -n 1 iostat -x`, NET→`sudo -n iftop` — via the shared `waybar-overlay-toggle` script + new window rule (`mps-bar-(htop|disk|net)`, size `hyprland_bar_overlay_size` 2380×1000 — iostat's extended table needs the width; pavucontrol's dropdown grew to `hyprland_bar_pavu_size` 1800×1200). The overlays are plain floating windows, NOT the SUPER+F-row scratchpads: this Hyprland build silently no-ops socket-dispatched special-workspace toggles (probed exhaustively: `hl.dsp.workspace.toggle_special`, deferred `hl.timer` callbacks, `hl.dsp.event`, `send_shortcut` — all "ok", zero effect; also beware the doubled-name zombie `special:special:htop` a prefixed call leaves behind, which then eats every subsequent toggle). Two waybar gotchas pinned in CSS comments: custom modules sit in an unnamed GtkBox button wrapper (theme hover must be pinned off, same as workspaces), and **waybar 0.16.0 sets :hover on that parent box, not the module label** (upstream #5459/#5460) — `#custom-x:hover` matches nothing, the working selector is `box:hover > #custom-x` (native modules unaffected). Removed with the native modules: `hyprland_bar_disk_format`, `hyprland_bar_network_min_width`, `hyprland_bar_color_active`. odem.desktop 0.6.0.

- **`odem.desktop.hyprland` — per-workspace wallpapers via swww (2026-12-05, session 5)** — qtile wallpaper parity for the Hyprland session: `hyprland_enable_wallpapers` (default true) ships a per-user python listener (`templates/hyprland-wallpaper.py.j2` → `~/.local/bin/hyprland-wallpaper`) that watches Hyprland's socket2 event stream (`workspace`/`activeworkspace` events) and applies the active workspace's image with `swww img -o <monitor>`; the starter config's `hyprland.start` handler autostarts `swww-daemon` + the listener. Map = `hyprland_wallpapers` (workspace id → filename in `hyprland_wallpapers_dir`, default `/usr/share/images/desktop/wallpaper`) with `hyprland_wallpaper_default` as fallback. The daemon is **built from source per user**: Fedora 45 packages no swww anywhere (main: no; agonie/swww COPR: fedora-43 chroot only; archdron/hyprland: F45 chroot publishes nothing) and upstream ships no crates.io crate or binaries — `cargo install --git LGFae/swww --locked swww swww-daemon` per opted-in user (`creates: ~/.cargo/bin/swww-daemon`), build deps via `hyprland_wallpapers_build_deps_{fedora,debian}` (cargo + lz4/wayland headers, dnf CLI on RedHat). Build gotcha pinned in the role: Fedora 45's wayland.xml 1.26 carries `frozen`/`deprecated-since`/`encoding` attributes that swww's pinned `waybackend-scanner` 0.7.x PANICS on ("unrecognized attribute in interface") — the build task first strips them into `~/.cache/swww-build-shim/wayland.xml` + a `wayland-client.pc` (`pkgdatadir` → shim) prepended via `PKG_CONFIG_PATH`; no system file touched, workaround lives entirely in the build. Listener detail: it repaints EVERY monitor's active workspace on every switch event (`hyprctl monitors -j`) — `hyprctl activeworkspace` alone only sees the globally focused workspace, so switches on a non-focused monitor would otherwise go unpainted (caught live: a socket-dispatched switch left DP-1 showing the old image). Also this session: `force_default_wallpaper` — the hyprland package ships three default walls (`/usr/share/hypr/wall{0,1,2}.png`, one the anime mascot) and draws them per monitor at random when no daemon covers the outputs; swww now does. odem.desktop 0.6.0.

- **`odem.desktop.hyprland` — wallpaper set finalized, fade, lighter bar fonts, kb repeat (2026-12-05, session 6)** — three live-tuned follow-ups to the wallpaper feature: (a) the map's default set is now a **curated dark collection**, not the qtile 1:1 mirror — ws1 keeps the qtile wormhole, ws2-10 carry picks from the user's wallpaper repo (`~/repo/github/wallpapers`), selected by ranking all 1075 wide images with an ffmpeg `signalstats` luma scan and reviewing contact sheets live: ws2 jellyfish · ws3 red-triangle · ws4 night-sky · ws5 void · ws6 dark-ocean · ws7 citynight · ws8 neon-grid · ws9 fractal-bulb · ws10 scifi-hallway; the image FILES ship with the `odem.desktop.essentials` role (`files/dotfiles/wallpaper` + `essentials_wallpapers_list`, deployed to `/usr/share/images/desktop/wallpaper` — commit 50c7f83); the hyprland role maps filenames only. (b) new `hyprland_wallpaper_transition_{type,duration}` vars (default `fade`/`0.75`) wired into the listener's `swww img` call — the fade was tuned live through instant → 80ms → 160ms → 320ms → 1s bezier → **0.75s** (the `fade` type takes an exact `--transition-duration`, unlike `simple`'s step arithmetic; default bezier `.54,0,.34,.99` gives the ease-in-out). (c) the bar's font colors were lightened twice at the user's call: `hyprland_bar_color_fg` `#263078`→`#5A6BC4`, `hyprland_bar_color_accent` `#364098`→`#7B8FDD`, `hyprland_bar_color_workspace_active` (also the hover color) `#64a0ff`→`#A8C2FF`. Also this session: `hyprland_kb_repeat_{rate,delay}` (50/250) — the Wayland replacement for the X11 `xset r rate 250 50` shortcut, set in the starter config's input block (Hyprland defaults are a laggy 25/600). odem.desktop 0.6.0.

- **`odem.desktop.hyprland` — display-mode picker, steam launcher, nm-applet, net-rate fix (2026-12-05, session 7)** — (a) new `hyprland_bar_enable_display` bar widget (TV glyph, right of the temperature readout): click opens the rofi two-step display menu (`templates/waybar-display-menu.sh.j2` → `~/.local/bin/waybar-display-menu`, mps launcher theme) — monitor list, then the chosen monitor's EDID modes, applied with a socket-dispatched `hl.monitor({output, mode, position = "auto", scale})` call preserving the current scale. **Live-proven gotcha: `hyprctl output <name> mode ...` is a silent no-op in this Hyprland build** (returns ok, changes nothing — the same socket no-op class as the special-workspace toggles), while the Lua-object form works; `wlr-randr` (wlr-output-management protocol) ALSO writes fine — verified live, then wdisplays/wlr-randr/kanshi were installed, tested and removed again per user decision (the rofi menu covers the need; changes stay runtime-only, restart snaps back to the config's `mode = "preferred"`). jq joins `hyprland_packages_bar` for the menu's `hyprctl -j` parsing. (b) Steam joins `hyprland_bar_launchers` (8th icon, 256px Valve logo). (c) `nm-applet` autostarts from the `hyprland.start` handler — the PACKAGE already ships via odem.desktop.essentials; the applet registers its tray item via the **ayatana appindicator path** (`org/ayatana/NotificationItem/nm_applet`), which waybar's SNI host renders fine. (d) The net widget's rate math was wrong since birth: byte deltas divided by MILLISECONDS and labeled B/s — every value 1000x too small (11MB/s showed as "11KB"); fixed to `delta * 1000 / dt_ms` in both the live script and `templates/waybar-net.sh.j2`, verified against `/sys/class/net/.../statistics` ground truth. odem.desktop 0.6.0.

- **New role `odem.services.umi` + repo move `unattend-my-iso` → `mps-services-umi` (2026-12-05, session 8)** — the UMI Tools (`unattend_my_iso`, a Python CLI turning stock distro ISOs into fully unattended installs: preseed/kickstart/cloud-init answer files, initramfs + squashfs patching, xorriso repack, QEMU/KVM boot with bridges/NICs/firewall + dnsmasq) moved from `odem/unattend-my-iso` into the my-perfect-system org as `mps-services-umi` (the old repo stays available for a transition period — NOT deleted). New installer set following the mps-services-docker pattern: `bootstrap.sh` (curl one-liner → clone/pull `${MPS_REPO_DIR}/mps-services-umi` → `install.sh`) plus `install-debian.sh` (python3+venv/pip, qemu-kvm, xorriso, mkisofs, cpio, squashfs-tools, isolinux, ovmf, swtpm, wimtools, dnsmasq) and `install-fedora.sh` (genisoimage instead of mkisofs, syslinux, edk2-ovmf, wimlib instead of wimtools — names verified via dnf repoquery on F45). `install.sh` creates a **per-user venv** (`~/.venvs/umi` via `MPS_UMI_VENV_DIR`, resolved through `SUDO_USER`/getent when elevated) with `requirements.txt` deps (incl. the `randmac` CLI that `generator_qemu.py` shells out to — a PyPI package, NOT an apt package as the old Makefile implied) + editable install → `unattend_my_iso` console script; toggles `MPS_UMI_ENABLE_PACKAGES` / `MPS_UMI_ENABLE_VENV` mirror the role. Legacy `setup.py`/`setup.cfg` dropped; versions aligned to `0.1.0` (`pyproject.toml` + `const.py` `APP_VERSION` — the Makefile's was cosmetic). New role `odem.services.umi` (odem-services 0.4.4) mirrors the docker role: lazy identity guard → repo clone/pull (`2775`, admin group) → stat-gated installer run (`umi_force_install`, env-var passthrough of both toggles) → debug msg with the venv bin path; molecule scenario with `umi_enable_packages: false` in the container converge (the qemu/xorriso/ovmf stack is too heavy for a smoke test), verify asserts repo clone + console script + `-h` responds. Wired commented into `playbooks/services.yml`; `odem_services.yml` dumps in both inventories extended; `scripts/git.bash` REPOS + this file's tables updated.

- **`odem.services.umi` — become/fact-gather venv-path fix (2026-12-05, session 8 follow-up)** — the first live run on testvm failed with `Permission denied: '/root/.venvs/umi'`: `services.yml` carries play-level `become: true`, so facts gather as **root** and the role's `umi_venv_dir: "{{ ansible_user_dir }}/.venvs/umi"` default resolved to `/root` — install.sh then ran `sudo -u jb python3 -m venv /root/...`, which jb cannot write. Fix: `ansible_user_dir` is **never** templated into a venv path under become (it is the become-user's home, not the login user's). `install.sh` is now the single source of truth — it resolves the venv per-user via `SUDO_USER` → `getent` home → `~/.venvs/umi`; the role's `umi_venv_dir` defaults to **empty** (= let the installer resolve; an absolute path overrides and flows through `MPS_UMI_VENV_DIR`), the role's installed-check mirrors that resolution with a shell task (`SUDO_USER`/`id -un` → `getent`), and the molecule verify resolves it the same way. `umi_venv_bin` dropped. Same trap class as the docker role's data-root tasks (which use the identity-guard `user_default_*` globals, not `ansible_user_dir`). odem-services 0.4.4.
- **`odem.desktop.trayhub` — WM-agnostic autostart via systemd user unit (2026-12-17)** — mps-trayhub was installed but never started: nothing processed the XDG `~/.config/autostart` entry (F45 ships no `xdg-desktop-autostart-generator` units), and the only session-start hook was the Hyprland starter config exec (`hyprland_enable_trayhub`, 2026-12-13). Now the **repo installer deploys a systemd user unit** (`~/.config/systemd/user/mps-trayhub.service`, `WantedBy=graphical-session.target`, `PartOf=` so it dies with the session; `enable --now` best-effort inside install.sh — standalone installs start it too when a session bus exists). `odem.desktop.trayhub` gains `tasks/autostart.yml` behind `trayhub_enable_autostart` (default true): per opted-in user, `ansible.builtin.systemd` `scope: user` `enable --now` via `become_user` + `XDG_RUNTIME_DIR`/`DBUS_SESSION_BUS_ADDRESS` from `id -u` — the app starts **immediately on the role run** and with **every graphical session regardless of the WM**. Hyprland activates `graphical-session.target` natively (verified live: target active, `WAYLAND_DISPLAY`/`DISPLAY` imported into the user manager); the mps qtile `qtile-autostart-start.bash` now `systemctl --user import-environment DISPLAY XAUTHORITY` + `start graphical-session.target` so X sessions pull the same units. `hyprland_enable_trayhub` and the starter-config Lua exec were **removed** (superseded — a second spawn would double the tray instance); the hyprland molecule verify assertion on the Lua exec went with it. Container scenarios set `trayhub_enable_autostart: false` (no user session manager without a login); trayhub verify now asserts the unit file. odem.desktop 0.6.2.

- **`odem.desktop.hyprland` — German keyboard defaults; inventory clobber root cause (2026-12-17)** — a live hive session came up US-layout without the trayhub autostart, and the deployed `~/.config/hypr/hyprland.lua` (mtime that day) matched a render with pure role defaults — because the playbook run went through the **home inventory in local mode** (`inventory_local.ini`), whose `user_roles_default` lacked `desktop_trayhub` and whose `host_vars/testvm.yml` carries no `hyprland_kb_*`: an in-place home run on hive clobbers hive's correct srv-rendered config. Fixes: (a) `hyprland_kb_{layout,variant,options}` defaults flipped to the fleet's localectl mirror — `de`/`nodeadkeys`/`compose:menu` — so every inventory renders German unless overridden; (b) home `user_roles_default` gained `desktop_trayhub: true` (parity with srv); (c) both inventories' `odem_desktop.yml` commented dumps refreshed (kb defaults, removed trayhub toggle, `trayhub_enable_{gdbrpc,autostart}`). Diagnostics that pinned it: offline `ansible -m template` render with role defaults + resolved entity vs the deployed file (`diff` = exactly the missing lines), and the identity guard run standalone showing `desktop_trayhub: true` under srv vars. Live-verified on hive: unit enabled+started (PID via `systemctl --user status`), config re-rendered byte-identical to the template output, `hyprctl reload`, `hyprctl getoption input:kb_layout` → `de`.

- **New repo `mps-development-gdb` + new role `odem.development.gdb` (2026-12-17)** — the `odem/heap-tools` repo (jb's own gdb heap-debugging & RE toolkit, 2 commits of history, no issues) moved into the my-perfect-system org as `mps-development-gdb` (gh repo created, local dir moved, origin repointed, history pushed) and gained the standard mps installer set: `bootstrap.sh` (curl entry, umi pattern) + top-level `install.sh` (distro detect → `install-{debian,fedora}.sh` packages + the per-feature installers, `MPS_GDB_ENABLE_{PACKAGES,PLUGINS,HEAPVIEW,STACKVIEW,TESTPROGRAMS}` toggles) + per-family package scripts (`gdb git python3 [venv] pip gcc [libc6-dbg|glibc-debuginfo] python3-six tmux`). Core rework — **plugins clone to the COMMON REPO LOCATION** (`$MPS_GDB_REPO_BASE`, default `/srv/repo/github/<org>/<repo>` — longld/peda, scwuaptx/Pwngdb, hugsy/gef, pwndbg/pwndbg; root-owned, sudo clone/pull), and the `~/.gdbinit` multiplexer sources those ABSOLUTE shared paths (not `~/peda`); the per-user parts stay per-user (`~/heapview`, `~/stackview`, `~/.gdbinit` marker blocks); the six fix now resolves the system `six.py` via `import six` (distro-agnostic) and the angelheap patch reads its path from `PWNDB_DIR`; new guarded `# >>> gdbrpc >>>` block sources `~/.config/gdbrpc/bootstrap.py` ONLY when gdbrpc is installed. The role (`odem.development.gdb`, odem.development 0.3.7) mirrors trayhub/umi: lazy identity guard → `install.yml` (per-family packages via dnf CLI on RedHat; kit + plugin + gdbrpc clones as root with 2775 `admin` perms so the per-user kit patches/six-fix writes work; **the role builds the shared pwndbg `.venv` itself** — plain `python -m venv` + `pip install uv` + the two `uv sync` calls `setup.sh` performs, because pwndbg's own `setup.sh` runs a full `dnf update`+devel stack a playbook must never trigger) → `configure.yml` (kit `install.sh` per opted-in user with `MPS_GDB_ENABLE_PACKAGES=0` — the ROLE owns system packages; a `sudo` inside `sudo -u` would prompt; other toggles passed straight through — plus gdbrpc `install.sh` per opted-in user behind `gdb_enable_gdbrpc`). Wired ACTIVE into `playbooks/testing.yml`; home `user_roles_default` opts jb in (`development_gdb: true`); both inventories' `odem_development.yml` dumps carry the gdb block; `scripts/git.bash` REPOS += `mps-development-gdb`. Dual-platform molecule scenario (all toggles off — converge = kit repo clone + all-off passthrough only). Live-verified on hive (Fedora 45, gdb 18.1/py3.15/glibc 2.44): kit `install.sh` end-to-end with a fake HOME + `/tmp` plugin staging (files, gdbinit blocks, testprograms build+run PASS; the full gdb-plugins self-verification is the user's own run — the sandbox blocks `sudo`, so `/etc` alias deploys and root-owned clone targets no-op'ed), and pwndbg `uv sync` builds clean on Python 3.15. Repo docs (AGENTS.md/README) reworked for the new identity; full `make`/`install.sh` validation on both families stays with the user. **Follow-up (first live testvm run)**: the gdbrpc installer task failed with `error: Cannot update time stamp of directory 'src/gdbrpc.egg-info'` — gdbrpc's `install.sh` runs `pip install -e .` inside its SHARED root-owned checkout, so whichever user ran it first owns the venv/egg-info and every later per-user run hits EPERM (testvm had a leftover root-owned `.venv` + egg-info from a manual root run). Fixed both sides: gdbrpc upstream (some-random-tools/gdbrpc, pushed as `36a2995`) skips the editable install when `.venv/bin/gdbrpc` already exists (`--update` as the venv owner refreshes), and the ROLE now builds the shared gdbrpc `.venv` as root in `install.yml` (`gdb_gdbrpc_venv_python`, `creates:`-guarded) so the per-user `install.sh` only ever writes `~/.config/gdbrpc/*`. Same ownership discipline as the pwndbg venv.

  **Follow-up 2 (same day)**: the same testvm/hive run exposed two more kit bugs. (a) The kit's top-level `install.sh` masked a FAILING feature installer as "skipped" — `[[ toggle = 1 ]] && bash feature || echo skipped` under `set -e` lets a rc!=0 feature install die silently while the overall run stays green, so the first per-user run wired heapview/stackview/gdbrpc but no `# >>> gdb-plugins >>>` block at all (`.gdbinit` sources only view+gdbrpc lines). All four feature runs are explicit if/else blocks now — a feature's rc!=0 fails the whole kit run. (b) The role's perms tasks set `root:admin` ownership with **no mode**, so clones stayed `755 root:admin` and the per-user kit patches that write INTO the shared clones (peda six fix → `lib/six.py`, angelheap tracemalloc patch → `angelheap/angelheap.py`, testprograms → `out/`) hit EPERM as jb — the actual rc 1 behind the "skipped" mask; my fake-HOME sandbox run had missed it because the /tmp staging clones were jb-owned. The role now runs `chmod -R g+w` over the kit + plugin + gdbrpc checkouts (`changed_when: false`, admin group — every opted-in user is in `user_default_admin_group`), mirroring the same shared-checkout discipline as the two role-built venvs.

  **Follow-up 3 (second re-run)**: the unmasked run then failed at heapview 3/3 with `sudo: a terminal is required` — the kit's per-user steps still ran `$SUDO` **inside** the role's `sudo -u <user>` (no tty, jb's sudoers are not NOPASSWD-ALL → prompt → abort). This also retro-explains run #1: heapview/stackview died at their 3/3 alias step *after* wiring their `.gdbinit` blocks, and gdb-plugins died at its 1/5 `$SUDO install -d` *before* anything — which is exactly why `.gdbinit` had view+gdbrpc blocks but no plugin block. Kit fixes: `/etc` alias deploys degrade to `info` (a present alias file = PASS — root/role deploys it), `$SUDO install -d "$REPO_BASE"` only when the base is missing, `ensure_repo` pulls **without** sudo (a root-owned clone just stays at the revision the role pulled; clone branch falls back to sudo only when the parent isn't writable), and the pwndbg clone/pull dropped their `$SUDO`. Role fix: `install.yml` now deploys the two alias files itself as root (`/etc/bash_aliases.d/.bashrc_alias_gdb{,_stack}`, `0755`, `remote_src` from the kit checkout) so the per-user run finds them present. Rule: **under the role, every root-owned target is the role's job; the per-user installer may only write `~` and group-writable shared trees.**

  **Follow-up 4 (third re-run)**: with sudo gone, the kit then failed heapview's own self-verify (2 checks: "heapinfo is stale (placeholder)" + "requested view (parseheap) not written") — an **ordering bug in my top-level install.sh**: heapview's verify phase 2 runs `gdb -x check.gdb` with `init-pwngdb`, a multiplexer define that only exists AFTER `gdb-plugins/install.sh` wires the `# >>> gdb-plugins >>>` block, and it also needs peda's six fix applied before peda loads inside that define. My feature order ran heapview first (the user's original manual install passed only because the whole multiplexer was already in `.gdbinit`). Feature order is now **gdb-plugins → heapview → stackview → testprograms**; the plugins' `pwn` combo embeds `init-heapview`/`init-stackview` only when those blocks are already wired, so fresh installs and re-runs converge on the same multiplexer. Also note each failed feature aborts the run under the unmasked if/else — so on the failed run 3 gdb-plugins never ran at all; a re-run now does plugins first and everything else in the right order.

  **`gdbrpc` — installed instances discovered NO server plugins (2026-12-17, gdb follow-up)**: the trayhub dashboard connected but showed no views — the gdb session printed `[gdbrpc] listening on 127.0.0.1:8944, 0 plugin(s) discovered`, and `~/.config/gdbrpc/plugins/` was empty while the repo ships its plugins (`heap_plugin.py`, `debugger_plugin.py`, `_heap_deep.py`, `example_plugin.py`) at its root — the same gap the 2026-12-04 session noted ("installed instance has no gdbrpc view at all; dev-mode `run.sh` works because it loads the repo dir"). Upstream fix (some-random-tools/gdbrpc, pushed as `24fe527`): `gdbrpc install` now SEEDS the plugin dir with the bundled plugins (missing files only — an existing file is the user's; example_plugin excluded). The gdb role needs no change (its `install.sh` → `gdbrpc install` seeds automatically); a RUNNING gdb session keeps its old plugin set until restarted — and note only one server can bind 8944, so a live session shadows newer ones ("Address already in use" is expected while an old one is up).

  **Follow-up 6 (fifth re-run — root-driven convergence on hive)**: running the playbook as root on the local `inventory_local.ini` (testvm == hive, which is FEDORA — the `site-packages`/py3.15 clues were hive's own) surfaced four more real defects, all fixed and end-to-end green afterwards. (a) **pwndbg venv layout**: Fedora python3.15's `python -m venv` creates `lib` AND `lib64` as REAL dirs (purelib vs platlib) — pip/uv then splits deps across both site-packages trees while pwndbg's `gdbinit.py` globs `.venv/lib/*/site-packages` (never lib64) → `ModuleNotFoundError: capstone6pwndbg` with a COMPLETE venv. The role now normalizes to the classic layout (`lib64 -> lib` symlink) before syncing. (b) **pwndbg self-update**: `gdbinit.py`'s `verify_venv()` re-runs `uv sync` inside gdb when the lock-hash mismatches — as a non-root user against the role-owned `.venv` that write dies EPERM and takes the plugin down; the kit's `init-pwndbg` define now also sets `PWNDBG_NO_AUTOUPDATE=1` (the role owns syncs) and `PWNDBG_VENV_PATH` (without it `fixup_paths` never runs in our layout at all — the venv stays invisible to gdb). (c) **glibc 2.44 removed `fastbinsY` from `struct malloc_state`** — angelheap's fastbin dump dies on the missing member and takes `heapinfo`/`parseheap` with it; the kit's angelheap patch is now a dual idempotent patch (`trace_malloc` + `fastbinsY member gone (glibc >= 2.44)` guarded skip), marker per patch. (d) **debuginfo build-id matching**: `glibc-debuginfo 2.44-1` does not match a running glibc `2.44-2/2.44-3` — gdb resolves nothing (`No struct type named malloc_state` with debuginfo installed!); the role pins `glibc-debuginfo-<rpm -q --qf %{evr}.%{arch} glibc>` and only warns (never auto-updates glibc itself); on hive glibc+debuginfo were converged to 2.44-3 by hand. Repo enables used during debugging were reverted (fedora/updates-debuginfo disabled again); `.ansible` re-chowned back to jb after the root run. Also: the feature installers in the kit repo are mode 644 in git (top-level `install.sh` calls them via `bash` — run them the same way; a direct exec gets Permission denied).

  **Follow-up 5 (fourth re-run — pwngdb chain)**: gdb-plugins now ran first (clone checks, six fix, angelheap patch, multiplexer block + gdbrpc line all PASS) but its verify failed `heapinfo`/`parseheap`/`tracemalloc`/`pwn` while gef passed — and the kit swallowed the gdb output, so nothing was diagnosable. Reproduced on hive (same gdb 18.1/py3.15): (a) the six probe used the PATH `python3`, which resolves to the per-user `~/.venvs/default` venv **without six** — the probe must run through gdb's EMBEDDED interpreter (`gdb -batch -ex 'python import six; print(six.__file__)'`), because that is the interpreter that loads peda; with that probe hive's chain loads clean. (b) The actual remaining failure everywhere is **libc debuginfo**: `heapinfo` dies with `Can not get libc version` + `No struct type named malloc_state` — angelheap/pwngdb parse `main_arena`/`malloc_state` from the libc debug symbols (`libc6-dbg` Debian / `glibc-debuginfo` Fedora, both in the role's package lists; hive lacks them because the role never ran there — and a batch `-x` script ABORTS at the first command error, which is why all four pwngdb checks fall together while gef lives in its own define). (c) Kit verify checks now print `show_evidence` — the captured gdb output tail — on every FAIL, so failures diagnose themselves instead of this archaeology.

- **`odem.services.docker` — Compose v2 plugin now part of the install set (2026-12-18)** — the live hive debugging around ARTEX exposed that `docker compose` never worked there: moby-engine ships no compose subcommand. Debian is unaffected — the docker-ce apt suite installs `docker-compose-plugin` natively. Fix: just install Fedora's `docker-compose` package — it ships the Compose v2 CLI plugin natively at `/usr/libexec/docker/cli-plugins/docker-compose` (verified live: direct call + user-dir shadow both print `Docker Compose version 5.8.1`). TRAP found the hard way on hive: `/usr/bin/docker-compose` is only a ≈3 MB re-exec SHIM wrapping `docker compose` (the real plugin is ≈31 MB) — symlinking the shim into a plugin discovery dir (`/usr/local/lib/docker/cli-plugins/docker-compose`) makes EVERY `docker compose` call an infinite exec loop (docker → plugin → shim → docker → …) that hangs with no output; a first draft of the installer did exactly that and live-run confirmed the hang (`timeout`-killed, rc 124). The shim loop is now documented in the installer comment, and `install.sh` reports the plugin status. The role's installer trigger now also probes `docker compose version` — an engine without the plugin re-runs the installer (`docker_force_install` covers both).

- **New role `odem.services.artex` — ARTEX via its all-Docker installer (2026-12-18)** — installs [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX), a self-hosted agent platform (console + PostgreSQL 16 + sandboxed per-task runner + build-only worker/egress-proxy images), as a docker compose stack. Third-party repo (not an mps repo — no `scripts/git.bash` REPOS entry; the role clones it itself into its own org dir `/srv/repo/github/BaaRai/ARTEX`, same pattern as the trayhub gdbrpc clone), root-owned `2775` `admin` like umi. Key design: **the installer runs inside a container** — hive ships Docker 29 + buildx but NO Compose v2 plugin, and no host package may be installed by a role run; `docker run --rm --security-opt label=disable -v /var/run/docker.sock:/var/run/docker.sock -v <checkout>:<checkout> docker:cli sh -c 'apk add bash git && printf "1\n\n\n" | ./install.sh'` — the official docker CLI image carries Compose v2 + buildx, the identical absolute-path mount makes the daemon resolve the compose bind mounts (`./data`, `./keys`, `./skills`) against the real host checkout, and `label=disable` keeps SELinux from relabeling the shared `/srv` tree for the one-off tooling container. SELinux enforcing follow-up (live-debugged on hive): `install.sh` option 1 layers NO compose overlay, and TWO things break on a stock enforcing host — the `artex` container restart-loops on its isolation self-test (bind mounts `./data`, `./keys`, `./skills` unlabeled), AND the `artex-runner` can never go healthy: `container_t` cannot dial the unlabeled `/var/run/docker.sock` (runner log: `connect: permission denied`, healthcheck 409s; upstream's `docker-compose.selinux.yml` overlay only fixes the artex mounts, not the runner socket). Fix shipped by the role: a `docker-compose.override.yml` deployed into the checkout — compose AUTO-LOADS it on every plain invocation (`install.sh`, `update.sh` — no `-f` flags), and ARTEX gitignores the file upstream — carrying `security_opt: label=disable` for the runner (root-equivalent through the socket anyway) plus SELinux labels on the artex mounts: `./data` gets the **SHARED** label (`:z`, `container_file_t:s0`) — the runner-spawned worker containers bind-mount `./data/tasks/<task>/<intent>` as `/workspace`, and upstream's `:Z` (private MCS categories) leaves every worker with `Permission denied` on its own work dir (live-verified: exact worker replica — uid 10001, confined — denied on `:Z`, read+write OK on `:z`); `./keys` + `./skills` keep `:Z` (private, upstream intent — no worker mounts them). Also live-proven: the `docker:cli` image pins `DOCKER_HOST=tcp://docker:2375`; its entrypoint rewrites to the unix socket only when it can stat the mounted sock — a stat `container_t` is denied, so `label=disable` on the INSTALL container is load-bearing too. `.env` (generated by the installer with random `POSTGRES_PASSWORD`/`ARTEX_RUNNER_TOKEN`, gitignored upstream) is chmod `0640` `root:admin` by the role. Installed-check = console health endpoint (`/api/health`), `artex_force_install` overrides. Wired ACTIVE into `playbooks/testing.yml` (per the home-inventory/testing-playbook convention above; `services.yml` stays commented); dual-platform molecule scenario with the installer toggled off (no Docker socket in a container). odem-services 0.4.4 → 0.4.5. Live-verified on hive (Fedora 45, SELinux enforcing): full installer run, four images built, stack healthy. Also patched live: the install container setup needs `bash` too (`docker:cli` is Alpine — `install.sh` dies with `env: can't execute 'bash'`), so `artex_install_container_setup` installs `bash git`.

- **`odem.desktop.hyprland` — usb-rescue bar widget + input-rescan inventory clobber fixed (2026-12-19)** — the rescue silently stopped firing: the Lua `hyprland.start` rescan block is template-gated on `hyprland_input_rescan_usb_ids`, which only existed in `srv/host_vars/dsktest.yml` — every home-local render on this box (testvm == hive == dsktest) dropped the block while the helper + sudoers grant survived from srv runs (same inventory-clobber class as the 2026-12-17 trayhub incident). `hyprland_input_rescan_usb_ids: ["17ef:a392"]` mirrored into `inventories/home/host_vars/testvm.yml`. New waybar widget `custom/usb-rescan` behind `hyprland_bar_enable_usb_rescan` (default true, additionally gated on `hyprland_enable_input_rescan` + non-empty ids; spec'd in `argument_specs.yml`): usb glyph (`\uF287`, fc-match-verified in JetBrainsMono Nerd Font) right side before the tray, deliberately NOT in the collapsible HW fold — it must stay clickable exactly when input acts up; on-click runs `sudo -n /usr/local/bin/hyprland-usb-rescan` directly (no new per-user script), styled via the `box:hover > #custom-usb-rescan` form like its siblings. Live session gotchas: `pkill -USR2 waybar` reloads config + CSS in place; a killed bar respawns via `hyprctl dispatch hl.dsp.exec_cmd '"waybar"'` (bare `dispatch exec waybar` is the Lua-splice parse error). Widget + re-probe live-verified green on hive with kanata off (see the grab-race bullet above). odem.desktop 0.6.2 → 0.6.3.

- **`odem.desktop.grubmenu` + `odem.desktop.lightdm` — the Fedora theme/wallpaper failures (2026-12-19)** — both roles carry Fedora paths, but the themes silently died there while Debian worked. (a) GRUB: Anaconda pins `GRUB_TERMINAL_OUTPUT="console"` in `/etc/default/grub` — that forces the text menu and disables `GRUB_THEME` entirely: theme + background were deployed to `/boot/grub2/themes/anon` and `grub2-mkconfig` regenerated fine, but `grub.cfg` carried no theme load at all (Debian carries no such pin). New grubmenu task unpins exactly that line (`state: absent`, regexp `^GRUB_TERMINAL_OUTPUT="console"$`) before the regen; other outputs (serial) stay untouched. (b) lightdm: Fedora's `lightdm` package pulls NO greeter (Debian's apt pulls `lightdm-gtk-greeter` via Recommends) and LightDM's default `greeter-session` IS `lightdm-gtk-greeter` — without the package the greeter fails silently, and the greeter-background task (gated on `lightdm-gtk-greeter.conf` existing) skips. The RedHat WM install line now carries `lightdm-gtk-greeter` explicitly. Live state on hive: theme files present since Dec 17 but never shown (console pin), `lightdm-gtk-greeter.conf` never existed; a manual `slick-greeter` (Aug 16) lingers unused — LightDM still defaults to the gtk greeter. Both roles wired ACTIVE into `playbooks/testing.yml` for the fix run (lightdm service already active on hive — the enable task is a no-op, no console seize). odem.desktop 0.6.3 → 0.6.4.

- **`odem.desktop.{spotify,hyprland}` — flatpak Spotify on Fedora (2026-12-19)** — Spotify flathub silent-exit live-debug on hive: (1) the manifest's `sockets=fallback-x11` makes flatpak MASK `DISPLAY` whenever a Wayland socket exists → the X11-default CEF client dies rc 1 with zero output; fixed per user via `flatpak override --user --socket=x11 com.spotify.Client`. (2) stale `~/.var/app/com.spotify.Client` state made the client exit in ~144 ms (78 MB mapped, no log/core/AVC) — moving the dir aside started it. Both are per-user runtime state, NOT role-managed; failure modes documented in `roles/spotify/defaults/main.yml`. Gotcha: the flathub wrapper runs the binary with `&` — a silent rc-0 `flatpak run` does NOT mean the app lives (`pgrep -f extra/share/spotify`); also raw `--command=sh` runs without the wrapper's `LD_PRELOAD=/app/lib/spotify-preload.so` die on "GPU process isn't usable" — only the wrapper path is representative. The hyprland ALT+F7 spawn-if-absent bind is now family-templated via `hyprland_spotify_cmd_{debian,fedora}` (`pgrep -x spotify` comm guard works for both — the flatpak instance's comm is `spotify` too); rendered byte-identical on Fedora (verified by render-diff), `spotify` binary on Debian. Folded into odem.desktop 0.6.4.

- **`odem.desktop.lightdm` — the greeter-hijack + autologin PAM failures (2026-12-19, session 2)** — the grub theme worked after the console-unpin, but lightdm showed a BLACK screen. Live forensics on hive (journal + /var/log/lightdm): (a) Fedora's `slick-greeter` package ships `/usr/share/lightdm/lightdm.conf.d/90-slick-greeter.conf`, a dropin that sets `greeter-session=slick-greeter` and OVERRIDES LightDM's default — slick rendered its own `#000000` background (grep slick-greeter.vala background.vala in seat0-greeter.log) while the role's wallpaper sat unread in `lightdm-gtk-greeter.conf`. Note also: on F45 the gtk greeter package is named `lightdm-gtk` (ships the `lightdm-gtk-greeter` binary + conf + desktop file); `dnf install lightdm-gtk-greeter` resolves via alias. Fix: the role now deploys `greeter.conf.j2` → `<confd>/99-mps-greeter.conf` pinning `greeter-session=lightdm-gtk-greeter` (highest dropin number wins), with its own ensure-dir step (install.yml runs before autologin.yml). (b) the autologin never worked on this boot either — `pam_setcred` failed ("Failed to establish PAM credentials: Permission denied" → lightdm aborts autologin into the greeter): the role's `lightdm-autologin` PAM stack had no setcred-capable module; every distro autologin PAM ends with `auth required pam_permit.so`, which is now added to the template (its absence makes the whole stack return PAM_CRED_PERM_DENIED on setcred). The PAM fix means autologin takes over at boot again — the dropin logs into `lightdm_autologin_session` (qtile); set it / disable `lightdm_enable_autologin` per host as wanted. Folded into odem.desktop 0.6.4.

- **`mps-terminal-bash-aliases` — umi CLI wrapper + completions (2026-12-19, session 3)** — `.bashrc_alias_umi` was rewritten (was a stale make-based wrapper for the pre-move `~/repo/github/odem/unattend-my-iso` checkout + Make interface): now a mode-based function over the `unattend_my_iso` console script in the per-user `~/.venvs/umi` — `umi <install|boot|stop|netstart|netstop> <template> [overlays comma-sep] [verbosity=2]`, mapping to `-tp vm_start` (install/boot → `-rbC true|false`), `vm_stop`, `net_start`, `net_stop`; `-tw` (the repo root CONTAINING `templates/` — `config.py` builds `path_templates = work_path/templates`) and `-rD true` are baked in; `UMI_BIN`/`UMI_WORKDIR` are env-overridable defaults; daemonize/cdrom are only emitted on the start paths. New `bash_completions.d/umi.bash` (repo convention: no leading dot, deploys to `/etc/bash_completion.d`): completes mode → template → overlays → verbosity positions with templates/overlays discovered LIVE from `$UMI_WORKDIR/templates/iso/`, comma-continuation excluding already-typed overlays, `*` for all, manual prefix matching (NO compgen — portable, and the sandbox shell disables `complete` anyway). Plus sudo-wrapped `umivlan <dev> <tag>` (→ `create_vlandev.bash`, VLAN device with 10.10.127.1/24) and `umidhcp <dev> [conf]` (→ `run_dhcp_server.bash`, conf defaults to `scripts/dnsmasq.conf`). CLI facts pinned: `-tt/--template`, `-to/--template_overlay` (comma list or `*`), `-tw/--work_path`, `-rD/--daemonize` (STRING true/false), `-rbC/--cdrom_boot` (built vs `*-rbCv` vanilla source ISO, type=bool), `-rv/--verbosity` (int 0=error 1=warn 2=info 3=debug), `-tp/--proctype`.

- **`mps-services-umi` — the dnsmasq silent-drop triangle (2026-12-19, session 3)** — a VM under `vmbr1` sent DHCP DISCOVERs that tcpdump saw but dnsmasq never logged. Three stacked causes, each masking the next: (a) `scripts/run_dhcp_server.bash` took the conf as `$2` with NO default — invoked with only the device it ran `dnsmasq -C ""`, a localhost-only resolver with NO DHCP socket at all (and its leading `killall dnsmasq` then also murdered healthy instances, twice). The script now defaults `FILE` to its sibling `dnsmasq.conf` (+ existence check) and documents the ordering rule. (b) dnsmasq binds its DHCP socket exclusively via `SO_BIND_TO_DEVICE` **by ifindex** — starting it BEFORE the bridge/tap recreation (`netstart`) leaves it alive-but-deaf ("error binding DHCP socket to device vmbr1" in `/var/log/dnsmasq.log`); ordering rule: **dnsmasq always LAST**, after `netstart` and after the VM is up. (c) even with a correct fresh bind, firewalld's `public` zone does NOT allow the dhcp service (67/udp) — and with the nft backend an incrementing iptables ACCEPT counter proves NOTHING: firewalld's own inet chain drops the packet after iptables accepted it (separate base chains, both run). Fix: `firewall-cmd --zone=trusted --change-interface=vmbr1` (runtime add of the dhcp service → lease granted within seconds, `DHCPACK(vmbr1) 10.10.123.203`). Debug kit that isolated each layer: `ss -lunp` (no `:67` socket at all = empty conf), the `%vmbr1` device suffix in `ss` output (bind present), `netstat -su` (received vs unknown-port vs errors deltas), live tcpdump on vmbr1 vs the absence of `DHCPDISCOVER` lines in dnsmasq's own log. Also: dnsmasq.conf's `dhcp-host` reservations (testvm1/testvm2) do not match a fresh VM's MAC — dynamic pool covers it; add the MAC per template as needed.

## Deferred (regenerate in dedicated sessions)

- **Molecule** tests for every role — os/terminal/desktop (28 roles) + services `docker`/`umi`/`artex` carry dual-platform scenarios; hardening + development scenarios are single-platform stubs (except development `omp`); no scenario yet: `wazuh`, `pi`, `monitoring`, `openvpn`, `openwebui`, and all 9 alloy roles
- Cross-collection tier model (base / common / optional) — currently each leaf carries its own 3-tier playbook structure; future design may consolidate
- New changelog fragments (will be added once the refactor work is wrapped up)

## See also

- `mps-container-docker/` — self-contained mps container image (my-perfect-system org)
- Each leaf collection's own `AGENTS.md` and `README.md`