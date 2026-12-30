
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    starship
    zoxide
    eza
    bat
    fd
    ripgrep
    fzf
  ];

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.file.".config/starship.toml".source =
    ./starship/ctp-blue.toml;

  programs.bash = {
    enable = true;

    shellAliases = {
      # Git
      gs = "git status";
      ga = "git add .";
      gcm = "git commit -m";
      gp = "git push";

      # Navigation
      croot = "cd ~/nix-wsl-config";

      # PostgreSQL 18 (on-demand system service, port 5432)
      start-pg-18 = "sudo systemctl start postgresql.target";
      stop-pg-18 = "sudo systemctl stop postgresql.target";
      restart-pg-18 = "sudo systemctl restart postgresql.target";
      status-pg-18 = "systemctl status postgresql.target postgresql.service --no-pager";
      psql-18 = "sudo -u postgres psql";
      logs-pg-18 = "journalctl -u postgresql.service -n 50 -f";
      # PostgreSQL logs everything at journal priority "info", so filter by text.
      warn-pg-18 = "journalctl -u postgresql.service -b --no-pager -o short-iso | grep -E 'WARNING|ERROR|FATAL|PANIC' || echo 'No warnings or errors since boot'";

      # PostgreSQL 17 (on-demand user service, port 5433)
      start-pg-17 = "systemctl --user start postgresql-17";
      stop-pg-17 = "systemctl --user stop postgresql-17";
      restart-pg-17 = "systemctl --user restart postgresql-17";
      status-pg-17 = "systemctl --user status postgresql-17 --no-pager";
      psql-17 = "psql -h $XDG_RUNTIME_DIR/postgresql-17 -p 5433 -d postgres";
      logs-pg-17 = "journalctl --user -u postgresql-17 -n 50 -f";
      warn-pg-17 = "journalctl --user -u postgresql-17 -b --no-pager -o short-iso | grep -E 'WARNING|ERROR|FATAL|PANIC' || echo 'No warnings or errors since boot'";

      # Redis (on-demand)
      start-redis = "sudo systemctl start redis.service";
      stop-redis = "sudo systemctl stop redis.service";
      restart-redis = "sudo systemctl restart redis.service";
      status-redis = "systemctl status redis.service --no-pager";
      logs-redis = "journalctl -u redis.service -n 50 -f";
      # Redis logs via syslog with real priorities, so -p works here.
      warn-redis = "journalctl -u redis.service -b -p warning --no-pager -o short-iso";

      # Docker (on-demand rootless user service)
      start-docker = "systemctl --user start docker";
      stop-docker = "systemctl --user stop docker";
      restart-docker = "systemctl --user restart docker";
      status-docker = "systemctl --user status docker --no-pager";
      logs-docker = "journalctl --user -u docker -f";
      warn-docker = "journalctl --user -u docker -b --no-pager -o short-iso | grep -E 'level=(warning|error|fatal|panic)' || echo 'No warnings or errors since boot'";
      dc = "docker compose";
      docker-clean = "docker system prune";

      # T3 Code server (user service; starts with NixOS, reached via T3 Connect)
      t3-up = "systemctl --user start t3-server";
      t3-down = "systemctl --user stop t3-server";
      t3-restart = "systemctl --user restart t3-server";
      t3-status = "systemctl --user status t3-server --no-pager; t3 connect status";
      t3-logs = "journalctl --user -u t3-server -f";
      t3-warn = "journalctl --user -u t3-server -b --no-pager -o cat | grep -E '^\\[[0-9:.]+\\] (WARN|ERROR|FATAL)' || echo 'No warnings or errors since boot'";

      # Nix maintenance
      gc = "nix store gc";
      nix-clean = "nix store gc && nix store optimise";
      nixfast = "nix shell nixpkgs#";

      # Config editing
      edit-home = "nano ~/nix-wsl-config/home.nix";
      edit-flake = "nano ~/nix-wsl-config/flake.nix";
      edit-shell = "nano ~/nix-wsl-config/modules/home/shell.nix";

      # Shell utilities
      ll = "eza -lah";
      cat = "bat";
      grep = "rg";
    };

    initExtra = ''
      # Prompt & Navigation
      eval "$(zoxide init bash)"
      eval "$(starship init bash)"

      # NixOS configuration
      rebuild() {
        sudo nixos-rebuild switch --flake "$HOME/nix-wsl-config#nixos" "$@"
      }

      rebuild-build() {
        nix build "$HOME/nix-wsl-config#nixosConfigurations.nixos.config.system.build.toplevel" --no-link "$@"
      }

      rollback() {
        sudo nixos-rebuild switch --rollback "$@"
      }

      nix-check() {
        nix flake check "$HOME/nix-wsl-config" "$@"
      }

      # Flake management
      update() {
        (
          cd "$HOME/nix-wsl-config" &&
          nix flake update &&
          rebuild
        )
      }

      update-hm() {
        (
          cd "$HOME/nix-wsl-config" &&
          nix flake update home-manager
        )
      }

      update-nixpkgs() {
        (
          cd "$HOME/nix-wsl-config" &&
          nix flake update nixpkgs
        )
      }

      # Repository diagnostics
      dirty() {
        git -C "$HOME/nix-wsl-config" status --short
      }
    '';
  };
}
