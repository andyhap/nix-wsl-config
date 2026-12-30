# nix-wsl-config

**English** | [Bahasa Indonesia](README.id.md)

My personal **NixOS-WSL** configuration for a development workstation on Windows (WSL2), managed fully declaratively with **Nix Flakes** + **Home Manager**.

This repo serves as a backup of my setup and as a reference for anyone who wants to copy or adapt it.

## What's Included

| Category | Contents |
| --- | --- |
| **Base** | NixOS 26.11 · NixOS-WSL · Home Manager (as a NixOS module) |
| **Languages & Toolchains** | PHP 8.4 + Composer · Node.js, Bun, pnpm · Python 3.13 + uv · Rust (rustc, cargo) · Go · JDK 21 · Android SDK (adb, Build Tools) + Gradle · GCC, Clang 21, CMake, Make |
| **Language Servers** | `nixd`, `rust-analyzer`, `python-lsp-server` |
| **Databases** | PostgreSQL 18 · PostgreSQL 17 · Redis (none start automatically; run them on demand) |
| **Containers** | Docker in rootless mode, with `docker compose` and `buildx` (does not start automatically) |
| **CLI Tools** | git, gh, starship, zoxide, eza, bat, fd, ripgrep, fzf, shellcheck, socat |
| **Dev Environment** | `direnv` + `nix-direnv` (per-project environments via `.envrc`) · `nix-ld` (runs prebuilt, non-Nix binaries) |
| **AI Agents** | [Claude Code](https://github.com/sadjow/claude-code-nix) · [Google Antigravity CLI](https://github.com/jacopone/antigravity-nix) · [GitHub Copilot CLI](https://github.com/github/copilot-cli) |
| **T3 Code** | [T3 Code](https://t3.codes) server as a user service, reached from the Windows T3 Code app through T3 Connect |
| **Prompt** | Starship with the Catppuccin Mocha theme |
| **Lightweight** | Journal capped at 100 MB · core dumps not stored · no `logrotate` · WSLg off (via `.wslconfig`) |

## Directory Structure

```
.
├── flake.nix                     # Entry point: inputs & nixosConfigurations.nixos
├── flake.lock
├── home.nix                      # Home Manager configuration for the user
├── hosts/
│   └── wsl/default.nix           # WSL host: timezone, home-manager, stateVersion
└── modules/
    ├── system/                   # System-level (NixOS) modules
    │   ├── default.nix           # Imports all system modules
    │   ├── wsl.nix               # NixOS-WSL settings (default user)
    │   ├── users.nix             # User definition
    │   ├── nix.nix               # Flakes, auto-optimise, build limits for WSL
    │   ├── nix-ld.nix            # Run prebuilt (non-Nix) dynamic binaries
    │   ├── packages.nix          # Imports the development module
    │   ├── services.nix          # Imports services (PostgreSQL, Redis, Docker, T3 Code)
    │   ├── direnv.nix            # direnv + nix-direnv
    │   └── lightweight.nix       # Small journal, no core dumps kept, no logrotate
    ├── development/
    │   ├── default.nix           # Programming languages & toolchains
    │   └── android.nix           # Android SDK (unfree, licence accepted here) + Gradle
    ├── services/
    │   ├── postgresql.nix        # PostgreSQL 18, localhost-only, scram-sha-256
    │   ├── postgresql17.nix      # PostgreSQL 17 on port 5433 (user service)
    │   ├── redis.nix             # Redis, bound to 127.0.0.1:6379
    │   ├── docker.nix            # Rootless Docker (user service, on demand)
    │   └── t3.nix                # T3 Code server (user service, starts with NixOS)
    └── home/                     # Home Manager modules
        ├── default.nix           # Imports all Home Manager modules
        ├── shell.nix             # Bash, aliases, helper functions, CLI tools, ~/.local/bin on PATH
        ├── git.nix               # git + GitHub CLI (gh) as the GitHub login helper
        ├── agents.nix            # Claude Code, Antigravity CLI & Copilot CLI
        └── starship/ctp-blue.toml
```

## Installation

### 1. Install NixOS-WSL

Follow the official [NixOS-WSL](https://github.com/nix-community/NixOS-WSL) guide: download `nixos.wsl` from the releases page, then open it (double-click) or import it from PowerShell:

```powershell
wsl --install --from-file nixos.wsl
```

### 2. Clone this repo

This configuration assumes the repo lives at `~/nix-wsl-config` (the aliases and helper functions rely on it).

```bash
nix-shell -p git --run "git clone https://github.com/andyhap/nix-wsl-config.git ~/nix-wsl-config"
cd ~/nix-wsl-config
```

### 3. Adapt it to your user (if you're not me)

The username `andyhap` is hardcoded in a few places. Replace it with your own username in:

- `modules/system/wsl.nix` → `wsl.defaultUser`
- `modules/system/users.nix` → `users.users.<name>` and `description`
- `hosts/wsl/default.nix` → `home-manager.users.<name>`
- `home.nix` → `home.username` and `home.homeDirectory`
- `modules/services/t3.nix` → `user` (only if you use T3 Code)

Also adjust `time.timeZone` (in `hosts/wsl/default.nix`) and the PostgreSQL timezone (in `modules/services/postgresql.nix`) if you're not in Asia/Jakarta (WIB).

> **Note:** Don't change `system.stateVersion` / `home.stateVersion` on an existing system unless you understand the consequences.

### 4. Build & switch

```bash
sudo nixos-rebuild switch --flake ~/nix-wsl-config#nixos
```

Afterwards, restart WSL from PowerShell (`wsl --shutdown`) and open it again, especially if you changed `defaultUser`.

### 5. (Optional) T3 Code

The `t3` CLI is not a Nix package; it updates itself, so it's installed with the official installer into `~/.local/bin` (already on `PATH`, and `nix-ld` lets the prebuilt binary run):

```bash
curl -fsSL https://t3.codes/install.sh | sh
t3 connect link   # authorize this environment for T3 Connect
t3-restart        # start the server with the new authorization
```

On Windows, keep the T3 Code **WSL backend disabled** (Settings) so opening the app never starts WSL. The NixOS environment appears in the app through T3 Connect while NixOS is running.

> If you don't use T3 Code, remove `../services/t3.nix` from `modules/system/services.nix`.

### 6. (Optional) Windows-side `.wslconfig`

WSL2 VM settings live on Windows, outside this repo, in `%UserProfile%\.wslconfig` (from NixOS: `/mnt/c/Users/<you>/.wslconfig`). They apply to every WSL distro. Mine:

```ini
[general]
instanceIdleTimeout=5000

[wsl2]
guiApplications=false
memory=3GB
processors=6
swap=13GB
localhostForwarding=true
vmIdleTimeout=5000

[experimental]
autoMemoryReclaim=gradual
```

`guiApplications=false` turns WSLg off (no Weston/PulseAudio in the VM), and `autoMemoryReclaim=gradual` returns unused page cache to Windows. Run `wsl --shutdown` afterwards so the new settings take effect.

> Drop `guiApplications=false` if you need Linux GUI apps.

## Daily Usage

After the first build, the following commands are available in Bash.

### NixOS Management

| Command | Description |
| --- | --- |
| `rebuild` | `nixos-rebuild switch` from this flake |
| `rebuild-build` | Build the configuration without switching (to check for errors) |
| `rollback` | Switch back to the previous generation |
| `nix-check` | `nix flake check` |
| `update` | Update all flake inputs, then rebuild |
| `update-nixpkgs` / `update-hm` | Update only the `nixpkgs` / `home-manager` input |
| `dirty` | Show uncommitted changes in the config repo |
| `gc` / `nix-clean` | Garbage-collect the store (+ optimise) |
| `nixfast <pkg>` | Temporary shell with a package from nixpkgs, e.g. `nixfast htop` |
| `croot` | `cd` into the config repo |

### Databases (on demand)

PostgreSQL and Redis intentionally do **not** start when WSL boots, to save resources.

| PostgreSQL 18 | PostgreSQL 17 | Redis |
| --- | --- | --- |
| `start-pg-18` | `start-pg-17` | `start-redis` |
| `stop-pg-18` | `stop-pg-17` | `stop-redis` |
| `restart-pg-18` | `restart-pg-17` | `restart-redis` |
| `status-pg-18` | `status-pg-17` | `status-redis` |
| `logs-pg-18` | `logs-pg-17` | `logs-redis` |
| `warn-pg-18` | `warn-pg-17` | `warn-redis` |

**PostgreSQL notes:**
- `logs-pg-*` follows the server log live (Ctrl+C to stop). `warn-pg-*` lists only `WARNING`/`ERROR`/`FATAL`/`PANIC` lines since boot. PostgreSQL logs everything at journal priority "info", so `journalctl -p warning` finds nothing.
- Listens only on `localhost:5432`; not exposed to the network.
- The `postgres` user logs in via peer auth: `psql-18` (`sudo -u postgres psql`).
- Every other user/role must use a password (`scram-sha-256`), so create a role with a password first, for example:
  ```sql
  CREATE ROLE myapp WITH LOGIN PASSWORD 'secret' CREATEDB;
  ```

**PostgreSQL 17 notes:**
- For projects whose servers still run 17. Listens only on `localhost:5433`, next to PostgreSQL 18 on 5432.
- Runs as the `postgresql-17` **user** service, so it needs no `sudo`. Data lives in `~/.local/share/postgresql/17` and is created on the first start.
- `psql-17` opens it as superuser through the local socket; every other role needs a password.

**Redis notes:** logs go to the journal through syslog with real priorities, so `warn-redis` uses `journalctl -p warning` directly. Bound to `127.0.0.1:6379`, `protected-mode` enabled, persistence uses the default RDB snapshots.

### Docker (rootless, on demand)

Docker runs only in **rootless** mode: `dockerd` is the `docker` **user** service under your account, so there is no root daemon, no `docker` group and no `sudo`. Like the databases it does not start when WSL boots.

| Command | Description |
| --- | --- |
| `start-docker` / `stop-docker` / `restart-docker` | Start / stop / restart the daemon |
| `status-docker` | Service status |
| `logs-docker` | Follow the daemon log |
| `warn-docker` | Warnings/errors since boot (`level=warning\|error\|fatal\|panic`) |
| `dc` | `docker compose` |
| `docker-clean` | `docker system prune` (asks before deleting) |

**Docker notes:**
- `DOCKER_HOST` points at `$XDG_RUNTIME_DIR/docker.sock` in every login shell, so `docker` and `docker compose` work without extra setup once the daemon runs.
- Rootless containers can't publish ports below 1024; map them to a port ≥ 1024 (e.g. `8080:80`).
- Container logs are capped at 3 × 10 MB per container. Images and volumes live in `~/.local/share/docker`; clean up with `docker-clean`.

### T3 Code Server

Unlike the databases, the T3 Code server **starts together with NixOS**, so the environment is ready in the Windows T3 Code app (via T3 Connect, ±30–60 seconds after start) without running anything. WSL itself still only starts when you start it.

| Command | Description |
| --- | --- |
| `t3-up` | Start the server |
| `t3-down` | Stop the server for now (it starts again on the next NixOS start) |
| `t3-restart` | Restart the server (e.g. after `t3 update`) |
| `t3-status` | Service status + T3 Connect status |
| `t3-logs` | Follow the server log |
| `t3-warn` | `WARN`/`ERROR`/`FATAL` lines since boot (first line of each entry) |

Typical day, from PowerShell:

```powershell
wsl -d NixOS      # NixOS starts, t3-server starts with it
wsl --shutdown    # done: stop NixOS and everything in it
```

**T3 Code notes:**
- Runs as the `t3-server` **user** service (`systemctl --user`), because T3 runs its agents in the user's systemd manager. `linger` is enabled so it starts at boot and keeps running after the terminal closes.
- Listens only on `127.0.0.1:3774`; other devices reach it through T3 Connect, not through an open port.
- A guard refuses to start the service while another T3 server is using `~/.t3/userdata`, so two servers never write to the same database.
- No pairing is needed for devices that are already linked; `t3 pair` is only for adding a new device.
- `t3 update` doesn't know about this service; run `t3-restart` afterwards.
- While the server runs, WSL won't idle-shutdown on its own, so finish with `wsl --shutdown`.

### Per-Project Environments (direnv)

`direnv` with `nix-direnv` loads a project's environment automatically when you `cd` into it. Add an `.envrc` to a project that has a `flake.nix`:

```bash
echo "use flake" > .envrc
direnv allow
```

### Other Aliases

| Alias | Command |
| --- | --- |
| `gs`, `ga`, `gcm`, `gp` | `git status` / `add .` / `commit -m` / `push` |
| `ll` | `eza -lah` |
| `cat` | `bat` |
| `grep` | `rg` |
| `edit-home`, `edit-flake`, `edit-shell` | Open the related config file in `nano` |

## Design Notes

- **Builds are limited** (`max-jobs = 1`, `cores = 2`) in `modules/system/nix.nix` so WSL doesn't eat up Windows' RAM/CPU. Raise them if your machine can handle it.
- **`auto-optimise-store`** is enabled to save space on the VHDX disk.
- **Kept lightweight** (`modules/system/lightweight.nix`): the journal is capped at 100 MB (it is mmap'd, so it also counts as page cache), `systemd-coredump` only logs crashes instead of storing the core, and `logrotate` is off (it only rotated `btmp`/`wtmp`).
- **WSLg is off** on the Windows side (`guiApplications=false` in `.wslconfig`, see Installation step 6), so no Weston/PulseAudio runs in the VM.
- Home Manager is used as a NixOS module (`useGlobalPkgs` + `useUserPackages`), so a single `rebuild` applies both the system and the user configuration.
- External flake inputs (`claude-code`, `antigravity-nix`, `nixpkgs-unstable`) are passed to modules via `specialArgs` / `extraSpecialArgs`.
- **`nix-ld`** provides common libraries (`libstdc++`, `zlib`, `openssl`, `curl`, `glib`, `libxcrypt`) for prebuilt binaries such as the `t3` CLI, editor remote servers, or npm packages that download native binaries. Add libraries to `modules/system/nix-ld.nix` when such a binary complains about a missing `.so`.
- **`~/.local/bin`** is on `PATH` (`home.sessionPath`) for self-updating tools installed outside Nix, like `t3`.
- **WSL is never started automatically.** Services that start with NixOS (T3 Code) only run once you start NixOS yourself.

## Adding Things

- **Development packages / toolchains** → `modules/development/default.nix`
- **CLI tools or user aliases** → `modules/home/shell.nix`
- **New services** → create a file in `modules/services/`, then import it in `modules/system/services.nix`
- **New flake inputs** → add them to `flake.nix` and pass them via `specialArgs` (and `extraSpecialArgs` in `hosts/wsl/default.nix` if Home Manager needs them)

Then run `rebuild`.

## Credits

- [NixOS-WSL](https://github.com/nix-community/NixOS-WSL)
- [Home Manager](https://github.com/nix-community/home-manager)
- [claude-code-nix](https://github.com/sadjow/claude-code-nix) by sadjow
- [antigravity-nix](https://github.com/jacopone/antigravity-nix) by jacopone
- Starship theme by a3chron, using the [Catppuccin](https://github.com/catppuccin/catppuccin) palette
