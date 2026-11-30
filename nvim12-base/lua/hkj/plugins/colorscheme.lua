vim.pack.add({
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/rose-pine/neovim",
  { src = "https://github.com/catppuccin/nvim",              name = "catppuccin" },
  { src = "https://github.com/scottmckendry/cyberdream.nvim" },
  { src = "https://github.com/ellisonleao/gruvbox.nvim" },
})

local bg = "#011628"
local bg_dark = "#011423"
local bg_highlight = "#143652"
local bg_search = "#0A64AC"
local bg_visual = "#275378"
local fg = "#CBE0F0"
local fg_dark = "#B4D0E9"
local fg_gutter = "#627E97"
local border = "#547998"

-- Tokyo Night Setup
require("tokyonight").setup({
  style = "night",
  on_colors = function(colors)
    colors.bg = bg
    colors.bg_dark = bg_dark
    colors.bg_float = bg_dark
    colors.bg_highlight = bg_highlight
    colors.bg_popup = bg_dark
    colors.bg_search = bg_search
    colors.bg_sidebar = bg_dark
    colors.bg_statusline = bg_dark
    colors.bg_visual = bg_visual
    colors.border = border
    colors.fg = fg
    colors.fg_dark = fg_dark
    colors.fg_float = fg
    colors.fg_gutter = fg_gutter
    colors.fg_sidebar = fg_dark
  end,
})

-- Rose Pine Setup
require("rose-pine").setup({
  variant = "main", -- main, moon, or dawn
  dark_variant = "main",
  styles = {
    italic = true,
    transparency = false,
  },
  highlight_groups = {
    -- Your custom Visual highlight
    -- "iris" or "gold" work great for contrast in Rose Pine
    Visual = { fg = "#000000", bg = "#BFF5F0", inherit = false },

    -- The other objects you mentioned
    Comment = { fg = "foam", italic = true },
    StatusLine = { fg = "love", bg = "love", blend = 15 },
    VertSplit = { fg = "muted", bg = "muted" },
  },
})


require("catppuccin").setup({
  flavour = "mocha", -- Force mocha
  custom_highlights = function(colors)
    return {
      Visual = { bg = colors.surface2, style = { "bold" } }, -- Custom visual selection
      LineNr = { fg = colors.overlay0 },                     -- Subtle line numbers
    }
  end,
  integrations = {
    cmp = true,
    gitsigns = true,
    nvimtree = true,
    treesitter = true,
  },
})

require("cyberdream").setup({
  variant = "default",
})

-- Gruvbox Setup (Rust: warm orange/brown palette, matches the Rust logo)
require("gruvbox").setup({
  contrast = "hard",
  italic = {
    strings = false,
    comments = true,
  },
})

-- 3. Load the colorscheme per filetype
local theme_by_ft = {
  python          = "tokyonight",
  lua             = "rose-pine",
  java            = "catppuccin",
  typescript      = "cyberdream",
  typescriptreact = "cyberdream",
  javascript      = "cyberdream",
  javascriptreact = "cyberdream",
  css             = "cyberdream",
  html            = "cyberdream",
  rust            = "gruvbox",
  ron             = "gruvbox",
}

local default_theme = "rose-pine"

-- The theme is locked in by the FIRST real file opened in the session and then
-- never changes again. Terminals, nvim-tree, telescope, alpha etc. must not
-- influence it -- they have no meaningful filetype and would otherwise drag the
-- colorscheme back to the default.
local locked = false

local function try_lock_theme()
  if locked then
    return
  end

  -- only real, file-backed buffers count
  if vim.bo.buftype ~= "" then
    return
  end

  local ft = vim.bo.filetype
  if ft == "" then
    return -- filetype not resolved yet; wait for a later event
  end

  locked = true
  vim.cmd.colorscheme(theme_by_ft[ft] or default_theme)
end

-- Start on the default so the dashboard/empty session isn't unstyled.
vim.cmd.colorscheme(default_theme)

vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  callback = try_lock_theme,
})

try_lock_theme()
