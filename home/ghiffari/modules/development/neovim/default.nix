{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    plugins = with pkgs.vimPlugins; [
      plenary-nvim
      telescope-nvim
      oil-nvim

      (nvim-treesitter.withPlugins (
        p: with p; [
          nix
          lua
          python
          javascript
          typescript
          rust
          bash
          json
          yaml
          markdown
        ]
      ))

      nvim-lspconfig
      nvim-cmp
      cmp-nvim-lsp
      cmp-buffer
      cmp-path
      luasnip
      cmp_luasnip
      friendly-snippets

      lualine-nvim
      bufferline-nvim
      which-key-nvim
      gitsigns-nvim
      nvim-autopairs
      comment-nvim
      vim-wakatime
    ];

    extraPackages = with pkgs; [
      ripgrep
      fd
      fzf
      wakatime-cli
      nil
      nixfmt
      lua-language-server
      stylua
      pyright
      ruff
      typescript-language-server
      rust-analyzer
      rustfmt
      marksman
    ];

    initLua = builtins.readFile ./config/init.lua;
  };

  xdg.configFile."nvim/lua".source = ./config;
}
