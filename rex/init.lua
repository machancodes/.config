-- Migrated from tmux (~/.config/tmux/tmux.conf), prefix ctrl+b
rex.bind("ctrl+b>r", "client.config.reload")
-- Send ctrl+b through to programs that use it themselves
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
