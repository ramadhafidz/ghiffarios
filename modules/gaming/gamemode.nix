{ ... }:

{
  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;          # Prioritaskan game process (-10 nice value)
        desiredgov = "performance";
        defaultgov = "powersave";
        igpu_desiredgov = "powersave";
      };
      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 0;       # NVIDIA GPU
      };
    };
  };
}
