{inputs, ...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {pkgs, config, ...}: {
    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      version.enableNixpkgsReleaseCheck = false;
      # Keep following this flake's nixpkgs, but make that explicit so Nixvim
      # doesn't warn about its own pinned nixpkgs being overridden by `follows`.
      nixpkgs.source = inputs.nixpkgs.outPath;

      opts = {
        number = true;
        relativenumber = true;
        autoindent = true;
        tabstop = 4;
        shiftwidth = 4;
        softtabstop = 4;
        ignorecase = true;
        ttyfast = true;
        termguicolors = true;
        expandtab = true;
        cmdheight = 0;
      };

      globals.mapleader = " ";

      keymaps = [
        {
          key = "<F2>";
          action = ":NvimTreeToggle<CR>";
          options.silent = true;
        }
      ];

      plugins = {
        nvim-tree.enable = true;
        gitsigns.enable = true;
        comment.enable = true;
        lualine = {
          enable = true;
          settings.options.disabled_filetypes.statusline = ["NvimTree"];
        };
        colorizer.enable = true;
        nvim-autopairs.enable = true;
        indent-blankline.enable = true;
        treesitter.enable = true;
        luasnip.enable = true;
        cmp = {
          enable = true;
          settings.sources = [
            {name = "nvim_lsp";}
            {name = "luasnip";}
            {name = "buffer";}
          ];
        };
      };

      lsp = {
        servers = {
          pyright.enable = true;
          ts_ls.enable = true;
          rust_analyzer.enable = true;
          nil_ls.enable = true;
          clangd.enable = true;
        };
      };

      # Custom autocmds and mappings kept from the old hand-written config.
      extraConfigLua = ''
        vim.cmd('syntax on')

        vim.api.nvim_create_autocmd("FileType", {
          pattern = "nix",
          callback = function()
            vim.bo.expandtab = true
            vim.bo.shiftwidth = 2
            vim.bo.tabstop = 2
            vim.bo.softtabstop = 2
          end,
        })

        vim.api.nvim_create_autocmd('TextYankPost', {
          desc = 'Highlight when yanking (copying) text',
          group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
          callback = function()
            vim.highlight.on_yank()
          end,
        })

        vim.keymap.set('n', '<space>e', vim.diagnostic.open_float)
        vim.keymap.set('n', '[d', vim.diagnostic.goto_prev)
        vim.keymap.set('n', ']d', vim.diagnostic.goto_next)
        vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist)

        vim.api.nvim_create_autocmd('LspAttach', {
          group = vim.api.nvim_create_augroup('UserLspConfig', {}),
          callback = function(ev)
            local opts = { buffer = ev.buf }
            vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
            vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
            vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
            vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
            vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
            vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, opts)
            vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, opts)
            vim.keymap.set('n', '<space>D', vim.lsp.buf.type_definition, opts)
            vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, opts)
            vim.keymap.set({ 'n', 'v' }, '<space>ca', vim.lsp.buf.code_action, opts)
            vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
            vim.keymap.set('n', '<space>f', function()
              vim.lsp.buf.format({ async = true })
            end, opts)
          end,
        })

        if vim.g.neovide then
          vim.g.neovide_transparency = ${toString config.stylix.opacity.applications}
        end
      '';
    };

    home.packages = with pkgs; [
      pyright
      typescript-language-server
      rust-analyzer
      nil
      cargo
      clang-tools
    ];
  };
}
