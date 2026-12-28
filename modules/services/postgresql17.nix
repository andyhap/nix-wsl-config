{ pkgs, ... }:

# PostgreSQL 17 next to the PostgreSQL 18 from ./postgresql.nix, for projects
# whose servers still run 17 (nusawarga). Port 5433, data in
# ~/.local/share/postgresql/17, created on the first start.
#
# `services.postgresql` can only run one version, so this one is a *user*
# service: no sudo, and `andyhap` is the superuser through the local socket.
# Like PostgreSQL 18 it does not start by itself; use `start-pg-17`.

let
  user = "andyhap";
  port = 5433;

  postgresql = pkgs.postgresql_17;

  hba = pkgs.writeText "postgresql-17-pg_hba.conf" ''
    local all ${user} peer
    local all all scram-sha-256
    host all all 127.0.0.1/32 scram-sha-256
    host all all ::1/128 scram-sha-256
  '';

  config = pkgs.writeText "postgresql-17.conf" ''
    port = ${toString port}
    listen_addresses = 'localhost'
    hba_file = '${hba}'

    password_encryption = 'scram-sha-256'
    timezone = 'Asia/Jakarta'
    log_timezone = 'Asia/Jakarta'

    logging_collector = off
    log_min_duration_statement = 1000
    log_line_prefix = '%m [%p] %u@%d '

    max_connections = 100
  '';

  init = pkgs.writeShellScript "postgresql-17-init" ''
    set -eu
    data="$1"
    [ -s "$data/PG_VERSION" ] && exit 0
    ${pkgs.coreutils}/bin/mkdir -p "$data"
    ${pkgs.coreutils}/bin/chmod 700 "$data"
    ${postgresql}/bin/initdb -D "$data" -U ${user} \
      --encoding=UTF8 --locale=en_US.UTF-8 --auth=scram-sha-256 --auth-local=peer
  '';
in
{
  systemd.user.services.postgresql-17 = {
    description = "PostgreSQL 17 (on demand, localhost:${toString port})";
    unitConfig.ConditionUser = user;

    serviceConfig = {
      Type = "notify";
      RuntimeDirectory = "postgresql-17";
      ExecStartPre = "${init} %h/.local/share/postgresql/17";
      ExecStart = "${postgresql}/bin/postgres -D %h/.local/share/postgresql/17 -c config_file=${config} -c unix_socket_directories=%t/postgresql-17";
      ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
      KillMode = "mixed";
      KillSignal = "SIGINT";
      TimeoutStartSec = 120;
      TimeoutStopSec = 60;
    };
  };
}
