-- Migrated from tmux (~/.config/tmux/tmux.conf), prefix ctrl+b
rex.bind("ctrl+b>r", "client.config.reload")
-- Send ctrl+b through to programs that use it themselves
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- vim-rex-navigator: same keys move between nvim windows and Rex panes.
-- The plugin is installed by nvim's vim.pack (NVIM_APPNAME=nvim12-base).
package.path = os.getenv("HOME")
  .. "/.local/share/nvim12-base/site/pack/core/opt/vim-rex-navigator/rex/?.lua;"
  .. package.path

require("vim-rex-navigator").setup({
  focus_left = "ctrl+h",
  focus_down = "ctrl+j",
  focus_up = "ctrl+k",
  focus_right = "ctrl+l",
})
