{ ... }:

# Keep the WSL VM lean: trim things a single-user WSL dev box doesn't use.

{
  # The journal is mmap'd and counted as page cache; keep it small.
  services.journald.settings.Journal = {
    SystemMaxUse = "100M";
    SystemMaxFileSize = "16M";
  };

  # Log crashes, but don't hold a large process's core in memory or on disk.
  systemd.coredump.settings.Coredump = {
    Storage = "none";
    ProcessSizeMax = 0;
  };

  # Only rotates /var/log/{btmp,wtmp}, which barely grow on WSL.
  services.logrotate.enable = false;
}
