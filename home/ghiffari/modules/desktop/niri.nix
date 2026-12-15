{ pkgs, ... }:

{
  # programs.niri.enable in nixpkgs does not bundle xwayland-satellite, so keep
  # it here for XWayland support in Niri, along with slurp for Wayland region
  # selection (used by niri-dots-shell screen recording).
  home.packages = with pkgs; [
    xwayland-satellite
    slurp
  ];

  # Prevent Plasma-oriented tray daemons from auto-starting in Niri while
  # preserving their full upstream .desktop definitions for Plasma 6.
  xdg.configFile."autostart/blueman.desktop".text = ''
    ${builtins.readFile "${pkgs.blueman}/etc/xdg/autostart/blueman.desktop"}
    NotShowIn=niri;
  '';

  xdg.configFile."autostart/org.kde.kdeconnect.daemon.desktop".text = ''
    ${builtins.readFile "${pkgs.kdePackages.kdeconnect-kde}/etc/xdg/autostart/org.kde.kdeconnect.daemon.desktop"}
    NotShowIn=niri;
  '';

  # Niri sets XDG_CURRENT_DESKTOP=niri. These desktop-specific associations
  # keep Niri's defaults separate from Plasma's.
  xdg.configFile."niri-mimeapps.list".text = ''
    [Default Applications]
    inode/directory=thunar.desktop;
    x-scheme-handler/http=zen.desktop;
    x-scheme-handler/https=zen.desktop;
    text/html=zen.desktop;
    application/xhtml+xml=zen.desktop;
  '';

  xdg.configFile."niri/config.kdl".text = ''
    input {
        keyboard {
            xkb {
                layout "us"
            }
        }

        touchpad {
            tap
            natural-scroll
        }
    }

    layout {
        gaps 12
        center-focused-column "always"

        struts {
            left 8
            right 8
        }

        preset-column-widths {
            proportion 0.33333
            proportion 0.5
            proportion 0.66667
        }

        default-column-width { proportion 0.5; }

        focus-ring {
            width 2
            active-gradient from="#7aa2f7" to="#bb9af7" angle=45
            inactive-color "#565f89"
        }

        border {
            off
        }
    }

    prefer-no-csd

    screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

    window-rule {
        geometry-corner-radius 12
        clip-to-geometry true
    }

    // Niri 26.04 does not support `match is-fullscreen=true`; disable clipping
    // for common fullscreen game windows so direct scanout is not blocked.
    // Gaming rules (12 Des 2026): Steam games kept failing to get past loading
    // screens in Niri while the same games worked in Plasma Wayland. Likely
    // causes: Niri stops redrawing unfocused/invisible windows (frame callback
    // stall) and tiling forced game windows (1366x768) into a half-width column.
    // open-floating + open-fullscreen stop the forced resize and keep the game
    // visible/focused so it keeps receiving frame callbacks.
    // NOTE: `offscreen-fps` would be the direct fix for the frame callback
    // stall, but it is only available in the NEXT niri release after 26.04
    // (verified 12 Des 2026: niri 26.04 `niri validate` rejects it, wiki says
    // "Since: next release"). Re-add `offscreen-fps 5` here after upgrading
    // niri past 26.04. Until then, Gamescope is the fallback if games still
    // freeze when unfocused.
    window-rule {
        match app-id=r#"^steam_app_|^gamescope$"#
        geometry-corner-radius 0
        clip-to-geometry false
        open-floating true
        open-fullscreen true
    }

    window-rule {
        match app-id=r#"firefox$"# title="^Picture-in-Picture$"
        open-floating true
    }

    binds {
        Mod+Shift+Slash { show-hotkey-overlay; }

        Mod+Return hotkey-overlay-title="Open Terminal: kitty" { spawn "kitty"; }
        Mod+E hotkey-overlay-title="Open File Manager: Thunar" { spawn "thunar"; }
        Mod+Space hotkey-overlay-title="Run Launcher: krunner" { spawn "krunner"; }
        Mod+D { spawn "niri-dots-shell" "ipc" "call" "shortcut_launcher" "trigger"; }

        Mod+Q repeat=false { close-window; }
        Mod+O repeat=false { toggle-overview; }

        Mod+V { toggle-window-floating; }
        Mod+Shift+V { switch-focus-between-floating-and-tiling; }
        Mod+F { fullscreen-window; }
        Mod+M { maximize-column; }
        Mod+R { switch-preset-column-width; }
        Mod+C { center-column; }

        Mod+Left  { focus-column-left; }
        Mod+Down  { focus-window-down; }
        Mod+Up    { focus-window-up; }
        Mod+Right { focus-column-right; }
        Mod+H     { focus-column-left; }
        Mod+J     { focus-window-down; }
        Mod+K     { focus-window-up; }
        Mod+L     { focus-column-right; }

        Mod+Ctrl+Left  { move-column-left; }
        Mod+Ctrl+Down  { move-window-down; }
        Mod+Ctrl+Up    { move-window-up; }
        Mod+Ctrl+Right { move-column-right; }
        Mod+Ctrl+H     { move-column-left; }
        Mod+Ctrl+J     { move-window-down; }
        Mod+Ctrl+K     { move-window-up; }
        Mod+Ctrl+L     { move-column-right; }

        Mod+Home { focus-column-first; }
        Mod+End  { focus-column-last; }
        Mod+Ctrl+Home { move-column-to-first; }
        Mod+Ctrl+End  { move-column-to-last; }

        Mod+Page_Down { focus-workspace-down; }
        Mod+Page_Up   { focus-workspace-up; }
        Mod+U         { focus-workspace-down; }
        Mod+I         { focus-workspace-up; }
        Mod+Ctrl+Page_Down { move-column-to-workspace-down; }
        Mod+Ctrl+Page_Up   { move-column-to-workspace-up; }
        Mod+Ctrl+U         { move-column-to-workspace-down; }
        Mod+Ctrl+I         { move-column-to-workspace-up; }

        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+5 { focus-workspace 5; }
        Mod+6 { focus-workspace 6; }
        Mod+7 { focus-workspace 7; }
        Mod+8 { focus-workspace 8; }
        Mod+9 { focus-workspace 9; }

        Mod+Shift+1 { move-column-to-workspace 1; }
        Mod+Shift+2 { move-column-to-workspace 2; }
        Mod+Shift+3 { move-column-to-workspace 3; }
        Mod+Shift+4 { move-column-to-workspace 4; }
        Mod+Shift+5 { move-column-to-workspace 5; }
        Mod+Shift+6 { move-column-to-workspace 6; }
        Mod+Shift+7 { move-column-to-workspace 7; }
        Mod+Shift+8 { move-column-to-workspace 8; }
        Mod+Shift+9 { move-column-to-workspace 9; }

        Mod+BracketLeft  { consume-or-expel-window-left; }
        Mod+BracketRight { consume-or-expel-window-right; }
        Mod+Minus { set-column-width "-10%"; }
        Mod+Equal { set-column-width "+10%"; }
        Mod+Shift+Minus { set-window-height "-10%"; }
        Mod+Shift+Equal { set-window-height "+10%"; }

        XF86AudioRaiseVolume allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.1+" "-l" "1.0"; }
        XF86AudioLowerVolume allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.1-"; }
        XF86AudioMute        allow-when-locked=true { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }
        XF86AudioMicMute     allow-when-locked=true { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle"; }

        XF86AudioPlay allow-when-locked=true { spawn "playerctl" "play-pause"; }
        XF86AudioStop allow-when-locked=true { spawn "playerctl" "stop"; }
        XF86AudioPrev allow-when-locked=true { spawn "playerctl" "previous"; }
        XF86AudioNext allow-when-locked=true { spawn "playerctl" "next"; }

        XF86MonBrightnessUp   allow-when-locked=true { spawn "brightnessctl" "--class=backlight" "set" "+10%"; }
        XF86MonBrightnessDown allow-when-locked=true { spawn "brightnessctl" "--class=backlight" "set" "10%-"; }

        Print      { screenshot; }
        Ctrl+Print { screenshot-screen; }
        Alt+Print  { screenshot-window; }

        Mod+Escape allow-inhibiting=false { toggle-keyboard-shortcuts-inhibit; }
        Mod+Shift+E { quit; }
        Mod+Shift+P { power-off-monitors; }
    }
  '';
}
