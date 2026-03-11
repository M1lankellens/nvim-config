-- ===========================================
-- 🌿 HEXADE IDE FINAL (for Neovim ≥0.10 + LSP v3)
-- ===========================================

vim.g.mapleader = " "

-- ===========================================
-- 🔌 Lazy.nvim bootstrap
-- ===========================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ===========================================
-- 📦 Plugins
-- ===========================================
require("lazy").setup({
  { "nvim-lua/plenary.nvim" },
  { "nvim-tree/nvim-tree.lua" },
  { "nvim-tree/nvim-web-devicons" },
  { "nvim-lualine/lualine.nvim" },
  { "lewis6991/gitsigns.nvim" },
  { "folke/which-key.nvim" },
  { "catppuccin/nvim", name = "catppuccin", priority = 1000 },
  { "nvim-telescope/telescope.nvim", branch = "0.1.x" },
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },
  { "williamboman/mason.nvim" },
  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },
  { "L3MON4D3/LuaSnip" },
  { "saadparwaiz1/cmp_luasnip" },
  { "stevearc/conform.nvim" },
  { "windwp/nvim-autopairs" },
  { "akinsho/toggleterm.nvim", version = "*" },
})

-- ===========================================
-- 🎨 Theme & UI
-- ===========================================
require("catppuccin").setup({
  flavour = "macchiato",
  integrations = { treesitter = true, gitsigns = true, nvimtree = true },
})
vim.cmd.colorscheme("catppuccin")

require("lualine").setup({ options = { theme = "catppuccin" } })
require("nvim-tree").setup()
require("which-key").setup()
require("gitsigns").setup()

-- ===========================================
-- ⚙️ Editor Settings
-- ===========================================
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.cursorline = true
vim.opt.termguicolors = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.smartindent = false
vim.opt.autoindent = true
vim.opt.clipboard = "unnamedplus"
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"

-- ===========================================
-- 🧠 Keymaps
-- ===========================================
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

map("n", "<leader>e", ":NvimTreeToggle<CR>", opts)
local builtin = require("telescope.builtin")
map("n", "<leader>ff", builtin.find_files, {})
map("n", "<leader>fg", builtin.live_grep, {})
map("n", "<leader>fb", builtin.buffers, {})
map("n", "<leader>w", ":w<CR>", opts)
map("n", "<leader>q", ":q<CR>", opts)

-- Custom inserts
map("i", "qq", "{")
map("i", "ff", "}")
map("i", "ss", "[")
map("i", "dd", "]")
map("i", "cc", "\\")
map("i", "ww", "|")

require("toggleterm").setup({
  size = 12,
  open_mapping = [[<C-t>]],
  direction = "float",
})
map("n", "<leader>t", ":ToggleTerm<CR>", opts)

-- ===========================================
-- 🧬 LSP Setup (Neovim 0.10 native)
-- ===========================================
require("mason").setup()

-- Setup function for modern LSP
local start_lsp = function(server, cmd)
  vim.lsp.start({
    name = server,
    cmd = cmd,
    root_dir = vim.fs.root(0, { ".git", "compile_commands.json", "Makefile" }),
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
    on_attach = function(_, bufnr)
      local buf = function(mode, lhs, rhs)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true })
      end
      buf("n", "K", vim.lsp.buf.hover)
      buf("n", "gd", vim.lsp.buf.definition)
      buf("n", "gr", vim.lsp.buf.references)
      buf("n", "gi", vim.lsp.buf.implementation)
      buf("n", "<leader>rn", vim.lsp.buf.rename)
      buf("n", "<leader>ca", vim.lsp.buf.code_action)
    end,
  })
end

-- Start main language servers
start_lsp("clangd", { "clangd" })
start_lsp("lua_ls", { "lua-language-server" })
start_lsp("pyright", { "pyright-langserver", "--stdio" })
start_lsp("tsserver", { "typescript-language-server", "--stdio" })

-- ===========================================
-- ⚡ Completion
-- ===========================================
local cmp = require("cmp")
local luasnip = require("luasnip")
require("nvim-autopairs").setup()

cmp.setup({
  snippet = {
    expand = function(args) luasnip.lsp_expand(args.body) end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
  }),
})

-- ===========================================
-- 🧹 Formatter
-- ===========================================
require("conform").setup({
  formatters_by_ft = {
    c = { "clang_format" },
    cpp = { "clang_format" },
    lua = { "stylua" },
    python = { "black" },
    javascript = { "prettier" },
    typescript = { "prettier" },
  },
})
map("n", "<leader>f", function() require("conform").format({ async = true }) end)

-- ===========================================
-- 🌳 Treesitter
-- ===========================================
require("nvim-treesitter.configs").setup({
  ensure_installed = { "c", "cpp", "lua", "python", "javascript", "html", "css", "json" },
  highlight = { enable = true },
  indent = { enable = true },
})

