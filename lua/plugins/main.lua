return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function(_, opts)
      table.insert(opts.sections.lualine_a, {
        function()
          return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
        end,
      })
    end,
  },

  {
    "folke/snacks.nvim",
    opts = {
      -- picker = {
      --   sources = {
      --     files = { hidden = true, ignored = true },
      --   },
      --   hidden = true, -- for hidden files
      --   ignored = true, -- for .gitignore files
      -- },
      picker = {
        win = {
          input = {
            keys = {
              -- turn off the default (often <A-i> / <M-i>) if you want
              -- ["<a-i>"] = false,
              -- choose your new key(s) here:
              -- ["<a-e>"] = { "toggle_ignored", mode = { "n", "i" } }, -- example
              -- (optional) remap toggle_hidden too:
              ["<a-u>"] = { "toggle_hidden", mode = { "n", "i" } },
            },
          },
        },
      },
      dashboard = { enabled = false },
    },
    keys = {
      {
        "<leader>gs",
        function()
          Snacks.picker.git_status({
            hidden = true, -- for hidden files
            ignored = false, -- for .gitignore files
          })
        end,
        desc = "Git Status",
      },
      { "<leader>sg", LazyVim.pick("live_grep"), desc = "Grep (Root Dir)" },
      -- {
      --   "<leader>sy",
      --   LazyVim.pick("live_grep", { hidden = true, ignored = true }),
      --   desc = "Grep (Root Dir) With Hidden Files",
      -- },
      -- { "<leader>e", "<leader>fe", desc = "Explorer Snacks (root dir)", remap = true },
    },
  },

  {
    "FabijanZulj/blame.nvim",
    lazy = false,
    config = function()
      require("blame").setup({})
    end,
    keys = {
      {
        "<leader>gi",
        function()
          vim.cmd("BlameToggle")
        end,
        desc = "Blame Toggle",
      },
    },
  },

  {
    "gbprod/yanky.nvim",
    keys = {
      { "<leader>y", '"+y', mode = { "v", "x", "n" }, desc = "Yank Text To System Clipboard" },
      { "<leader>p", '"+p', mode = { "v", "x", "n" }, desc = "Paste Text From System Clipboard" },
      {
        "<leader>P",
        function()
          if LazyVim.pick.picker.name == "telescope" then
            require("telescope").extensions.yank_history.yank_history({})
          else
            vim.cmd([[YankyRingHistory]])
          end
        end,
        mode = { "n", "x" },
        desc = "Open Yank History",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = {
          settings = {
            javascript = {
              preferences = {
                importModuleSpecifier = "non-relative",
                -- importModuleSpecifier = "relative",
              },
            },
            typescript = {
              preferences = {
                importModuleSpecifier = "non-relative",
                -- importModuleSpecifier = "relative",
              },
            },
          },
        },
      },
    },
  },

  {
    "chrisgrieser/nvim-various-textobjs",
    event = "VeryLazy",
    opts = {
      keymaps = {
        useDefaults = true,
      },
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs_staged_enable = false,
    },
    keys = {
      {
        "<leader>ghq",
        function()
          local bufname = vim.api.nvim_buf_get_name(0)
          if bufname:match("gitsigns") then
            vim.cmd("q")
          else
            vim.cmd("wincmd p | q")
          end
        end,
        mode = { "n" },
      },
    },
  },

  {
    "akinsho/bufferline.nvim",
    keys = {
      {
        "<C-1>",
        "<cmd>bprevious<cr>",
        mode = { "n" },
        desc = "Prev Buffer",
      },
      {
        "<C-2>",
        function()
          Snacks.bufdelete()
        end,
        mode = { "n" },
        desc = "Delete Buffer",
      },
      {
        "<C-3>",
        "<cmd>bnext<cr>",
        mode = { "n" },
        desc = "Next Buffer",
      },
      {
        "<C-4>",
        function()
          Snacks.bufdelete.other()
          Snacks.bufdelete()
        end,
        mode = { "n" },
        desc = "Clear Buffer",
      },
      {
        "<leader>ba",
        "<Cmd>BufferLineGroupClose ungrouped<CR>",
        mode = { "n" },
        desc = "Delete Non-Pinned Buffers",
      },
    },
  },

  {
    "chrisgrieser/nvim-spider",
    lazy = true,
    opts = {
      skipInsignificantPunctuation = false,
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    keys = {
      { "<M-space>", desc = "Increment Selection" },
      { "<bs>", desc = "Decrement Selection", mode = "x" },
    },
    opts = {
      incremental_selection = {
        enable = true,
        keymaps = {
          init_selection = "<M-space>",
          node_incremental = "<M-space>",
          scope_incremental = false,
          node_decremental = "<bs>",
        },
      },
    },
  },
}
