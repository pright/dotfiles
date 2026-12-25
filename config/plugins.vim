call plug#begin('~/.vim/plugged')

" color scheme
Plug 'vim-scripts/peaksea'
Plug 'vim-scripts/blackboard.vim'

" documents
Plug 'yianwillis/vimcdoc', { 'as': 'yianwillis-vimcdoc' }

" general utils
Plug 'vim-scripts/YankRing.vim'
Plug 'easymotion/vim-easymotion'
Plug 'vim-airline/vim-airline'
Plug 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --bin' }
Plug 'junegunn/fzf.vim'
Plug 'vim-scripts/visSum.vim'
Plug 'junegunn/vim-easy-align'
Plug 'mg979/vim-visual-multi', { 'branch': 'master' }
Plug 'kshenoy/vim-signature'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-obsession'
Plug 'dhruvasagar/vim-prosession'
Plug 'mattn/webapi-vim'
Plug 'mattn/gist-vim', { 'on': 'Gist' }
Plug 'preservim/vimux'
Plug 'dhruvasagar/vim-table-mode'
Plug 'edkolev/promptline.vim'
Plug 'edkolev/tmuxline.vim'
Plug 'lfv89/vim-interestingwords'
Plug 'justinmk/vim-dirvish'
Plug 'skywind3000/asyncrun.vim'
Plug 'glts/vim-magnum'
Plug 'glts/vim-radical'

" programming
Plug 'vim-scripts/a.vim', { 'for': ['c', 'cpp'] }

execute 'source' fnameescape(expand('<sfile>:p:h') . '/lsp.vim')

Plug 'vim-scripts/DoxygenToolkit.vim', { 'for': ['c', 'cpp'] }
Plug 'preservim/nerdcommenter', { 'as': 'preservim-nerdcommenter' }
Plug 'hari-rangarajan/CCTree', { 'as': 'hari-rangarajan-CCTree' }
Plug 'davidhalter/jedi-vim', { 'do': 'git submodule update --init', 'for': 'python' }
Plug 'MarcWeber/vim-addon-mw-utils'
Plug 'tomtom/tlib_vim'
Plug 'garbas/vim-snipmate'
Plug 'honza/vim-snippets', { 'as': 'honza-vim-snippets' }
Plug 'tpope/vim-fugitive'
Plug 'mhinz/vim-signify'
Plug 'preservim/nerdtree', { 'as': 'preservim-nerdtree', 'on': 'NERDTreeToggle' }
Plug 'preservim/tagbar', { 'as': 'preservim-tagbar', 'on': 'TagbarToggle' }
Plug 'godlygeek/tabular'
Plug 'preservim/vim-markdown', { 'as': 'preservim-vim-markdown', 'for': 'markdown' }
Plug 'mattn/emmet-vim', { 'for': ['html', 'css', 'javascript', 'typescript', 'vue', 'xml'] }
Plug 'michaeljsmith/vim-indent-object'
Plug 'tpope/vim-sleuth'
Plug 'rust-lang/rust.vim', { 'for': ['rust'] }
Plug 'will133/vim-dirdiff'

call plug#end()
