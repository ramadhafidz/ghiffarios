{ ... }:

{
    services.udev.extraRules = ''
        SUBSYSTEM=="drm", KERNEL=="card[0-9]", SUBSYSTEMS=="pci", KERNELS=="0000:01:00.0", SYMLINK+="dri/gpu-nvidia"
        SUBSYSTEM=="drm", KERNEL=="card[0-9]", SUBSYSTEMS=="pci", KERNELS=="0000:00:02.0", SYMLINK+="dri/gpu-intel"

        # Realtek RTL8761BU Bluetooth dongle (0bda:8771): keep USB runtime PM
        # disabled. With autosuspend enabled the adapter times out on HCI
        # commands, then the kernel resets the USB device and reloads firmware.
        ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="8771", TEST=="power/control", ATTR{power/control}="on"
    '';
}
