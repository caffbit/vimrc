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
set number
set relativenumber
set scrolloff=8
set cursorline

# Search
set ignorecase
set smartcase
set incsearch
set hlsearch

# Appearance
set background=dark
set termguicolors
set signcolumn=yes
set laststatus=2
# set colorcolumn=120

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

# =============================================================================
# FZF
# =============================================================================

# Keep the Vim colorscheme unchanged, but use habamax's palette in fzf.
highlight FzfHabamaxNormal  guifg=#bcbcbc guibg=#1c1c1c ctermfg=250 ctermbg=234
highlight FzfHabamaxCurrent guifg=#bcbcbc guibg=#303030 ctermfg=250 ctermbg=236
highlight FzfHabamaxMuted   guifg=#767676 guibg=NONE    ctermfg=243 ctermbg=NONE
highlight FzfHabamaxBorder  guifg=#585858 guibg=NONE    ctermfg=240 ctermbg=NONE
highlight FzfHabamaxGreen   guifg=#87af87 guibg=NONE    ctermfg=108 ctermbg=NONE
highlight FzfHabamaxYellow  guifg=#d7d787 guibg=NONE    ctermfg=186 ctermbg=NONE
highlight FzfHabamaxOrange  guifg=#ffaf5f guibg=NONE    ctermfg=215 ctermbg=NONE
highlight FzfHabamaxPurple  guifg=#af87af guibg=NONE    ctermfg=139 ctermbg=NONE
highlight FzfHabamaxCyan    guifg=#87afaf guibg=NONE    ctermfg=109 ctermbg=NONE

# Force fzf to use a Vim popup. Recent fzf versions prefer a native tmux
# floating pane, whose creation clears the tmux window's zoom state.
g:fzf_layout = {'window': {'width': 0.9, 'height': 0.9}}

g:fzf_colors = {
    'fg':         ['fg', 'FzfHabamaxNormal'],
    'bg':         ['bg', 'FzfHabamaxNormal'],
    'query':      ['fg', 'FzfHabamaxNormal'],
    'disabled':   ['fg', 'FzfHabamaxMuted'],
    'fg+':        ['fg', 'FzfHabamaxCurrent'],
    'bg+':        ['bg', 'FzfHabamaxCurrent'],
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
    'preview-bg': ['bg', 'FzfHabamaxNormal'],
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
# Lightline
# =============================================================================

g:lightline = {
    'colorscheme': '16color',
    'active': {
        'left': [
            ['mode', 'paste'],
            ['gitbranch', 'readonly', 'filename', 'modified'],
        ],
        'right': [
            ['diagnostic_errors'],
            ['lineinfo'],
            ['fileformat', 'fileencoding', 'filetype'],
        ],
    },
    'component_function': {
        'gitbranch': 'FugitiveHead',
        'filename': 'g:LightlineFilename',
    },
    'component_expand': {
        'diagnostic_errors': 'g:LightlineDiagnosticErrors',
    },
    'component_type': {
        'diagnostic_errors': 'error',
    },
}

def g:LightlineFilename(): string
    var filename = expand('%:t')
    return filename !=# '' ? filename : '[No Name]'
enddef

# LSP diagnostics are sent to ALE, so this count includes both LSP and ALE.
def g:LightlineDiagnosticErrors(): string
    var counts = ale#statusline#Count(bufnr())
    var errors = counts.error + counts.style_error
    return errors > 0 ? printf('● %d', errors) : ''
enddef

augroup lightline_diagnostics
    autocmd!
    # Expanded components are cached, so rebuild Lightline after diagnostics change.
    autocmd User ALELintPost call lightline#update()
augroup END


# =============================================================================
# LSP
# =============================================================================

# Prefer a project-local Node executable, then PATH.
def LspNodeServerPath(command: string): string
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

    var path = exepath(command)
    return empty(path) ? command : path
enddef

# Use the mise-managed TypeScript installation for standalone files.
def TypescriptFallbackPath(): string
    var root = trim(system('mise where npm:typescript 2>/dev/null'))
    if v:shell_error != 0
        return ''
    endif

    var path = root .. '/node_modules/typescript/lib/tsserver.js'
    return filereadable(path) ? path : ''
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
            'name': 'tsserver',
            'filetype': ['javascript', 'javascriptreact', 'typescript', 'typescriptreact'],
            'path': LspNodeServerPath('typescript-language-server'),
            'args': ['--stdio'],
            'initializationOptions': {
                'tsserver': { 'fallbackPath': TypescriptFallbackPath() }
            },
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
        {
            'name': 'vscode-html-server',
            'filetype': ['html'],
            'path': LspNodeServerPath('vscode-html-language-server'),
            'args': ['--stdio'],
        },
        {
            'name': 'vscode-css-server',
            'filetype': ['css', 'scss', 'sass', 'less'],
            'path': LspNodeServerPath('vscode-css-language-server'),
            'args': ['--stdio'],
        },
        {
            'name': 'vscode-json-server',
            'filetype': ['json', 'jsonc'],
            'path': LspNodeServerPath('vscode-json-language-server'),
            'args': ['--stdio'],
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

# Preserve settings for other languages. ALE prefers project-local executables.
g:ale_linters = get(g:, 'ale_linters', {})
g:ale_fixers = get(g:, 'ale_fixers', {})

const ALE_JS_FILETYPES = ['javascript', 'javascriptreact', 'typescript', 'typescriptreact']

for filetype in ALE_JS_FILETYPES
    g:ale_linters[filetype] = ['eslint']
    g:ale_fixers[filetype] = ['prettier']
endfor
