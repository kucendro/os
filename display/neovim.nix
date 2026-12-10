{ config, lib, ... }:
{
  stylix.targets.neovim.pluginColorConfig = lib.mkAfter (
    with config.lib.stylix.colors.withHashtag;
    ''
      vim.api.nvim_set_hl(0, 'DiagnosticWarn', { fg = '${base0A}' })
      vim.api.nvim_set_hl(0, 'DiagnosticFloatingWarn', { fg = '${base0A}', bg = '${base01}' })
      vim.api.nvim_set_hl(0, 'DiagnosticUnderlineWarn', { underline = true, sp = '${base0A}' })
      vim.api.nvim_set_hl(0, 'WarningMsg', { fg = '${base0A}' })
      for _, group in ipairs({ 'Delimiter', '@punctuation.delimiter', '@punctuation.bracket' }) do
        vim.api.nvim_set_hl(0, group, { fg = '${base04}' })
      end
    ''
  );
}
