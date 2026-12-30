{ pkgs, ... }:

# T3 Code server for this NixOS-WSL environment, reached from the Windows
# T3 Code app through T3 Connect (the Windows WSL backend stays disabled, so
# opening T3 Code on Windows never starts WSL).
#
# Unlike PostgreSQL/Redis this one starts when NixOS starts (`wsl -d NixOS`);
# stop it for a while with `t3-down`, or stop everything with `wsl --shutdown`.
#
# It is a *user* service because T3 runs its agents in the user's systemd
# manager (`systemd-run --user`). The `t3` binary is the standalone CLI in
# ~/.local/bin (official installer, updated with `t3 update`), not a Nix package.

let
  user = "andyhap";

  # Refuse to start while another T3 server uses the same userdata, so two
  # servers never write to the same statev2.sqlite.
  guard = pkgs.writeShellScript "t3-server-guard" ''
    f="$HOME/.t3/userdata/server-runtime.json"
    [ -f "$f" ] || exit 0
    pid=$(${pkgs.gnugrep}/bin/grep -o '"pid":[0-9]*' "$f" | ${pkgs.coreutils}/bin/cut -d: -f2)
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null \
      && ${pkgs.gnugrep}/bin/grep -aq t3 "/proc/$pid/cmdline"; then
      echo "t3-server: another T3 server (PID $pid) is using ~/.t3/userdata; not starting." >&2
      exit 75
    fi
  '';

  # WSL's appendWindowsPath only reaches processes that WSL starts itself, not
  # systemd services, so add PowerShell by hand: T3's keep-awake (Windows sleep
  # inhibitor) runs powershell.exe.
  start = pkgs.writeShellScript "t3-server-start" ''
    export PATH="$PATH:/mnt/c/Windows/System32/WindowsPowerShell/v1.0"
    exec "$HOME/.local/bin/t3" serve --port 3774
  '';
in
{
  # Start the user's systemd manager at boot (and keep it after the terminal
  # closes), so t3-server runs as soon as NixOS starts.
  users.users.${user}.linger = true;

  systemd.user.services.t3-server = {
    description = "T3 Code server (NixOS environment, reached via T3 Connect)";
    wantedBy = [ "default.target" ];
    after = [ "network-online.target" ];
    unitConfig.ConditionUser = user;

    serviceConfig = {
      Type = "simple";
      WorkingDirectory = "%h";
      ExecStartPre = "${guard}";
      # Login shell, so providers and tools get the same PATH as a terminal.
      ExecStart = "${pkgs.bashInteractive}/bin/bash -lc ${start}";
      Restart = "on-failure";
      RestartSec = 5;
      # Exit 75 = guard found another server; do not loop on it.
      RestartPreventExitStatus = 75;
      TimeoutStopSec = 30;
    };
  };
}
