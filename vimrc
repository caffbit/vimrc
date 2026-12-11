vim9script

# =============================================================================
# General options
# =============================================================================

# Plugins and filetype support
filetype plugin indent on
syntax on

# Project-local vimrc
set exrc
set secure

# Indentation
set tabstop=4
set softtabstop=4
set shiftwidth=4
set expandtab
set autoindent
set smartindent
set showmatch

# Line numbers and scrolling
# set number
# set relativenumber
set scrolloff=8
# set cursorline

# Search
set ignorecase
set smartcase
set incsearch
set hlsearch

# Appearance
set background=dark
set termguicolors
set signcolumn=yes
set laststatus=0
# set colorcolumn=120

# Disable terminal cursor blinking control
set t_RC=

# Editing behavior
set backspace=indent,eol,start
set splitbelow
set splitright
set iskeyword+=-

# Update and external file changes
set updatetime=50
set autoread

augroup auto_reload_external_changes
    autocmd!
    autocmd FocusGained,BufEnter,CursorHold,CursorHoldI * checktime
augroup END

set completeopt=menu,menuone,popup,noselect
set completepopup=border:off

# =============================================================================
# General keybindings
# =============================================================================

g:mapleader = ' '

# Rebind uppercase versions of h,l to do 'extreme' movements
nnoremap H ^
nnoremap L $
vnoremap H ^
vnoremap L $

# File explorer
nnoremap <leader>cd :Ex<CR>

# Move selected lines
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

