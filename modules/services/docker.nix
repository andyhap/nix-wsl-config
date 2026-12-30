{ lib, ... }:

# Docker in rootless mode only: the daemon runs as the `docker` *user*
# service under andyhap (no root daemon, no `docker` group, no sudo), with the
# socket at $XDG_RUNTIME_DIR/docker.sock. `docker compose` and `docker buildx`
# come with the package.
#
# Like PostgreSQL/Redis it does not start by itself; use `start-docker`.
# Ports below 1024 can't be published without root, so map them to >= 1024.

{
  virtualisation.docker.rootless = {
    enable = true;

    # Point DOCKER_HOST at the rootless socket in every login shell.
    setSocketVariable = true;

    daemon.settings = {
      # Cap container logs so they don't fill the WSL disk.
      log-driver = "json-file";
      log-opts = {
        max-size = "10m";
        max-file = "3";
      };
    };
  };

  # The module adds it to default.target; with linger on that would start
  # dockerd at every boot.
  systemd.user.services.docker.wantedBy = lib.mkForce [ ];
}
