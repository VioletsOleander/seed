local map = vim.keymap.set

--- Motions.

-- Goto next/prev visual line.
map({ "n", "x" }, "j", function()
  return vim.v.count == 0 and "gj" or "j"
end, { expr = true, desc = "Goto next visual line if no count is given" })
map({ "n", "x" }, "k", function()
  return vim.v.count == 0 and "gk" or "k"
end, { expr = true, desc = "Goto prev visual line if no count is given" })

-- Goto line start/end.
map({ "n", "x", "o" }, "H", "^", { desc = "Goto line start." })
map({ "n", "x", "o" }, "L", "$", { desc = "Goto line end." })

-- Scroll 25% screen up/down.
map({ "n", "x", "o" }, "<C-y>", function()
  local height = vim.api.nvim_win_get_height(0)
  local count = math.max(1, math.floor(height * 0.25))
  vim.api.nvim_feedkeys(count .. vim.keycode("<C-y>"), "n", false)
end, { desc = "Scroll 25% screen up." })
map({ "n", "x", "o" }, "<C-e>", function()
  local height = vim.api.nvim_win_get_height(0)
  local count = math.max(1, math.floor(height * 0.25))
  vim.api.nvim_feedkeys(count .. vim.keycode("<C-e>"), "n", false)
end, { desc = "Scroll 25% screen down." })

-- Goto surrouding window.
map("n", "<C-k>", "<C-w>k", { desc = "Goto the window above." })
map("n", "<C-j>", "<C-w>j", { desc = "Goto the window below." })
map("n", "<C-h>", "<C-w>h", { desc = "Goto the left window." })
map("n", "<C-l>", "<C-w>l", { desc = "Goto the right window." })

-- Goto alternate buffer.
map("n", "<BS>", "<C-^>", { desc = "Goto the alternate buffer." })

-- Goto tabpage.
map("n", "]t", "gt", { desc = "Goto next tabpage." })
map("n", "[t", "gT", { desc = "Goto previous tabpage." })

-- Close window.
map("n", "<C-c>", "<Cmd>close<CR>", { desc = "Close current window." })

-- Search forward/backward.
map("n", "n", "/<CR>", { silent = true, desc = "Search forward with last searched pattern." })
map("n", "N", "?<CR>", { silent = true, desc = "Search backward with last searched pattern." })

-- Open new tab.
map("n", "<C-t>", "<Cmd>tab split<CR>", { desc = "Open current buffer in new tab." })

-- Open new terminal.

local function open_terminal()
  local api = vim.api

  for _, buf in ipairs(api.nvim_list_bufs()) do
    -- If terminal exist, find it.
    if api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal" then
      -- If terminal is opened in a window, focus to that window.
      for _, win in ipairs(api.nvim_list_wins()) do
        if api.nvim_win_get_buf(win) == buf then
          api.nvim_set_current_win(win)
          return
        end
      end

      -- If terminal is not opened in a window, make a split and focus.
      vim.cmd("vsplit")
      api.nvim_win_set_buf(0, buf)

      return
    end
  end

  -- If terminal not exist, make a split and open it.
  vim.cmd("vsplit +terminal")
end

map("n", "<C-w>t", open_terminal, { desc = "Open terminal." })
map("n", "<C-w><C-t>", open_terminal, { desc = "Open terminal." })

-- Go left/right.
map("i", "<C-g>h", "<Left>", { desc = "Move cursor left." })
map("i", "<C-g><C-h>", "<Left>", { desc = "Move cursor left." })
map("i", "<C-g>l", "<Right>", { desc = "Move cursor right." })
map("i", "<C-g><C-l>", "<Right>", { desc = "Move cursor right." })

--- LSP.

-- Lsp gotos.
map("n", "gd", vim.lsp.buf.definition, { desc = "Goto definition." })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Goto declaration." })
map("n", "gt", vim.lsp.buf.type_definition, { desc = "Goto type definition." })
map("n", "gI", vim.lsp.buf.implementation, { desc = "Goto implementation." })
map("n", "gr", vim.lsp.buf.references, { nowait = true, desc = "Goto references." })
map("n", "<C-w>gd", function()
  vim.cmd.vsplit()
  vim.lsp.buf.definition()
end, { desc = "Goto definition in vsplit" })

