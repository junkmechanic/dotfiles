-- Rex configuration. Reload with `rex config reload` (or prefix + r) after editing.
-- Docs: https://www.superlogical.com/rex/docs/customize/config
-- Actions: `rex -C <client> actions`

-- Show or hide the sidebar, which holds the tabs when the tab style is vertical.
rex.bind('cmd+\\', 'client.sidebar.toggle')

-- Show Rex command palette.
rex.bind('cmd+p', 'client.palette.toggle')

---------------------------------------------------------------------------
-- tmux-style prefix bindings, ported from etc/tmux.conf (prefix is ctrl+a).
---------------------------------------------------------------------------

local function prefix(key, action, args)
  rex.bind('ctrl+a>' .. key, action, args)
end

prefix('a', 'pane.send_key', { key = 'ctrl+a' })

-- Panes: vim-style focus, splits (\ right, - below), zoom, close.
prefix('h', 'pane.focus.left')
prefix('j', 'pane.focus.down')
prefix('k', 'pane.focus.up')
prefix('l', 'pane.focus.right')
prefix('\\', 'pane.split.right')
prefix('-', 'pane.split.down')
prefix('z', 'pane.zoom')
prefix('x', 'pane.close')
prefix('shift+1', 'pane.move_to_new_tab') -- ! break pane
prefix('shift+[', 'pane.move.left') -- { swap pane
prefix('shift+]', 'pane.move.right') -- } swap pane
prefix('space', 'pane.balance')

-- Tabs (tmux windows): new, previous/next, reorder, jump by number, rename, close.
prefix('c', 'client.tab.new')
prefix('ctrl+h', 'client.tab.previous')
prefix('ctrl+l', 'client.tab.next')
prefix('shift+h', 'client.tab.move.backward')
prefix('shift+l', 'client.tab.move.forward')
prefix(',', 'client.tab.rename')
prefix('shift+7', 'client.tab.close') -- &

-- Sessions: previous/next, rename.
prefix('s', 'session.switch')
prefix('shift+9', 'session.previous') -- (
prefix('shift+0', 'session.next') -- )
prefix('shift+4', 'session.rename') -- $

-- Misc: reload config.
prefix('r', 'client.config.reload')

---------------------------------------------------------------------------
-- Resize mode: prefix + shift+r, then h/j/k/l (shift for bigger steps).
---------------------------------------------------------------------------

rex.mode('resize', { exclusive = true })
prefix('shift+r', 'client.mode.enter', { name = 'resize' })
for key, dir in pairs { h = 'left', j = 'down', k = 'up', l = 'right' } do
  rex.bind('resize/' .. key, 'pane.resize', { direction = dir })
  rex.bind('resize/shift+' .. key, 'pane.resize', { direction = dir, amount = 15 })
end
rex.bind('resize/q', 'client.mode.exit')
rex.bind('resize/enter', 'client.mode.exit')

---------------------------------------------------------------------------
-- Copy mode: prefix + [ opens the focused pane's scrollback in nvim, in a
-- floating window over the pane. Use vim motions, / to search and v to
-- select; y copies to the macOS clipboard, q closes the window.
-- Approach adapted from github.com/joelazar/dotfiles (dot_config/rex/init.lua).
---------------------------------------------------------------------------

local rex_bin = os.getenv 'HOME'
  .. '/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex'

-- $1 is the rex binary, $2 the pane to capture. Runs in a login zsh for PATH.
local scrollback_script = [[
f=$(mktemp -t rex-scrollback) || exit
trap 'rm -f "$f"' EXIT
"$1" capture -b "$2" --trim --unwrap > "$f" || { read -r "?capture failed, press enter"; exit 1; }
nvim -R + "$f" \
  -c 'setlocal nomodifiable nonumber norelativenumber' \
  -c 'nnoremap <buffer> q <cmd>qa!<cr>' \
  -c 'xnoremap <buffer> y "+y' \
  -c 'nnoremap <buffer> yy "+yy'
]]

rex.action {
  name = 'copy_mode',
  title = 'Copy Mode (Scrollback in nvim)',
  category = 'Terminal',
  keywords = 'copy mode scrollback history vim yank tmux',
  run = function(ctx)
    local _, err = rex.session.new_layer {
      bounds = { 0.03, 0.03, 0.94, 0.94 },
      focus = true,
      layout = rex.layout.block {
        flavor = 'com.superlogical.terminal.shell',
        options = {
          shell = 'none',
          command = { '/bin/zsh', '-lc', scrollback_script, 'zsh', rex_bin, ctx.block_id },
        },
      },
    }
    if err ~= nil then
      error(err, 0)
    end
  end,
}

prefix('[', 'copy_mode')
