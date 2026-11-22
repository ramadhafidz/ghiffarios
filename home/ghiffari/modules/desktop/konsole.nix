{ ... }:

{
    # Moonfly color scheme (bluz71/vim-moonfly-colors)
    home.file.".local/share/konsole/Moonfly.colorscheme".text = ''
[General]
Description=Moonfly
Opacity=1
Wallpaper=

[Background]
Color=8,8,8

[BackgroundFaint]
Color=8,8,8

[BackgroundIntense]
Color=8,8,8

[Foreground]
Color=189,189,189

[ForegroundFaint]
Color=117,117,117

[ForegroundIntense]
Bold=true
Color=238,238,238

[Color0]
Color=50,52,55

[Color0Faint]
Color=33,34,36

[Color0Intense]
Color=148,148,148

[Color1]
Color=255,93,93

[Color1Faint]
Color=156,59,59

[Color1Intense]
Color=255,81,137

[Color2]
Color=140,200,95

[Color2Faint]
Color=87,123,60

[Color2Intense]
Color=54,198,146

[Color3]
Color=227,199,138

[Color3Faint]
Color=139,123,86

[Color3Intense]
Color=198,198,132

[Color4]
Color=128,160,255

[Color4Faint]
Color=80,99,156

[Color4Intense]
Color=116,178,255

[Color5]
Color=207,135,232

[Color5Faint]
Color=127,84,142

[Color5Intense]
Color=174,129,255

[Color6]
Color=121,218,200

[Color6Faint]
Color=76,134,123

[Color6Intense]
Color=133,220,133

[Color7]
Color=198,198,198

[Color7Faint]
Color=122,122,122

[Color7Intense]
Color=228,228,228
    '';

    # Breeze Transparent color scheme preserved as fallback
    home.file.".local/share/konsole/BreezeTransparent.colorscheme".text = ''
[General]
Description=Breeze Transparent

[Background]
Color=42,46,50

[BackgroundFaint]
Color=42,46,50

[BackgroundIntense]
Color=42,46,50

[Foreground]
Color=252,252,252

[ForegroundFaint]
Color=175,176,179

[ForegroundIntense]
Color=255,255,255
    '';

    # Konsole profile using JetBrains Mono Nerd Font and Moonfly color scheme
    home.file.".local/share/konsole/JetbrainsMono.profile".text = ''
[General]
Name=JetbrainsMono

[Appearance]
ColorScheme=Moonfly
Font=JetBrainsMono Nerd Font,11,-1,5,50,0,0,0,0,0
UseEffects=true
    '';

    # Default profile: Hurmit Nerd Font Mono, blinking animated cursor, Moonfly color scheme
    home.file.".local/share/konsole/ghiffari.profile" = {
        force = true;
        text = ''
[Appearance]
ColorScheme=Moonfly
Font=Hurmit Nerd Font Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0

[Cursor Options]
CursorColor=142,142,142
CursorShape=1
UseCustomCursorColor=true

[General]
Name=ghiffari
Parent=FALLBACK/

[Terminal Features]
AnimatingCursorEnabled=true
BlinkingCursorEnabled=true
        '';
    };

    home.file.".config/konsolerc".text = ''
[General]
ConfigVersion=1

[UiSettings]
ColorScheme=Moonfly

[Desktop Entry]
DefaultProfile=ghiffari.profile
    '';
}