# Join lines and preserve cursor position
nnoremap J mzJ`z

# Scroll and center cursor
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz

# Search navigation
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap <Esc><Esc> :nohlsearch<CR>

# Delete or paste without overwriting registers
xnoremap <leader>p "_dP
nnoremap <leader>d "_d
vnoremap <leader>d "_d

# Insert mode
inoremap <C-c> <Esc>

# Location list navigation
nnoremap <C-j> :lnext<CR>
nnoremap <C-k> :lprev<CR>
nnoremap <leader>cl :lclose<CR>
nnoremap <leader>j :lnext<CR>zz
nnoremap <leader>k :lprev<CR>zz

# Disable Ex mode
nnoremap Q <nop>

# Documentation generator
nnoremap <leader>dg :DogeGenerate<CR>

# Substitute word under cursor on current line
nnoremap <leader>s :s/\<<C-r><C-w>\>//gI<Left><Left><Left>

# Make current file executable
nnoremap <leader>x :!chmod +x %<CR>

# OSCYank
nmap <leader>y <Plug>OSCYankOperator
vmap <leader>y <Plug>OSCYankVisual

# Reload vimrc
nnoremap <leader>rl :source ~/.vim/vimrc<CR>


# =============================================================================
# Copy mention
# =============================================================================

# Copy the visually selected lines as a mention to the system clipboard.
def g:CopyMention(line1: number, line2: number)
    var buffer_name = expand('%:p')
    if empty(buffer_name)
        echoerr 'CopyMention: the current buffer has no file name'
        return
    endif

    var selection = join(getline(line1, line2), "\n") .. "\n"
    var selected_range = printf('%d-%d', line1, line2)
    var mention_file = resolve(buffer_name)
    mention_file = substitute(mention_file, '&', '\&amp;', 'g')
    mention_file = substitute(mention_file, '"', '\&quot;', 'g')
    mention_file = substitute(mention_file, '<', '\&lt;', 'g')
    mention_file = substitute(mention_file, '>', '\&gt;', 'g')
    var mention = printf('<mention file="%s" ref="@%s#%s" range="%s">',
        mention_file, mention_file, selected_range, selected_range)
        .. "\n" .. selection .. "\n</mention>"
    if !exists('*g:OSCYank')
        silent! packadd vim-oscyank
    endif
    if exists('*g:OSCYank')
        call('g:OSCYank', [mention])
    elseif has('clipboard')
        setreg('+', mention)
    else
        echoerr 'CopyMention: requires vim-oscyank or Vim clipboard support'
    endif
enddef

# OSCYank mention
xnoremap <silent> <leader>lly :<C-U>call g:CopyMention(line("'<"), line("'>"))<CR>


# =============================================================================
# Colorscheme
# =============================================================================

colorscheme grim

# Keep the gutter background transparent.
for group in ['LineNr', 'LineNrAbove', 'LineNrBelow', 'CursorLineNr', 'SignColumn', 'FoldColumn']
    execute 'highlight ' .. group .. ' guibg=NONE ctermbg=NONE'
endfor

# Keep syntax parsing, but render syntax as plain text.
for group in [
    'Comment', 'Constant', 'Identifier', 'Statement',
    'PreProc', 'Type', 'Special', 'Underlined',
]
    execute 'highlight! link ' .. group .. ' Normal'
endfor


# =============================================================================
# FZF
# =============================================================================

# Keep the Vim colorscheme unchanged, but use habamax's palette in fzf.
highlight FzfHabamaxNormal  guifg=#bcbcbc guibg=NONE ctermfg=250 ctermbg=NONE
highlight FzfHabamaxCurrent guifg=#bcbcbc guibg=#303030 ctermfg=250 ctermbg=236
highlight FzfHabamaxMuted   guifg=#767676 guibg=NONE    ctermfg=243 ctermbg=NONE
highlight FzfHabamaxBorder  guifg=#585858 guibg=NONE    ctermfg=240 ctermbg=NONE
highlight FzfHabamaxGreen   guifg=#87af87 guibg=NONE    ctermfg=108 ctermbg=NONE
highlight FzfHabamaxYellow  guifg=#d7d787 guibg=NONE    ctermfg=186 ctermbg=NONE
highlight FzfHabamaxOrange  guifg=#ffaf5f guibg=NONE    ctermfg=215 ctermbg=NONE
highlight FzfHabamaxPurple  guifg=#af87af guibg=NONE    ctermfg=139 ctermbg=NONE
highlight FzfHabamaxCyan    guifg=#87afaf guibg=NONE    ctermfg=109 ctermbg=NONE

if exists('$TMUX') || exists('$ZELLIJ')
  # See `--popup` option in `man fzf` for available options
  # [center|top|bottom|left|right][,SIZE[%]][,SIZE[%]]
  let g:fzf_layout = { 'popup': '95%,95%' }
else
  # Configure the Vim popup window in case not on the multiplexer
  let g:fzf_layout = { 'window': { 'width': 0.95, 'height': 0.95 } }
endif

g:fzf_colors = {
    'fg':         ['fg', 'FzfHabamaxNormal'],
    'bg':         ['bg', 'NONE'],
    'query':      ['fg', 'FzfHabamaxNormal'],
    'disabled':   ['fg', 'FzfHabamaxMuted'],
    'fg+':        ['fg', 'FzfHabamaxCurrent'],
    'bg+':        ['bg', 'NONE'],
    'hl':         ['fg', 'FzfHabamaxGreen'],
    'hl+':        ['fg', 'FzfHabamaxYellow'],
    'info':       ['fg', 'FzfHabamaxMuted'],
    'border':     ['fg', 'FzfHabamaxBorder'],
    'gutter':     ['bg', 'FzfHabamaxNormal'],
    'prompt':     ['fg', 'FzfHabamaxPurple'],
    'pointer':    ['fg', 'FzfHabamaxOrange'],
    'marker':     ['fg', 'FzfHabamaxGreen'],
    'spinner':    ['fg', 'FzfHabamaxCyan'],
    'header':     ['fg', 'FzfHabamaxMuted'],
    'preview-fg': ['fg', 'FzfHabamaxNormal'],
    'preview-bg': ['bg', 'NONE]'],
}

# FZF keybindings
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fd :GFiles?<CR>
nnoremap <leader>fo :History<CR>
nnoremap <leader>fb :Buffers<CR>
nnoremap <leader>fq :CList<CR>
nnoremap <leader>fh :Helptags<CR>
nnoremap <leader>fs :Rg <C-r><C-w><CR>
nnoremap <leader>fg :Rg<Space>
nnoremap <leader>fc :execute 'Rg ' .. expand('%:t:r')<CR>
nnoremap <leader>fi :Files ~/.vim<CR>


# =============================================================================
# LSP
# =============================================================================

# Find a project-local Node executable by walking up from the current file.
def LspProjectServerPath(command: string): string
    for start in [expand('%:p:h'), getcwd()]
        var dir = fnamemodify(start, ':p')
        while !empty(dir)
            var candidate = dir .. '/node_modules/.bin/' .. command
            if executable(candidate)
                return candidate
            endif

            var parent = fnamemodify(dir, ':h')
            if parent ==# dir
                break
            endif
            dir = parent
        endwhile
    endfor

    return ''
enddef

# Prefer a project-local Node executable, then PATH.
def LspNodeServerPath(command: string): string
    var project_path = LspProjectServerPath(command)
    if !empty(project_path)
        return project_path
    endif

    var path = exepath(command)
    return empty(path) ? command : path
enddef

# Prefer a project-local TypeScript 7 LSP, then the mise-managed global one.
def TypescriptLspPath(): string
    var project_path = LspProjectServerPath('tsc')
    if !empty(project_path)
        return project_path
    endif

    var root = trim(system('mise where npm:typescript 2>/dev/null'))
    if v:shell_error == 0
        var global_path = root .. '/node_modules/.bin/tsc'
        if executable(global_path)
            return global_path
        endif
    endif

    return LspNodeServerPath('tsc')
enddef

# Packages are loaded after vimrc, so wait for LspSetup.
def g:SetupLsp()
    g:LspOptionsSet({
        'aleSupport': v:true,
        'autoComplete': v:false,
        'showSignature': v:false,
        'omniComplete': v:true,
    })

    g:LspAddServer([
        {
            'name': 'typescript',
            'filetype': ['javascript', 'javascriptreact', 'typescript', 'typescriptreact'],
            'path': TypescriptLspPath(),
            'args': ['--lsp', '--stdio'],
        },
        {
            'name': 'tailwindcss',
            'filetype': ['html', 'javascriptreact', 'typescriptreact'],
            'path': LspNodeServerPath('tailwindcss-language-server'),
            'args': ['--stdio'],
            'syncInit': v:true,
            'features': {
                'completion': v:false,
            },
            'initializationOptions': {
                'tailwindCSS': { 
                    'files': {
                        'exclude': [
                            '**/node_modules/**',
                            '**/.git/**',
                            '**/dist/**',
                            '**/.next/**',
                            '**/build/**',
                            '**/.cache/**',
                            '**/package-lock.json',
                            '**/yarn.lock',
                            '**/pnpm-lock.yaml'
                        ]
                    },
                    "experimental": {
                        "classRegex": [
                            ["cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]"],
                            ["cn\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]"],
                            ["clsx\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]"],
                            ["twMerge\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]"]
                        ]
                    }
                },
            },
        },
    ])
enddef

augroup lsp_setup
    autocmd!
    autocmd User LspSetup call g:SetupLsp()
augroup END

# LSP keybindings
autocmd User LspAttached {
    nnoremap <buffer> <silent> gd <cmd>LspGotoDefinition<cr>
    nnoremap <buffer> <silent> gr <cmd>LspShowReferences<cr>
    nnoremap <buffer> <silent> K  <cmd>LspHover<cr>
    nnoremap <buffer> <silent> gl  <cmd>LspDiag current<cr>
    nnoremap <buffer> <silent> [d <cmd>LspDiag prev<cr>
    nnoremap <buffer> <silent> ]d <cmd>LspDiag next<cr>
    nnoremap <buffer> <silent> <leader>rn <cmd>LspRename<cr>
    nnoremap <buffer> <silent> <leader>ca <cmd>LspCodeAction<cr>
    nnoremap <buffer> <silent> <leader>== <cmd>.LspFormat<cr><cmd>ALEFix<cr>
    nmap     <buffer> <silent> <leader>=  <Plug>(LspFormat)
    xnoremap <buffer> <silent> <leader>=  :LspFormat<cr>
    nnoremap <buffer> <silent> <leader>F <cmd>LspFormat<cr><cmd>ALEFix<cr>
}

autocmd User LspDetached {
    silent! nunmap <buffer> gd
    silent! nunmap <buffer> gr
    silent! nunmap <buffer> K
    silent! nunmap <buffer> gl
    silent! nunmap <buffer> [d
    silent! nunmap <buffer> ]d
    silent! nunmap <buffer> <leader>rn
    silent! nunmap <buffer> <leader>ca
    silent! nunmap <buffer> <leader>==
    silent! nunmap <buffer> <leader>=
    silent! xunmap <buffer> <leader>=
    silent! nunmap <buffer> <leader>F
}

# =============================================================================
# ALE
# =============================================================================

# Let ALE render diagnostics from both linters and language servers.
g:ale_virtualtext_single = 0

# Keep LSP functionality in vim-lsp, not ALE.
g:ale_disable_lsp = 1
g:ale_fix_on_save = 1

# Preserve settings for other languages. oxlint and oxfmt are integrated with
# ALE so linting and formatting use the same project-local executable lookup.
g:ale_linters = get(g:, 'ale_linters', {})
g:ale_fixers = get(g:, 'ale_fixers', {})

def OxfmtFix(buffer: number): dict<any>
    var executable = ale#path#FindNearestExecutable(buffer, ['node_modules/.bin/oxfmt'])
    if empty(executable)
        executable = exepath('oxfmt')
    endif
    if empty(executable)
        executable = 'oxfmt'
    endif

    return {
        'command': ale#Escape(executable) .. ' --stdin-filepath %s',
    }
enddef

def OxlintExecutable(buffer: number): string
    var executable = ale#path#FindNearestExecutable(buffer, ['node_modules/.bin/oxlint'])
    if empty(executable)
        executable = exepath('oxlint')
    endif
    return empty(executable) ? 'oxlint' : executable
enddef

def OxlintCommand(buffer: number): string
    return ale#Escape(OxlintExecutable(buffer)) .. ' --format json %t'
enddef

def OxlintHandler(buffer: number, lines: list<string>): list<dict<any>>
    try
        var result = json_decode(join(lines, "\n"))
    catch
        return []
    endtry

    var problems: list<dict<any>> = []
    for diagnostic in get(result, 'diagnostics', [])
        var labels = get(diagnostic, 'labels', [])
        var label = empty(labels) ? {} : labels[0]
        var span = get(label, 'span', {})
        var severity = get(diagnostic, 'severity', 'error')
        var type = severity ==# 'warning' ? 'W' : 'E'
        var column = get(span, 'column', 1)
        var length = get(span, 'length', 1)

        problems->add({
            'lnum': get(span, 'line', 1),
            'col': column,
            'end_col': column + length - 1,
            'type': type,
            'text': get(diagnostic, 'message', 'Oxlint diagnostic'),
            'code': get(diagnostic, 'code', ''),
        })
    endfor

    return problems
enddef

const ALE_JS_FILETYPES = ['javascript', 'javascriptreact', 'typescript', 'typescriptreact']

def g:SetupAleTools()
    for filetype in ALE_JS_FILETYPES
        ale#linter#Define(filetype, {
            'name': 'oxlint',
            'executable': function('OxlintExecutable'),
            'command': function('OxlintCommand'),
            'cwd': '%s:h',
            'lint_file': 1,
            'callback': function('OxlintHandler'),
        })
    endfor
enddef

for filetype in ALE_JS_FILETYPES
    g:ale_linters[filetype] = ['oxlint']
    g:ale_fixers[filetype] = [function('OxfmtFix')]
endfor

augroup ale_setup
    autocmd!
    autocmd VimEnter * call g:SetupAleTools()
augroup END
