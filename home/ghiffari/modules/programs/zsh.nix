{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # Additional plugins via oh-my-zsh (prompt handled by starship)
    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "docker"
        "sudo"
        "history-substring-search"
        "npm"
        "python"
        "rust"
        "node"
        "fzf"
        "vi-mode"
        "command-not-found"
      ];
    };

    shellAliases = {
      ls = "eza";
      ll = "eza -la --icons --git";
      tree = "eza --tree --icons";
      cat = "bat";
      lg = "lazygit";
      update = "sudo nixos-rebuild switch --flake ~/Workspace/personal/ghiffarios#ghiffari-workstation";
      g = "git";
      gco = "git checkout";
      gbr = "git branch";
      glog = "git log --oneline --graph --decorate";
    };

    history = {
      size = 10000;
      ignoreDups = true;
      share = true;
      append = true;
    };

    initContent = ''
      # Autorun pokefetch once per interactive shell session
      if [[ -o interactive ]] && [[ -z "$POKEMON_FETCH_RUN" ]]; then
        export POKEMON_FETCH_RUN=1
        pokefetch
      fi

      # SpoofDPI anti-censorship proxy helpers (127.0.0.1:8088)
      proxy-on() {
        export http_proxy="http://127.0.0.1:8088"
        export https_proxy="http://127.0.0.1:8088"
        export all_proxy="http://127.0.0.1:8088"
        export HTTP_PROXY="http://127.0.0.1:8088"
        export HTTPS_PROXY="http://127.0.0.1:8088"
        export ALL_PROXY="http://127.0.0.1:8088"
        echo "Proxy enabled -> http://127.0.0.1:8088"
      }
      proxy-off() {
        unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY
        echo "Proxy disabled"
      }
      proxy-status() {
        if [[ -n "$http_proxy" ]]; then
          echo "Proxy active: $http_proxy"
        else
          echo "Proxy inactive (direct connection)"
        fi
      }
    '';
  };

  # Starship prompt with Nerd Font Symbols preset
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      "$schema" = "https://starship.rs/config-schema.json";

      aws.symbol = " ";
      azure.symbol = " ";
      battery = {
        full_symbol = "󰁹 ";
        charging_symbol = "󰂄 ";
        discharging_symbol = "󰂃 ";
        unknown_symbol = "󰂑 ";
        empty_symbol = "󰂎 ";
      };
      buf.symbol = " ";
      bun.symbol = " ";
      c.symbol = " ";
      cpp.symbol = " ";
      cmake.symbol = " ";
      cobol.symbol = " ";
      conda.symbol = " ";
      container.symbol = " ";
      crystal.symbol = " ";
      dart.symbol = " ";
      deno.symbol = " ";
      direnv.symbol = " ";
      directory.read_only = " 󰌾";
      docker_context.symbol = " ";
      dotnet.symbol = " ";
      elixir.symbol = " ";
      elm.symbol = " ";
      erlang.symbol = " ";
      fennel.symbol = " ";
      fortran.symbol = " ";
      fossil_branch.symbol = " ";
      gcloud.symbol = "󱇶 ";
      gleam.symbol = " ";
      git_branch.symbol = " ";
      git_commit.tag_symbol = "  ";
      golang.symbol = " ";
      gradle.symbol = " ";
      guix_shell.symbol = " ";
      haskell.symbol = " ";
      haxe.symbol = " ";
      helm.symbol = " ";
      hg_branch.symbol = " ";
      hostname.ssh_symbol = " ";
      java.symbol = " ";
      julia.symbol = " ";
      kotlin.symbol = " ";
      kubernetes.symbol = "󱃾 ";
      lua.symbol = " ";
      maven.symbol = " ";
      memory_usage.symbol = "󰍛 ";
      meson.symbol = "󰔷 ";
      mojo.symbol = "󰈸 ";
      nats.symbol = " ";
      netns.symbol = "󰛳 ";
      nim.symbol = " ";
      nix_shell.symbol = " ";
      nodejs.symbol = " ";
      ocaml.symbol = " ";
      odin.symbol = "󰟢 ";
      opa.symbol = " ";
      openstack.symbol = " ";
      os.symbols = {
        AIX = " ";
        AlmaLinux = " ";
        Alpaquita = " ";
        Alpine = " ";
        ALTLinux = " ";
        Amazon = " ";
        Android = " ";
        AOSC = " ";
        Arch = " ";
        Artix = " ";
        Bluefin = " ";
        CachyOS = " ";
        CentOS = " ";
        Debian = " ";
        DragonFly = " ";
        Elementary = " ";
        Emscripten = " ";
        EndeavourOS = " ";
        Fedora = " ";
        FreeBSD = " ";
        Garuda = " ";
        Gentoo = " ";
        HardenedBSD = "󰞌 ";
        Illumos = " ";
        InstantOS = " ";
        Ios = "󰀷 ";
        Kali = " ";
        Linux = " ";
        Mabox = " ";
        Macos = " ";
        Manjaro = " ";
        Mariner = " ";
        MidnightBSD = " ";
        Mint = " ";
        NetBSD = " ";
        NixOS = " ";
        Nobara = " ";
        OpenBSD = " ";
        OpenCloudOS = " ";
        openEuler = " ";
        openSUSE = " ";
        OracleLinux = "󰺡 ";
        PikaOS = " ";
        Pop = " ";
        Raspbian = " ";
        Redhat = "󱄛 ";
        RedHatEnterprise = "󱄛 ";
        Redox = "󰀘 ";
        RockyLinux = " ";
        Solus = " ";
        SUSE = " ";
        Ubuntu = " ";
        Ultramarine = " ";
        Unknown = " ";
        Uos = " ";
        Void = " ";
        Windows = "󰍲 ";
        Zorin = " ";
      };
      package.symbol = "󰏗 ";
      perl.symbol = " ";
      php.symbol = " ";
      pijul_channel.symbol = " ";
      pixi.symbol = "󰏗 ";
      pulumi.symbol = " ";
      purescript.symbol = " ";
      python.symbol = " ";
      raku.symbol = "󱖊 ";
      red.symbol = "󱍼 ";
      rlang.symbol = "󰟔 ";
      ruby.symbol = " ";
      rust.symbol = "󱘗 ";
      scala.symbol = " ";
      shlvl.symbol = "󰹍 ";
      singularity.symbol = " ";
      solidity.symbol = " ";
      spack.symbol = " ";
      status.symbol = " ";
      sudo.symbol = " ";
      swift.symbol = " ";
      terraform.symbol = " ";
      vlang.symbol = " ";
      typst.symbol = " ";
      vagrant.symbol = " ";
      xmake.symbol = " ";
      zig.symbol = " ";
    };
  };

  home.packages = with pkgs; [
    fzf
    zsh-autopair
    zsh-autosuggestions
    zsh-syntax-highlighting
  ];
}