{
  pkgs,
  inputs,
  system,
  ...
}:
{
  imports = [
    ./neo-tree.nix
    # ./cmp.nix
    ./lsp.nix
    ./jdtls.nix
    ./none-ls.nix
    ./toggleterm.nix
    ./blink.nix
    ./claude.nix
  ];

  programs.nixvim = {
    plugins = {
      ccc = {
        enable = true;
        settings.highlighter = {
          auto_enable = true;
        };
      };
      persistence.enable = true;
      # tailwind-tools.enable = true;
      # java = {
      #   enable = true;
      #   package = pkgs.vimPlugins.nvim-java;
      # };
      comment = {
        enable = true;
        settings = {
          opleader.line = "<leader>/";
          toggler.line = "<leader>/";
        };
      };
      gitsigns.enable = true;
      rustaceanvim.enable = true;

      notify = {
        enable = true;
        settings.level = "warn";
      };
      fidget = {
        enable = true;
        settings = {
          progress.display.done_ttl = 1;
        };
      };
      aerial = {
        enable = true;
      };
      dropbar = {
        enable = true;
        settings = {
          icons.ui.bar = {
            separator = " > ";
          };
        };
      };
      nvim-autopairs.enable = true;
      lualine = {
        enable = true;
        settings.options = {
          disabled_filetypes = [ "NvimTree" ];
          globalstatus = true;
        };
      };
      luasnip.enable = true;
      lazygit.enable = true;
      telescope.enable = true;
      which-key.enable = true;
      web-devicons.enable = true;
      bufferline = {
        enable = true;
        settings.options = {
          offsets = [
            {
              filetype = "neo-tree";
              text = "File Explorer";
              highlight = "Directory";
              padding = 1;
            }
          ];
        };
      };
      treesitter = {
        enable = true;
        settings.indent.enable = true;
        settings.highlight.enable = true;
        grammarPackages = pkgs.vimPlugins.nvim-treesitter.allGrammars ++ [
          # inputs.tree-sitter-flatbuffers.packages.${system}.default
          (pkgs.tree-sitter.buildGrammar {
            language = "melt";
            version = "0.1.0+${inputs.tree-sitter-melt.shortRev or "dirty"}";
            src = inputs.tree-sitter-melt;
          })
        ];
        languageRegister.flatbuffers = "fbs";
        luaConfig.post = ''
          	  vim.filetype.add({
          	    extension = {
          	      fbs = "flatbuffers",
          	      melt = "melt",
          	    },
          	  })
          	'';
      };
      neoscroll.enable = true;
      toggleterm.enable = true;
      todo-comments.enable = true;
      trouble.enable = true;
    };
  };
}
