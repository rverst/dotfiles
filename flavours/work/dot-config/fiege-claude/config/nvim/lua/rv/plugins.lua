-- Plugin setup. Plugins are installed by vim.pack.add in init.lua; each block
-- runs isolated so one missing plugin doesn't take the rest down.

local map = vim.keymap.set

local function setup(name, fn)
  local ok, err = pcall(fn)
  if not ok then
    vim.notify(string.format('[%s] %s', name, err), vim.log.levels.ERROR)
  end
end

-- https://github.com/catppuccin/nvim
setup('catppuccin', function()
  vim.cmd.colorscheme('catppuccin-mocha')
end)

-- https://github.com/folke/snacks.nvim
setup('snacks', function()
  local v = vim.version()
  local version = string.format('v%d.%d.%d', v.major, v.minor, v.patch)

  require('snacks').setup({
    animate = { enabled = true },
    bigfile = { enabled = true },
    dashboard = {
      preset = {
        header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
                                           ]] .. version,
      },
      sections = {
        { section = 'header' },
        { icon = ' ', title = 'Keymaps', section = 'keys', indent = 2, padding = 1 },
        { icon = ' ', title = 'Recent Files', section = 'recent_files', indent = 2, padding = 1 },
        { icon = ' ', title = 'Projects', section = 'projects', indent = 2, padding = 1 },
        {
          icon = ' ',
          title = 'Git Status',
          section = 'terminal',
          enabled = function()
            return Snacks.git.get_root() ~= nil
          end,
          cmd = 'git status --short --branch --renames',
          height = 5,
          padding = 1,
          ttl = 5 * 60,
          indent = 3,
        },
      },
    },
    debug = { enabled = true },
    git = { enabled = true },
    gitbrowse = { enabled = true },
    indent = { enabled = true },
    input = { enabled = true },
    notifier = {
      margin = { top = 1, right = 1, bottom = 0 },
    },
    notify = { enabled = true },
    lazygit = { enabled = true },
    profiler = { enabled = true },
    quickfile = { enabled = true },
    scope = { enabled = true },
    scroll = { enabled = false }, -- Neovim 0.12 has built-in smoothscroll (smoothscroll opt)
    statuscolumn = { enabled = true },
    toggle = { enabled = true },
    words = { enabled = true },
    zen = { enabled = true },
  })

  -- stylua: ignore start
  map('n', '<leader>z',  function() Snacks.zen() end, { desc = 'Toggle Zen Mode' })
  map('n', '<leader>Z',  function() Snacks.zen.zoom() end, { desc = 'Toggle Zoom' })
  map('n', '<leader>.',  function() Snacks.scratch() end, { desc = 'Toggle Scratch Buffer' })
  map('n', '<leader>S',  function() Snacks.scratch.select() end, { desc = 'Select Scratch Buffer' })
  map('n', '<leader>n',  function() Snacks.notifier.show_history() end, { desc = 'Notification History' })
  map('n', '<leader>bd', function() Snacks.bufdelete() end, { desc = 'Delete Buffer' })
  map('n', '<leader>cR', function() Snacks.rename.rename_file() end, { desc = 'Rename File' })
  map('n', '<leader>gB', function() Snacks.gitbrowse() end, { desc = 'Git Browse' })
  map('n', '<leader>gb', function() Snacks.git.blame_line() end, { desc = 'Git Blame Line' })
  map('n', '<leader>gf', function() Snacks.lazygit.log_file() end, { desc = 'Lazygit Current File History' })
  map('n', '<leader>gg', function() Snacks.lazygit() end, { desc = 'Lazygit' })
  map('n', '<leader>gl', function() Snacks.lazygit.log() end, { desc = 'Lazygit Log (cwd)' })
  map('n', '<leader>un', function() Snacks.notifier.hide() end, { desc = 'Dismiss All Notifications' })
  map('n', '<c-/>',      function() Snacks.terminal() end, { desc = 'Toggle Terminal' })
  map('n', '<c-_>',      function() Snacks.terminal() end, { desc = 'which_key_ignore' })
  map({ 'n', 't' }, ']]', function() Snacks.words.jump(vim.v.count1) end, { desc = 'Next Reference' })
  map({ 'n', 't' }, '[[', function() Snacks.words.jump(-vim.v.count1) end, { desc = 'Prev Reference' })
  -- stylua: ignore end
  map('n', '<leader>N', function()
    Snacks.win({
      file = vim.api.nvim_get_runtime_file('doc/news.txt', false)[1],
      width = 0.8,
      height = 0.6,
      wo = {
        spell = false,
        wrap = false,
        signcolumn = 'yes',
        statuscolumn = ' ',
        conceallevel = 3,
      },
    })
  end, { desc = 'Neovim News' })

  -- Debug globals
  _G.dd = function(...)
    Snacks.debug.inspect(...)
  end
  _G.bt = function()
    Snacks.debug.backtrace()
  end
  vim.print = _G.dd -- Override print to use snacks for `:=` command

  Snacks.toggle.option('spell', { name = 'Spelling' }):map('<leader>us')
  Snacks.toggle.option('wrap', { name = 'Wrap' }):map('<leader>uw')
  Snacks.toggle.option('relativenumber', { name = 'Relative Number' }):map('<leader>uL')
  Snacks.toggle.diagnostics():map('<leader>ud')
  Snacks.toggle.line_number():map('<leader>ul')
  Snacks.toggle
    .option('conceallevel', { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
    :map('<leader>uC')
  Snacks.toggle.treesitter():map('<leader>uT')
  Snacks.toggle.option('background', { off = 'light', on = 'dark', name = 'Dark Background' }):map('<leader>ub')
  Snacks.toggle.inlay_hints():map('<leader>uh')
  Snacks.toggle.indent():map('<leader>ug')
  Snacks.toggle.dim():map('<leader>uD')
  Snacks.toggle
    .new({
      id = 'autoformat_on_save',
      name = 'Autoformat on Save',
      get = function()
        return not vim.g.disable_autoformat
      end,
      set = function(state)
        vim.g.disable_autoformat = not state
      end,
    })
    :map('<leader>ua')
end)

-- https://github.com/nvim-telescope/telescope.nvim
setup('telescope', function()
  local telescope = require('telescope')
  local actions = require('telescope.actions')
  local themes = require('telescope.themes')
  local send_to_qf = actions.send_to_qflist + actions.open_qflist

  telescope.setup({
    defaults = {
      wrap_results = true,
      mappings = {
        i = {
          ['<C-l>'] = send_to_qf, -- override complete_tag
          ['<leader>q'] = send_to_qf,
        },
        n = {
          ['<C-l>'] = send_to_qf,
          ['<leader>q'] = send_to_qf,
        },
      },
    },
    extensions = {
      fzf = {},
      ['ui-select'] = { themes.get_dropdown() },
    },
  })

  pcall(telescope.load_extension, 'fzf')
  pcall(telescope.load_extension, 'ui-select')

  local builtin = require('telescope.builtin')
  map('n', '<leader>ff', builtin.find_files, { desc = 'Find Files' })
  map('n', '<leader>fh', builtin.help_tags, { desc = 'Find Help' })
  map('n', '<leader>fH', builtin.highlights, { desc = 'Find Highlights' })
  map('n', '<leader>fi', builtin.symbols, { desc = 'Find Icons' })
  map('n', '<leader>fk', builtin.keymaps, { desc = 'Find Keymaps' })
  map('n', '<leader>fs', builtin.builtin, { desc = 'Find Select Telescope' })
  map('n', '<leader>fw', builtin.grep_string, { desc = 'Find current Word' })
  map('n', '<leader>fg', builtin.live_grep, { desc = 'Find by Grep' })
  map('n', '<leader>fd', builtin.diagnostics, { desc = 'Find Diagnostics' })
  map('n', '<leader>fr', builtin.resume, { desc = 'Find Resume' })
  map('n', '<leader>f.', builtin.oldfiles, { desc = 'Find Recent Files ("." for repeat)' })
  map('n', '<leader>/', builtin.current_buffer_fuzzy_find, { desc = 'Fuzzily search in current buffer' })
  map('n', '<leader><leader>', function()
    builtin.buffers(themes.get_dropdown({ winblend = 30, previewer = false }))
  end, { desc = 'Find existing buffers' })
  map('n', '<leader>fn', function()
    builtin.find_files({ cwd = vim.fn.stdpath('config') })
  end, { desc = 'Find Neovim files' })
  map('n', '<leader>fc', function()
    builtin.find_files({ cwd = vim.env.HOME .. '/.config' })
  end, { desc = 'Find dotfiles (config)' })
end)

-- https://github.com/saghen/blink.cmp
setup('blink.cmp', function()
  require('blink.cmp').setup({
    keymap = {
      preset = 'default',
      ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
      ['<Up>'] = { 'select_prev', 'fallback' },
      ['<Down>'] = { 'select_next', 'fallback' },
      ['<C-s>'] = { 'select_and_accept', 'fallback' },
    },
    completion = {
      documentation = { auto_show = true },
      ghost_text = { enabled = false },
    },
    signature = { enabled = true },
    sources = {
      default = { 'lsp', 'path', 'snippets', 'buffer', 'emoji' },
      providers = {
        emoji = {
          module = 'blink-emoji',
          name = 'Emoji',
          score_offset = 85,
        },
      },
    },
    appearance = {
      nerd_font_variant = 'mono',
    },
  })
end)

-- https://github.com/lewis6991/gitsigns.nvim
setup('gitsigns', function()
  require('gitsigns').setup({
    signs = {
      add = { text = '+' },
      change = { text = '~' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
    },
    on_attach = function(bufnr)
      local gs = require('gitsigns')
      local bmap = function(keys, func, desc)
        map('n', keys, func, { buffer = bufnr, desc = 'Git: ' .. desc })
      end

      bmap(']h', function()
        if vim.wo.diff then
          vim.cmd.normal({ ']c', bang = true })
        else
          gs.nav_hunk('next')
        end
      end, 'Next Hunk')
      bmap('[h', function()
        if vim.wo.diff then
          vim.cmd.normal({ '[c', bang = true })
        else
          gs.nav_hunk('prev')
        end
      end, 'Prev Hunk')

      bmap('<leader>gs', gs.stage_hunk, 'Stage Hunk')
      bmap('<leader>gr', gs.reset_hunk, 'Reset Hunk')
      bmap('<leader>gS', gs.stage_buffer, 'Stage Buffer')
      bmap('<leader>gu', gs.undo_stage_hunk, 'Undo Stage Hunk')
      bmap('<leader>gp', gs.preview_hunk, 'Preview Hunk')
    end,
  })
end)

-- https://github.com/echasnovski/mini.nvim
setup('mini', function()
  -- va) / yinq / ci'
  require('mini.ai').setup({ n_lines = 500 })
  -- saiw) / sd' / sr)'
  require('mini.surround').setup()
end)

