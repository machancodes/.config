-- Moves between nvim windows and Rex panes with the same keys; at nvim's edge
-- focus is handed to Rex. The Rex side lives in ~/.config/rex/init.lua.
vim.pack.add({
  "https://github.com/pankrashin/vim-rex-navigator",
})

-- Focus uses <C-hjkl> instead of the plugin's ⌥⌘+arrows; move, resize and
-- close keep the plugin defaults.
require("vim-rex-navigator").setup({ focus = false })

local maps = {
  { "<C-h>", "RexFocusLeft", "Navigate left (nvim/Rex)" },
  { "<C-j>", "RexFocusDown", "Navigate down (nvim/Rex)" },
  { "<C-k>", "RexFocusUp", "Navigate up (nvim/Rex)" },
  { "<C-l>", "RexFocusRight", "Navigate right (nvim/Rex)" },
}

for _, map in ipairs(maps) do
  local key, cmd, desc = map[1], map[2], map[3]
  vim.keymap.set("n", key, "<cmd>" .. cmd .. "<CR>", {
    desc = desc,
    silent = true,
  })
end
