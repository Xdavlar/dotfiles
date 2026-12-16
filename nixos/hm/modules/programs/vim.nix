{
  lib,
  pkgs,
  ...
}: {
  # Translated from linux/vim_config, which dotfiles_symlink.sh still uses on
  # non-NixOS machines. Keep the two in step.
  programs.vim = {
    enable = true;
    # Plain vim instead of vim-full (no GUI, ruby, python...).
    packageConfigurable = pkgs.vim;
    # The module always appends vim-sensible; the settings below are the whole config.
    plugins = lib.mkForce [];

    settings = {
      number = true;
      relativenumber = true;
      ignorecase = true;
      smartcase = true;
      expandtab = true;
      tabstop = 2;
      shiftwidth = 2;
      hidden = true;
      history = 1000;
    };

    extraConfig = ''
      set nocompatible
      filetype plugin indent on
      syntax enable

      " UI
      set showcmd
      set cursorline
      set wildmenu
      set showmatch
      let &t_SI = "\e[6 q"
      let &t_EI = "\e[2 q"

      " Search
      set incsearch
      set hlsearch

      " Indentation
      set softtabstop=2
      set autoindent
      set smartindent

      " Performance
      set lazyredraw
      set ttyfast

      " No backup or swap files
      set nobackup
      set nowritebackup
      set noswapfile

      set encoding=utf-8
      set backspace=indent,eol,start
      set scrolloff=5
      set wrap
      set linebreak
      set autochdir

      " Key mappings
      let mapleader = " "
      nnoremap <esc> :noh<return><esc>
      nnoremap <leader>w :w<CR>
      nnoremap <leader>q :q<CR>
      nnoremap <C-h> <C-w>h
      nnoremap <C-j> <C-w>j
      nnoremap <C-k> <C-w>k
      nnoremap <C-l> <C-w>l
      nnoremap <A-j> :m .+1<CR>==
      nnoremap <A-k> :m .-2<CR>==
      vnoremap <A-j> :m '>+1<CR>gv=gv
      vnoremap <A-k> :m '<-2<CR>gv=gv

      set list
      set listchars=trail:·,tab:→\ ,nbsp:␣

      if &term =~ '256color'
        set t_Co=256
      endif
    '';
  };
}
