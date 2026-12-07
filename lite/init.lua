vim.g.mapleader = " "
vim.g.maplocalleader = ","
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local rg = vim.fn.executable("rg") == 1
local opt = {
  number = true,
  relativenumber = true,
  expandtab = true,
  shiftwidth = 2,
  tabstop = 2,
  shiftround = true,
  ignorecase = true,
  smartcase = true,
  incsearch = true,
  undofile = true,
  swapfile = false,
  clipboard = "unnamed",
  splitbelow = true,
  splitright = false,
  cursorline = true,
  termguicolors = true,
  wrap = false,
  timeoutlen = 300,
  updatetime = 50,
  confirm = true,
  signcolumn = "yes",
  scrolloff = 0,
  laststatus = 3,
  background = "dark",
  belloff = "all",
  mouse = "a",
  hidden = true,
  cmdheight = 1,
  grepprg = rg and "rg --vimgrep --no-heading" or vim.o.grepprg,
  grepformat = rg and "%f:%l:%c:%m,%f:%l:%m" or vim.o.grepformat,
}

vim.tbl_map(function(key)
  vim.opt[key] = opt[key]
end, vim.tbl_keys(opt))

local root = vim.fn.stdpath("data") .. "/site/pack/lite/start"
local plugins = {
  ["snacks.nvim"] = "https://github.com/folke/snacks.nvim",
  ["mini.files"] = "https://github.com/nvim-mini/mini.files",
}

vim.fn.mkdir(root, "p")

local install = function(name)
  local path = root .. "/" .. name
  local missing = vim.fn.isdirectory(path) == 0
  if missing then
    vim.fn.system({ "git", "clone", "--depth=1", "--filter=blob:none", plugins[name], path })
  end
  if missing and vim.v.shell_error ~= 0 then
    error(name .. " clone failed")
  end
  vim.opt.runtimepath:remove(path)
  vim.opt.runtimepath:prepend(path)
end

vim.tbl_map(install, vim.tbl_keys(plugins))

local snacks = require("snacks")
local files = require("mini.files")

snacks.setup({ picker = {} })
files.setup()

local quit = function()
  local normal = vim.tbl_filter(function(win)
    return vim.api.nvim_win_get_config(win).relative == ""
  end, vim.api.nvim_tabpage_list_wins(0))
  local many = #vim.fn.getbufinfo({ buflisted = 1 }) > 1
  vim.cmd(#normal > 1 and "close" or many and "bdelete" or "q")
end

local toggle_files = function()
  return files.close() or files.open(vim.api.nvim_buf_get_name(0), false)
end

local map = function(t)
  local mode, lhs, rhs, desc = unpack(t)
  vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true, noremap = true })
end

local pick = function(src, opts)
  return function()
    snacks.picker[src](opts)
  end
end

vim.tbl_map(map, {
  { "n", "<M-s>", "<cmd>w<cr>", "save" },
  { "n", "<M-q>", quit, "close" },
  { "n", "<M-Q>", "<cmd>qa<cr>", "quit" },
  { "n", "<M-j>", "<cmd>bp<cr>", "prev buf" },
  { "n", "<M-k>", "<cmd>bn<cr>", "next buf" },
  { "n", "<M-x>", "<cmd>bd<cr>", "delete buf" },
  { "n", "<M-f>", pick("files"), "files" },
  { "n", "<C-p>", pick("files"), "files" },
  { "n", "<M-g>", pick("grep", { root = false }), "grep" },
  { "n", "<M-o>", pick("recent"), "recent" },
  { "n", "<M-r>", pick("resume"), "resume" },
  { "n", "<leader>e", toggle_files, "files" },
  { { "n", "i" }, "<esc>", "<cmd>noh<cr><esc>", "clear hl" },
  { "n", "Y", "y$", "yank eol" },
  { "n", "n", "nzzzv", "next" },
  { "n", "N", "Nzzzv", "prev" },
  { "v", "<", "<gv", "indent less" },
  { "v", ">", ">gv", "indent more" },
  { "v", "<M-y>", '"+y', "yank sys" },
  { "n", "<M-y>", '"+y$', "yank eol sys" },
  { "i", "<M-p>", '<esc>"+p', "paste sys" },
})
