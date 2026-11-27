{ config, lib, ... }:

{
    imports = [
        ./nh.nix
        ./nix-ld.nix
        ./snapshots.nix
    ];

    time.timeZone = "Asia/Jakarta";
    i18n.defaultLocale = "en_US.UTF-8";

    programs.git.enable = true;
    programs.firefox.enable = true;

    nix.settings.experimental-features = [
        "nix-command"
        "flakes"
    ];

    # Batasi jumlah entri boot di /boot agar partisi EFI tidak penuh
    boot.loader.systemd-boot.configurationLimit = lib.mkDefault 10;

    # Otomatisasi pembersihan storage & deduplikasi file di /nix/store
    nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
    };

    # Pertahankan maksimal 10 generasi sistem terbaru sebelum nix-gc berjalan
    systemd.services.nix-gc.preStart = ''
        ${config.nix.package.out}/bin/nix-env -p /nix/var/nix/profiles/system --delete-generations +10
    '';

    nix.optimise.automatic = true;

    # Pemeliharaan SSD & Filesystem
    services.fstrim = {
        enable = true;
        interval = "weekly";
    };

    services.btrfs.autoScrub = {
        enable = true;
        interval = "monthly";
        fileSystems = [ "/" ];
    };

    nixpkgs.config.allowUnfree = true;
}