-- LSP shows.
map("n", "ga", vim.diagnostic.open_float, { desc = "Show diagnostics" })

-- LSP actions.
map("n", "<Leader>r", vim.lsp.buf.rename, { desc = "Rename symbol" })
map({ "n", "x" }, "<Leader>a", vim.lsp.buf.code_action, { desc = "Code action" })

--- Edit.

-- Accept completion or jump next char.

local jumpable_chars = {
  [")"] = true,
  ["]"] = true,
  ["}"] = true,
  ['"'] = true,
  ["'"] = true,
  ["`"] = true,
  [">"] = true,
  [","] = true,
  [";"] = true,
  ["|"] = true,
  ["$"] = true,
}

map("i", "<Tab>", function()
  if vim.fn.pumvisible() ~= 0 then
    return "<C-y>"
  else
    local cursor_line = vim.api.nvim_get_current_line()
    local cursor_col = vim.api.nvim_win_get_cursor(0)[2]
    local next_char = cursor_line:sub(cursor_col + 1, cursor_col + 1)
    return jumpable_chars[next_char] and "<Right>" or "<Tab>"
  end
end, { expr = true, desc = "Accept completion or jump next char." })

-- Iterate completion items or move up/down.
map("i", "<C-j>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-n>" or "<Down>"
end, { expr = true, desc = "Select next completion or move down one line." })
map("i", "<C-k>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-p>" or "<Up>"
end, { expr = true, desc = "Select previous completion or move up one line." })

-- Iterate completion items.
map("c", "<Tab>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Select next completion item." })
map("c", "<S-Tab>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Select previous completion item." })
map("c", "<C-j>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-n>" or "<C-j>"
end, { expr = true, desc = "Select previous completion." })
map("c", "<C-k>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-p>" or "<C-k>"
end, { expr = true, desc = "Select previous completion." })

-- Copy/Paste.
map({ "n", "v" }, "gy", '"+y', { desc = "Copy to system clipboard." })
map({ "n", "v" }, "gp", '"+p', { desc = "Paste from system clipboard." })

-- Correct spell.
map(
  "i",
  "<C-a>",
  "<C-g>u<Esc>[s1z=`]a<C-g>u",
  { desc = "Correct last spell with the first suggestion." }
)

-- Format line.
-- Using 'Esc + a' makes sure the cursor position will be correctly preserved, while using ':normal' does not.
map("i", "<C-q>", "<C-g>u<Esc>gwwa<C-g>u", { desc = "Format current line." })

-- Indent line.
-- Change it to C-I if the terminal emulator supports CSI u.
map("i", "<C-d>", "<C-f>", { desc = "Indent current line." })

--- Others

-- Clear screen.
map(
  "n",
  "<Leader>d",
  "<Cmd>nohlsearch|call nvim_buf_clear_namespace(0, nvim_create_namespace('nvim.multicursor'), 0, -1)<CR>",
  { desc = "Clear search highlight and multicursor" }
)
map("n", "zz", function()
  vim.cmd("normal! zz")
  vim.cmd("nohlsearch")
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Make cursor line in screen center and clear highlight and multicursor." })

-- Disable middle mouse paste.
map({ "n", "i" }, "<MiddleMouse>", "<Nop>")

-- Insert/Visual/Select mode to normal mode.
-- In CTRL-X CTRL-L mode this will not work because vim does not allow this, which is kind of annoying sometimes.
map({ "i", "v", "c" }, "<C-l>", "<Esc>", { desc = "Switch to normal mode." })

-- Terminal mode to normal mode.
map("n", "<C-q>", "<Nop>", { desc = "Nop." })
map("t", "<C-q>", [[<C-\><C-n>]], { desc = "Switch from terminal mode to normal mode." })

-- Enter
map({ "n", "v", "i", "c" }, "<C-;>", "<CR>", { desc = "Enter" })
