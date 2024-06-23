{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {pkgs, ...}: {
    programs.neovim = {
      enable = true;
      defaultEditor = true;

      extraLuaConfig = ''
          vim.cmd('syntax on')

          vim.wo.number = true
          vim.wo.relativenumber = true

          vim.bo.autoindent = true

          vim.bo.tabstop = 4

          vim.o.ignorecase = true

          vim.o.ttyfast = true

          vim.o.termguicolors = true

          vim.bo.expandtab = true

          vim.o.cmdheight = 0
          vim.cmd.colorscheme "catppuccin"

          require('nvim-tree').setup {
            tab = { sync = { open = true, close = true, ignore = {} } },
          }

          require('Comment').setup()

          require('lualine').setup {
            options = {
              theme = "catppuccin",
              disabled_filetypes = {
                statusline = {"NvimTree"},
              },
            },
          }

          require'colorizer'.setup {
            filetypes = {
              '*',
            },
          }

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

          require("nvim-autopairs").setup {}
          require("ibl").setup {}

          local function open_nvim_tree()
            -- open the tree
            require("nvim-tree.api").tree.open()
          end

          -- vim.api.nvim_create_autocmd("VimEnter", { callback = open_nvim_tree })
          -- vim.api.nvim_create_autocmd("TabEnter", { callback = open_nvim_tree })

          vim.api.nvim_set_keymap('n', '<F2>', ':NvimTreeToggle<CR>', { noremap = true, silent = true })

          if vim.g.neovide then
            vim.o.guifont = "iosevka Nerd Font:h12"
            vim.g.neovide_transparency = 0.9
          end
      '';

      plugins = with pkgs.vimPlugins; [
        catppuccin-nvim
        nvim-tree-lua
        nvim-web-devicons
        barbar-nvim
        lualine-nvim
        nvim-colorizer-lua
        nvim-autopairs
        comment-nvim
        indent-blankline-nvim
        nvim-treesitter.withAllGrammars
      ];
    };
  };
}
