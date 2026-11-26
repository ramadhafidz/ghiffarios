{ ... }:

{
    # Automatic Btrfs snapshots for /home (mounted on subvol=home).
    # One-time manual prerequisite before enabling/using snapshots:
    #   sudo btrfs subvolume create /home/.snapshots
    #   sudo chmod 750 /home/.snapshots
    services.snapper = {
        snapshotInterval = "hourly";
        cleanupInterval = "1d";
        persistentTimer = true;

        configs.home = {
            SUBVOLUME = "/home";
            FSTYPE = "btrfs";
            ALLOW_USERS = [ "ghiffari" ];
            TIMELINE_CREATE = true;
            TIMELINE_CLEANUP = true;
            TIMELINE_LIMIT_HOURLY = 5;
            TIMELINE_LIMIT_DAILY = 7;
            TIMELINE_LIMIT_WEEKLY = 4;
            TIMELINE_LIMIT_MONTHLY = 3;
            TIMELINE_LIMIT_QUARTERLY = 0;
            TIMELINE_LIMIT_YEARLY = 0;
        };
    };
}
