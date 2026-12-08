{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Godot Engine (Latest 4.x)
    godot_4       # Standard Godot 4 (GDScript, C++)
    godot_4-mono  # Godot 4 Mono edition (full C# / .NET 8 support)

    # Unity Engine (Official Hub)
    # Include libtinfo (real SONAME libtinfo.so.6 for UnityShaderCompiler/libdxcompiler.so;
    # ncurses only symlinks it to libncursesw.so.6 which ldconfig skips in FHS env)
    # and ocl-icd (libOpenCL.so.1 for libRadeonRays.so).
    (unityhub.override {
      extraLibs =
        pkgs: with pkgs; [
          libtinfo
          ocl-icd
        ];
    })
  ];
}
