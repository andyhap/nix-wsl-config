# nix-wsl-config

[English](README.md) | **Bahasa Indonesia**

Konfigurasi **NixOS-WSL** pribadi untuk workstation development di Windows (WSL2), dikelola sepenuhnya secara deklaratif dengan **Nix Flakes** + **Home Manager**.

Repo ini berfungsi sebagai cadangan setup saya sekaligus referensi kalau ada yang ingin meniru atau mengadaptasinya.

## Isi Setup

| Kategori | Isi |
| --- | --- |
| **Base** | NixOS 26.11 · NixOS-WSL · Home Manager (sebagai modul NixOS) |
| **Bahasa & Toolchain** | PHP 8.4 + Composer · Node.js, Bun, pnpm · Python 3.13 + uv · Rust (rustc, cargo) · Go · JDK 21 · Android SDK (adb, Build Tools) + Gradle · GCC, Clang 21, CMake, Make |
| **Language Server** | `nixd`, `rust-analyzer`, `python-lsp-server` |
| **Database** | PostgreSQL 18 · PostgreSQL 17 · Redis (semuanya **tidak** auto-start, dijalankan saat dibutuhkan) |
| **Container** | Docker mode rootless, dengan `docker compose` dan `buildx` (tidak auto-start) |
| **CLI Tools** | git, gh, starship, zoxide, eza, bat, fd, ripgrep, fzf, shellcheck, socat |
| **Dev Environment** | `direnv` + `nix-direnv` (environment per project lewat `.envrc`) · `nix-ld` (menjalankan binary prebuilt non-Nix) |
| **AI Agents** | [Claude Code](https://github.com/sadjow/claude-code-nix) · [Google Antigravity CLI](https://github.com/jacopone/antigravity-nix) · [GitHub Copilot CLI](https://github.com/github/copilot-cli) |
| **T3 Code** | Server [T3 Code](https://t3.codes) sebagai user service, diakses dari aplikasi T3 Code Windows lewat T3 Connect |
| **Prompt** | Starship dengan tema Catppuccin Mocha |
| **Ringan** | Journal dibatasi 100 MB · core dump tidak disimpan · tanpa `logrotate` · WSLg mati (lewat `.wslconfig`) |

## Struktur Direktori

```
.
├── flake.nix                     # Entry point: inputs & nixosConfigurations.nixos
├── flake.lock
├── home.nix                      # Konfigurasi Home Manager untuk user
├── hosts/
│   └── wsl/default.nix           # Host WSL: timezone, home-manager, stateVersion
└── modules/
    ├── system/                   # Modul level sistem (NixOS)
    │   ├── default.nix           # Import semua modul sistem
    │   ├── wsl.nix               # Pengaturan NixOS-WSL (default user)
    │   ├── users.nix             # Definisi user
    │   ├── nix.nix               # Flakes, auto-optimise, limit build untuk WSL
    │   ├── nix-ld.nix            # Menjalankan binary dinamis prebuilt (non-Nix)
    │   ├── packages.nix          # Import modul development
    │   ├── services.nix          # Import service (PostgreSQL, Redis, Docker, T3 Code)
    │   ├── direnv.nix            # direnv + nix-direnv
    │   └── lightweight.nix       # Journal kecil, core dump tidak disimpan, tanpa logrotate
    ├── development/
    │   ├── default.nix           # Bahasa pemrograman & toolchain
    │   └── android.nix           # Android SDK (unfree, lisensi disetujui di sini) + Gradle
    ├── services/
    │   ├── postgresql.nix        # PostgreSQL 18, localhost-only, scram-sha-256
    │   ├── postgresql17.nix      # PostgreSQL 17 di port 5433 (user service)
    │   ├── redis.nix             # Redis, bind 127.0.0.1:6379
    │   ├── docker.nix            # Docker rootless (user service, on-demand)
    │   └── t3.nix                # Server T3 Code (user service, ikut start bersama NixOS)
    └── home/                     # Modul Home Manager
        ├── default.nix           # Import semua modul Home Manager
        ├── shell.nix             # Bash, alias, fungsi helper, CLI tools, ~/.local/bin di PATH
        ├── git.nix               # git + GitHub CLI (gh) sebagai helper login GitHub
        ├── agents.nix            # Claude Code, Antigravity CLI & Copilot CLI
        └── starship/ctp-blue.toml
```

## Instalasi

### 1. Pasang NixOS-WSL

Ikuti panduan resmi [NixOS-WSL](https://github.com/nix-community/NixOS-WSL): unduh `nixos.wsl` dari halaman release, lalu jalankan (double-click) atau impor lewat PowerShell:

```powershell
wsl --install --from-file nixos.wsl
```

### 2. Clone repo ini

Konfigurasi ini mengasumsikan repo berada di `~/nix-wsl-config` (dipakai oleh alias & fungsi helper).

```bash
nix-shell -p git --run "git clone https://github.com/andyhap/nix-wsl-config.git ~/nix-wsl-config"
cd ~/nix-wsl-config
```

### 3. Sesuaikan dengan user kamu (kalau bukan saya)

Username `andyhap` di-hardcode di beberapa tempat. Ganti dengan username kamu di:

- `modules/system/wsl.nix` → `wsl.defaultUser`
- `modules/system/users.nix` → `users.users.<nama>` dan `description`
- `hosts/wsl/default.nix` → `home-manager.users.<nama>`
- `home.nix` → `home.username` dan `home.homeDirectory`
- `modules/services/t3.nix` → `user` (hanya kalau memakai T3 Code)

Sesuaikan juga `time.timeZone` (di `hosts/wsl/default.nix`) dan timezone PostgreSQL (di `modules/services/postgresql.nix`) kalau tidak berada di WIB.

> **Catatan:** Jangan ubah `system.stateVersion` / `home.stateVersion` pada sistem yang sudah berjalan kecuali kamu paham konsekuensinya.

### 4. Build & switch

```bash
sudo nixos-rebuild switch --flake ~/nix-wsl-config#nixos
```

Setelah itu restart WSL dari PowerShell (`wsl --shutdown`) lalu buka lagi, terutama jika `defaultUser` diganti.

### 5. (Opsional) T3 Code

CLI `t3` bukan paket Nix karena bisa meng-update dirinya sendiri, jadi dipasang dengan installer resmi ke `~/.local/bin` (sudah ada di `PATH`, dan `nix-ld` membuat binary prebuilt-nya bisa jalan):

```bash
curl -fsSL https://t3.codes/install.sh | sh
t3 connect link   # otorisasi environment ini untuk T3 Connect
t3-restart        # jalankan server dengan otorisasi baru
```

Di Windows, biarkan **WSL backend** T3 Code dalam keadaan **nonaktif** (Settings) supaya membuka aplikasi tidak pernah menyalakan WSL. Environment NixOS muncul di aplikasi lewat T3 Connect selama NixOS berjalan.

> Kalau tidak memakai T3 Code, hapus `../services/t3.nix` dari `modules/system/services.nix`.

### 6. (Opsional) `.wslconfig` di sisi Windows

Pengaturan VM WSL2 ada di Windows, di luar repo ini, yaitu `%UserProfile%\.wslconfig` (dari NixOS: `/mnt/c/Users/<kamu>/.wslconfig`). Pengaturan ini berlaku untuk semua distro WSL. Punya saya:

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

`guiApplications=false` mematikan WSLg (tidak ada Weston/PulseAudio di VM), dan `autoMemoryReclaim=gradual` mengembalikan page cache yang tidak terpakai ke Windows. Setelah itu jalankan `wsl --shutdown` supaya pengaturan baru berlaku.

> Hapus `guiApplications=false` kalau kamu butuh aplikasi GUI Linux.

## Penggunaan Sehari-hari

Setelah build pertama, perintah-perintah berikut tersedia di Bash.

### Manajemen NixOS

| Perintah | Fungsi |
| --- | --- |
| `rebuild` | `nixos-rebuild switch` dari flake ini |
| `rebuild-build` | Build konfigurasi tanpa switch (untuk mengecek error) |
| `rollback` | Kembali ke generasi sebelumnya |
| `nix-check` | `nix flake check` |
| `update` | Update semua input flake lalu rebuild |
| `update-nixpkgs` / `update-hm` | Update input `nixpkgs` / `home-manager` saja |
| `dirty` | Lihat perubahan yang belum di-commit di repo config |
| `gc` / `nix-clean` | Garbage collect store (+ optimise) |
| `nixfast <pkg>` | Shell sementara dengan paket dari nixpkgs, mis. `nixfast htop` |
| `croot` | `cd` ke repo config |

### Database (on-demand)

PostgreSQL dan Redis sengaja **tidak** dijalankan otomatis saat WSL start supaya hemat resource.

| PostgreSQL 18 | PostgreSQL 17 | Redis |
| --- | --- | --- |
| `start-pg-18` | `start-pg-17` | `start-redis` |
| `stop-pg-18` | `stop-pg-17` | `stop-redis` |
| `restart-pg-18` | `restart-pg-17` | `restart-redis` |
| `status-pg-18` | `status-pg-17` | `status-redis` |
| `logs-pg-18` | `logs-pg-17` | `logs-redis` |
| `warn-pg-18` | `warn-pg-17` | `warn-redis` |

**Catatan PostgreSQL:**
- `logs-pg-*` mengikuti log server secara langsung (Ctrl+C untuk berhenti). `warn-pg-*` hanya menampilkan baris `WARNING`/`ERROR`/`FATAL`/`PANIC` sejak boot. PostgreSQL mencatat semua log dengan prioritas journal "info", jadi `journalctl -p warning` tidak menemukan apa pun.
- Hanya listen di `localhost:5432`, tidak terekspos ke jaringan.
- User `postgres` login via peer auth: `psql-18` (`sudo -u postgres psql`).
- User/role lain wajib memakai password (`scram-sha-256`), jadi buat role dengan password dulu, misalnya:
  ```sql
  CREATE ROLE myapp WITH LOGIN PASSWORD 'secret' CREATEDB;
  ```

**Catatan PostgreSQL 17:**
- Untuk project yang servernya masih memakai 17. Hanya listen di `localhost:5433`, berdampingan dengan PostgreSQL 18 di 5432.
- Berjalan sebagai **user** service `postgresql-17`, jadi tidak butuh `sudo`. Datanya di `~/.local/share/postgresql/17`, dibuat saat pertama kali dinyalakan.
- `psql-17` membukanya sebagai superuser lewat socket lokal; role lain wajib memakai password.

**Catatan Redis:** log masuk ke journal lewat syslog dengan prioritas asli, jadi `warn-redis` langsung memakai `journalctl -p warning`. Bind ke `127.0.0.1:6379`, `protected-mode` aktif, persistence memakai RDB bawaan.

### Docker (rootless, on-demand)

Docker hanya berjalan dalam mode **rootless**: `dockerd` adalah **user** service `docker` di akunmu, jadi tidak ada daemon root, grup `docker`, maupun `sudo`. Seperti database, Docker tidak dijalankan otomatis saat WSL start.

| Perintah | Keterangan |
| --- | --- |
| `start-docker` / `stop-docker` / `restart-docker` | Menyalakan / mematikan / me-restart daemon |
| `status-docker` | Status service |
| `logs-docker` | Mengikuti log daemon |
| `warn-docker` | Warning/error sejak boot (`level=warning\|error\|fatal\|panic`) |
| `dc` | `docker compose` |
| `docker-clean` | `docker system prune` (bertanya dulu sebelum menghapus) |

**Catatan Docker:**
- `DOCKER_HOST` diarahkan ke `$XDG_RUNTIME_DIR/docker.sock` di setiap login shell, jadi `docker` dan `docker compose` langsung bisa dipakai begitu daemon menyala.
- Container rootless tidak bisa mem-publish port di bawah 1024; petakan ke port ≥ 1024 (misalnya `8080:80`).
- Log container dibatasi 3 × 10 MB per container. Image dan volume tersimpan di `~/.local/share/docker`; bersihkan dengan `docker-clean`.

### Server T3 Code

Berbeda dengan database, server T3 Code **ikut start bersama NixOS**, jadi environment-nya langsung siap di aplikasi T3 Code Windows (lewat T3 Connect, ±30–60 detik setelah start) tanpa perlu menjalankan apa pun. WSL sendiri tetap hanya menyala kalau kamu yang menyalakannya.

| Perintah | Fungsi |
| --- | --- |
| `t3-up` | Menyalakan server |
| `t3-down` | Mematikan server sementara (akan start lagi saat NixOS dinyalakan berikutnya) |
| `t3-restart` | Restart server (mis. setelah `t3 update`) |
| `t3-status` | Status service + status T3 Connect |
| `t3-logs` | Ikuti log server |
| `t3-warn` | Baris `WARN`/`ERROR`/`FATAL` sejak boot (baris pertama tiap entri) |

Alur sehari-hari, dari PowerShell:

```powershell
wsl -d NixOS      # NixOS menyala, t3-server ikut start
wsl --shutdown    # selesai: matikan NixOS beserta semua isinya
```

**Catatan T3 Code:**
- Berjalan sebagai **user** service `t3-server` (`systemctl --user`), karena T3 menjalankan agent-nya di systemd milik user. `linger` aktif supaya service start saat boot dan tetap jalan walau terminal ditutup.
- Hanya listen di `127.0.0.1:3774`; perangkat lain mengakses lewat T3 Connect, bukan lewat port yang terbuka.
- Ada guard yang menolak start service selama server T3 lain sedang memakai `~/.t3/userdata`, jadi tidak akan ada dua server yang menulis ke database yang sama.
- Perangkat yang sudah terhubung tidak perlu pairing ulang; `t3 pair` hanya untuk menambah perangkat baru.
- `t3 update` tidak mengenal service ini; jalankan `t3-restart` setelahnya.
- Selama server berjalan, WSL tidak akan idle-shutdown sendiri, jadi akhiri dengan `wsl --shutdown`.

### Environment per Project (direnv)

`direnv` dengan `nix-direnv` otomatis memuat environment project saat kamu `cd` ke dalamnya. Tambahkan `.envrc` di project yang punya `flake.nix`:

```bash
echo "use flake" > .envrc
direnv allow
```

### Alias lain

| Alias | Perintah |
| --- | --- |
| `gs`, `ga`, `gcm`, `gp` | `git status` / `add .` / `commit -m` / `push` |
| `ll` | `eza -lah` |
| `cat` | `bat` |
| `grep` | `rg` |
| `edit-home`, `edit-flake`, `edit-shell` | Buka file config terkait dengan `nano` |

## Catatan Desain

- **Build dibatasi** (`max-jobs = 1`, `cores = 2`) di `modules/system/nix.nix` agar WSL tidak menghabiskan RAM/CPU Windows. Naikkan kalau mesin kamu kuat.
- **`auto-optimise-store`** aktif untuk menghemat ruang disk VHDX.
- **Dibuat ringan** (`modules/system/lightweight.nix`): journal dibatasi 100 MB (journal di-mmap, jadi ikut terhitung sebagai page cache), `systemd-coredump` hanya mencatat crash tanpa menyimpan core, dan `logrotate` dimatikan (sebelumnya hanya memutar `btmp`/`wtmp`).
- **WSLg dimatikan** di sisi Windows (`guiApplications=false` di `.wslconfig`, lihat langkah Instalasi 6), sehingga Weston/PulseAudio tidak berjalan di VM.
- Home Manager dipakai sebagai modul NixOS (`useGlobalPkgs` + `useUserPackages`), jadi cukup satu perintah `rebuild` untuk sistem dan user sekaligus.
- Input flake eksternal (`claude-code`, `antigravity-nix`, `nixpkgs-unstable`) diteruskan ke modul lewat `specialArgs` / `extraSpecialArgs`.
- **`nix-ld`** menyediakan library umum (`libstdc++`, `zlib`, `openssl`, `curl`, `glib`, `libxcrypt`) untuk binary prebuilt seperti CLI `t3`, remote server editor, atau paket npm yang mengunduh binary native. Tambahkan library di `modules/system/nix-ld.nix` kalau binary semacam itu mengeluh soal `.so` yang hilang.
- **`~/.local/bin`** ada di `PATH` (`home.sessionPath`) untuk tool yang meng-update dirinya sendiri dan dipasang di luar Nix, seperti `t3`.
- **WSL tidak pernah dinyalakan otomatis.** Service yang ikut start bersama NixOS (T3 Code) hanya berjalan setelah kamu sendiri yang menyalakan NixOS.

## Menambah Sesuatu

- **Paket development / toolchain** → `modules/development/default.nix`
- **CLI tool atau alias user** → `modules/home/shell.nix`
- **Service baru** → buat file di `modules/services/`, lalu import di `modules/system/services.nix`
- **Input flake baru** → tambahkan di `flake.nix`, teruskan via `specialArgs` (dan `extraSpecialArgs` di `hosts/wsl/default.nix` jika dipakai Home Manager)

Lalu jalankan `rebuild`.

## Kredit

- [NixOS-WSL](https://github.com/nix-community/NixOS-WSL)
- [Home Manager](https://github.com/nix-community/home-manager)
- [claude-code-nix](https://github.com/sadjow/claude-code-nix) oleh sadjow
- [antigravity-nix](https://github.com/jacopone/antigravity-nix) oleh jacopone
- Tema Starship oleh a3chron, memakai palet [Catppuccin](https://github.com/catppuccin/catppuccin)
