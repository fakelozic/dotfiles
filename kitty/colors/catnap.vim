" Shared by Vim and Neovim. Read the same palette Kitty uses on startup.
let s:palette = {}
for s:line in readfile(expand('~/.config/kitty/kitty.conf'))
  let s:entry = matchlist(s:line, '^\s*\(\w\+\)\s\+\(#\x\{6}\)\>')
  if !empty(s:entry)
    let s:palette[s:entry[1]] = s:entry[2]
  endif
endfor

set background=dark
set termguicolors
highlight clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'catnap'

let s:ansi = []
for s:i in range(16)
  let s:color = s:palette['color' . s:i]
  call add(s:ansi, s:color)
  if has('nvim')
    let g:terminal_color_{s:i} = s:color
  endif
endfor
let g:terminal_ansi_colors = s:ansi

let s:ink = s:palette.background
let s:text = s:palette.foreground
let s:muted = s:palette.color8
let s:red = s:palette.color1
let s:green = s:palette.color2
let s:gold = s:palette.color3
let s:blue = s:palette.color4
let s:amber = s:palette.color13
let s:aqua = s:palette.color6
let s:edge = s:palette.active_border_color
let s:panel = s:palette.color0
let s:none = 'NONE'

function! s:paint(group, fg, bg, style = 'NONE') abort
  execute 'highlight' a:group 'guifg=' . a:fg 'guibg=' . a:bg 'gui=' . a:style
endfunction

" Leave the buffer and gutter clear so Kitty controls opacity and blur.
call s:paint('Normal', s:text, s:none)
highlight! link NormalNC Normal
call s:paint('LineNr', s:muted, s:none)
highlight! link SignColumn LineNr
highlight! link FoldColumn LineNr
call s:paint('CursorLine', s:none, s:panel)
call s:paint('CursorLineNr', s:text, s:none, 'bold')
call s:paint('Cursor', s:ink, s:palette.cursor)
call s:paint('NonText', s:edge, s:none)
highlight! link EndOfBuffer NonText
highlight! link Whitespace NonText
highlight! link VertSplit NonText
highlight! link WinSeparator NonText
call s:paint('StatusLine', s:text, s:panel)
call s:paint('StatusLineNC', s:muted, s:ink)
highlight! link TabLine StatusLineNC
highlight! link TabLineFill StatusLineNC
call s:paint('TabLineSel', s:amber, s:panel, 'bold')
call s:paint('Visual', s:palette.selection_foreground, s:palette.selection_background)
call s:paint('Search', s:ink, s:gold)
call s:paint('IncSearch', s:ink, s:green, 'bold')
highlight! link CurSearch IncSearch
call s:paint('MatchParen', s:aqua, s:panel, 'bold,underline')
call s:paint('NormalFloat', s:text, s:panel)
call s:paint('FloatBorder', s:muted, s:panel)
highlight! link Pmenu NormalFloat
highlight! link PmenuSel Visual
highlight! link WildMenu Visual
highlight! link Folded StatusLineNC

" Syntax and feedback
call s:paint('Comment', s:muted, s:none)
call s:paint('Statement', s:amber, s:none, 'bold')
call s:paint('Identifier', s:text, s:none)
call s:paint('Function', s:blue, s:none)
call s:paint('String', s:green, s:none)
call s:paint('Constant', s:gold, s:none)
call s:paint('Type', s:aqua, s:none)
call s:paint('Operator', s:amber, s:none)
call s:paint('Special', s:red, s:none)
highlight! link PreProc Operator
highlight! link Title Statement
highlight! link Todo Search
highlight! link ErrorMsg Special
highlight! link Error Special
highlight! link WarningMsg Constant
highlight! link MoreMsg String
highlight! link Question Type
call s:paint('DiffAdd', s:green, '#303523')
call s:paint('DiffChange', s:blue, '#263431')
call s:paint('DiffDelete', s:red, '#402924')
call s:paint('DiffText', s:text, s:palette.selection_background, 'bold')

if has('nvim')
  highlight! link @variable Identifier
  highlight! link @variable.builtin Special
  highlight! link @keyword Statement
  highlight! link @function.builtin Function
  highlight! link DiagnosticError Special
  highlight! link DiagnosticWarn Constant
  highlight! link DiagnosticInfo Function
  highlight! link DiagnosticHint Type
  highlight! link DiagnosticOk String
  highlight! link Added String
  highlight! link Changed Function
  highlight! link Removed Special
  call s:paint('MiniStatuslineModeNormal', s:ink, s:amber, 'bold')
  call s:paint('MiniStatuslineModeInsert', s:ink, s:green, 'bold')
  call s:paint('MiniStatuslineModeVisual', s:ink, s:blue, 'bold')
  call s:paint('MiniStatuslineModeReplace', s:ink, s:red, 'bold')
  highlight! link MiniStatuslineModeCommand Search
  highlight! link MiniStatuslineModeOther IncSearch
endif
