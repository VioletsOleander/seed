-- Directly return if current buffer is for floating window
if vim.bo.buftype == "nofile" then
  -- Before 0.13, 'wrap' was not conceal-aware, so wrapping concealed markdown links looked wrong.
  if vim.fn.has("nvim-0.13") == 0 then
    vim.wo.wrap = false
  end

  return
end

vim.bo.completeopt = "menu,popup"
vim.b.completion = false
