{ ... }:

{
  boot.supportedFilesystems = [ "ntfs" ];

  fileSystems."/media/Nexus" = {
    device = "/dev/disk/by-uuid/6EE23427E233F1C7";
    fsType = "ntfs3";
    options = [
      "nosuid"
      "nodev"
      "nofail"
      "x-systemd.automount"
      "x-systemd.device-timeout=5s"
      "uid=1000"
      "gid=100"
      "dmask=022"
      "fmask=133"
      "iocharset=utf8"
      "windows_names"
      "force"
    ];
  };

  fileSystems."/media/Switch" = {
    device = "/dev/disk/by-uuid/1842908842906C6E";
    fsType = "ntfs3";
    options = [
      "nosuid"
      "nodev"
      "nofail"
      "x-systemd.automount"
      "x-systemd.device-timeout=5s"
      "uid=1000"
      "gid=100"
      "dmask=022"
      "fmask=133"
      "iocharset=utf8"
      "windows_names"
      "force"
    ];
  };
}
