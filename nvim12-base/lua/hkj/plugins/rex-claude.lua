-- :claude (or :Claude) opens Claude Code in a Rex pane to the right of nvim, unless the
-- current Rex tab already has a pane running claude.

local CLAUDE_PROCESS = "claude"
local PANE_RATIO = 25

local function rex(args)
  local result = vim.system(vim.list_extend({ "rex" }, args), { text = true }):wait()
  if result.code ~= 0 then
    return nil, vim.trim(result.stderr ~= "" and result.stderr or result.stdout)
  end
  return result.stdout
end

local function rex_json(args)
  local output, err = rex(args)
  if not output then
    return nil, err
  end
  local ok, decoded = pcall(vim.json.decode, output)
  if not ok then
    return nil, "unexpected output from rex " .. args[1]
  end
  return decoded
end

local function window_of(block_id, blocks)
  for _, block in ipairs(blocks) do
    if block.block_id == block_id then
      return block.window_id
    end
  end
end

local function runs_claude(block_id)
  local process = rex_json({ "block", "call", "-b", block_id, "process" })
  return process ~= nil and process.foreground ~= nil and process.foreground.name == CLAUDE_PROCESS
end

local function find_claude_pane(nvim_block)
  local listing, err = rex_json({ "block", "ls", "--json", "--short=false" })
  if not listing then
    return nil, err
  end
  local window_id = window_of(nvim_block, listing.blocks)
  for _, block in ipairs(listing.blocks) do
    if block.window_id == window_id and block.block_id ~= nvim_block and runs_claude(block.block_id) then
      return block.block_id
    end
  end
end

local function open_claude()
  local nvim_block = vim.env.REX_BLOCK
  if not nvim_block then
    vim.notify(":claude needs nvim to run inside a Rex pane", vim.log.levels.ERROR)
    return
  end

  local existing, err = find_claude_pane(nvim_block)
  if err then
    vim.notify("Could not list Rex panes: " .. err, vim.log.levels.ERROR)
    return
  end
  if existing then
    vim.notify("Claude is already open in this tab")
    return
  end

  local _, split_err = rex({
    "split", "-b", nvim_block,
    "--split=right",
    "--ratio", tostring(PANE_RATIO),
    "--label", "claude",
    "-c", vim.fn.getcwd(),
    "--", CLAUDE_PROCESS,
  })
  if split_err then
    vim.notify("Could not open Claude pane: " .. split_err, vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command("Claude", open_claude, { desc = "Open Claude Code in a Rex pane on the right" })

-- Neovim requires user commands to start with an uppercase letter, so :claude
-- is an abbreviation that expands only when it is the whole command line.
vim.keymap.set("ca", "claude", function()
  return vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "claude" and "Claude" or "claude"
end, { expr = true, desc = "Expand :claude to :Claude" })