-- https://github.com/tpope/vim-sleuth
vim.g.sleuth_automatic = 1

-- https://github.com/MeanderingProgrammer/render-markdown.nvim
setup('render-markdown', function()
  require('render-markdown').setup({
    file_types = { 'markdown' },
    latex = { enabled = false },
  })
end)

-- https://github.com/stevearc/oil.nvim
setup('oil', function()
  require('oil').setup({
    columns = { 'icon', 'permissions', 'size', 'mtime' },
    view_options = { show_hidden = true },
  })
  map('n', '-', '<cmd>Oil<cr>', { desc = 'Open parent directory [Oil]' })
end)

-- https://github.com/nvim-lualine/lualine.nvim
setup('lualine', function()
  require('lualine').setup({
    options = {
      theme = 'auto',
      icons_enabled = true,
      disabled_filetypes = {
        statusline = { 'snacks_dashboard' },
      },
      ignore_focus = { 'TelescopePrompt' },
      component_separators = { left = '|', right = '|' },
      section_separators = { left = '', right = '' },
      globalstatus = true,
    },
    sections = {
      lualine_a = { 'mode' },
      lualine_b = { 'branch' },
      lualine_c = {
        {
          'diagnostics',
          symbols = { error = ' ', warn = ' ', info = ' ', hint = '󰩕 ' },
        },
        { 'filetype', icon_only = true, separator = '', padding = { left = 1, right = 0 } },
        { 'filename', path = 1, separator = ' ' },
      },
      lualine_x = {
        {
          'diff',
          symbols = { added = ' ', modified = '󰣕 ', removed = ' ' },
          source = function()
            local gitsigns = vim.b.gitsigns_status_dict
            if gitsigns then
              return {
                added = gitsigns.added,
                modified = gitsigns.changed,
                removed = gitsigns.removed,
              }
            end
          end,
        },
        { 'searchcount' },
      },
      lualine_y = {
        { 'encoding', separator = '' },
        { 'fileformat', padding = { left = 0, right = 2 } },
        { 'progress', separator = ' ', padding = { left = 1, right = 0 } },
        { 'location', padding = { left = 0, right = 1 } },
      },
      lualine_z = {
        function()
          return '  ' .. os.date('%R')
        end,
      },
    },
    extensions = { 'oil', 'quickfix' },
  })
end)
