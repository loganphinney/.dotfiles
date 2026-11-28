{
  pkgs,
  inputs,
  lib,
  ...
}:
{
  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  home = {
    stateVersion = "25.11";
    username = "loganphinney";
    homeDirectory = "/Users/loganphinney";
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      FZF_COMPLETION_DIR_OPTS = "--no-preview --walker=dir,follow,hidden";
    };
    packages = with pkgs; [
      vlc-bin
      iterm2
      qbittorrent
      rectangle
      lavat
      cmatrix
    ];
    file = {
      ".config/zsh-patina/config.toml".text = ''
        [highlighting]
        theme = "file:$HOME/.config/zsh-patina/rose-pine.toml"
      '';
      ".config/zsh-patina/rose-pine.toml".text = ''
        "comment" = "#6e6a86"
        "string" = "blue"
        "keyword" = { foreground = "#6e6a86", bold = true }
        "variable.parameter" = "blue"
        "dynamic.callable" = "green"
        "dynamic.path" = { foreground = "magenta", underline = false }
        [metadata]
        extends = "patina"
      '';
    };
  };
  programs = {
    zsh = {
      enable = true;
      enableCompletion = true;
      completionInit = ''
        fpath=(/run/current-system/sw/share/zsh/site-functions /run/current-system/sw/share/zsh/$ZSH_VERSION/functions $fpath)
        autoload -Uz compinit bashcompinit
        compinit -C; bashcompinit
      '';
      initContent =
        let
          prompt = lib.mkOrder 500 ''
            PROMPT='%B%F{2}[%1~]%f%b%F{8}%#%f '
          '';
          misc = lib.mkOrder 1500 ''
            bindkey "\e[3~" delete-char
          '';
        in
        lib.mkMerge [
          prompt
          misc
        ];
      shellAliases = {
        "~" = "cd $HOME";
        "-" = "cd -";
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        cl = "clear";
        ls = "eza";
        la = "eza -a";
        ll = "eza -aglo";
        l = "eza -glo";
        lt = "eza -T";
        l1 = "eza -1";
        nv = "nvim";
        nvsu = "sudo -E nvim";
        lg = "lazygit";
        lava = "lavat -c black -k magenta -s 3";
        cmatrix = "cmatrix -C magenta";
        nixed = "nvim -c 'cd $NH_DARWIN_FLAKE' $NH_DARWIN_FLAKE";
        nixupdate = "sudo darwin-rebuild switch --flake $NH_DARWIN_FLAKE";
        nixupgrade = "sudo nix flake update --flake $NH_DARWIN_FLAKE";
        nhupdate = "nh darwin switch --no-rom";
        nhupgrade = "nh darwin switch -u --no-rom";
      };
      plugins = [
        {
          name = "zsh-patina";
          src = pkgs.zsh-patina.src;
        }
      ];
    };
    kitty = {
      enable = true;
      font.name = "Hack Nerd Font Mono";
      font.size = 12;
      shellIntegration.mode = "no-rc no-title";
      settings = {
        sync_to_monitor = true;
        cursor_shape = "beam";
        cursor_trail = 1;
        cursor_trail_decay = "0.1 0.3";
        enable_audio_bell = false;
        tab_bar_style = "slant";
        tab_bar_align = "right";
        window_padding_width = 2;
        remember_window_size = false;
        initial_window_width = "120c";
        initial_window_height = "40c";
        foreground = "#e0def4";
        background = "#191724";
        selection_foreground = "#e0def4";
        selection_background = "#403d52";
        cursor = "#e0def4";
        cursor_text_color = "#e0def4";
        url_color = "#c4a7e7";
        active_tab_foreground = "#e0def4";
        active_tab_background = "#26233a";
        inactive_tab_foreground = "#6e6a86";
        inactive_tab_background = "#191724";
        active_border_color = "#21202e";
        inactive_border_color = "#21202e";
        macos_titlebar_color = "background";
        color0 = "#26233a";
        color8 = "#6e6a86";
        color1 = "#eb6f92";
        color9 = "#eb6f92";
        color2 = "#3e8fb0";
        color10 = "#3e8fb0";
        color3 = "#f6c177";
        color11 = "#f6c177";
        color4 = "#9ccfd8";
        color12 = "#9ccfd8";
        color5 = "#c4a7e7";
        color13 = "#c4a7e7";
        color6 = "#ebbcba";
        color14 = "#ebbcba";
        color7 = "#e0def4";
        color15 = "#e0def4";
      };
    };
    tmux = {
      enable = true;
      terminal = "xterm-kitty";
      baseIndex = 1;
      mouse = true;
      focusEvents = true;
      clock24 = true;
      shortcut = "s";
      extraConfig = ''
        set -s extended-keys on
        set -g set-clipboard external
        set -g status-position top
        set -g renumber-windows on
        set -g pane-border-lines "single"
        set -g pane-border-style "fg=#21202e"
        set -g pane-active-border-style "fg=#21202e"
        bind "|" split-window -h -c "#{pane_current_path}"
        bind "\\" split-window -fh -c "#{pane_current_path}"
        bind "-" split-window -v -c "#{pane_current_path}"
        bind "_" split-window -fv -c "#{pane_current_path}"
        bind -n WheelUpPane if -F "#{mouse_any_flag}" "send-keys -M" "select-pane -t=; copy-mode -e; send-keys -M"
        bind -n WheelDownPane select-pane -t=\; send-keys -M
        bind -n C-MouseUp1Pane swap-pane -s@
      '';
      plugins = with pkgs.tmuxPlugins; [
        {
          plugin = (
            mkTmuxPlugin {
              pluginName = "rose-pine-tmux";
              version = "1-unstable-2026-11-03";
              src = pkgs.fetchFromGitHub {
                owner = "rose-pine";
                repo = "tmux";
                rev = "39e39e76f6710b40a4b66222c6688ece1da8d3a4";
                hash = "sha256-Uv+j4sV+EO1RuQW73637S2DaZtNKJEpI3DNuOxmPDc4=";
              };
              rtpFilePath = "rose-pine.tmux";
              postInstall = ''
                substituteInPlace $target/rose-pine.tmux --replace-fail "#31748f" "#3e8fb0"
              '';
            }
          );
          extraConfig = ''
            set -g @rose_pine_variant 'main'
            set -g @rose_pine_bar_bg_disable 'on'
            set -g @rose_pine_bar_bg_disabled_color_option 'default'
            set -g @rose_pine_disable_active_window_menu 'on'
            set -g @rose_pine_session_icon '•'
            set -g @rose_pine_show_current_program 'on'
            set -g @rose_pine_field_separator ' '
            set -g @rose_pine_right_separator ' '
            set -g @rose_pine_status_right_prepend_section '#[fg=green]#{cpu_icon}#{cpu_percentage} #{battery_percentage}#[default] '
            set -g @rose_pine_host 'on'
            set -g @rose_pine_date_time '%m-%d-%Y %H:%M:%S'
            set -g @rose_pine_user 'on'
            set -g @rose_pine_directory 'on'
          '';
        }
        cpu
        battery
      ];
    };
    nh = {
      enable = true;
      darwinFlake = "$HOME/.dotfiles/nix/mac";
    };
    git = {
      enable = true;
      ignores = [ ".DS_Store" ];
      settings = {
        user = {
          email = "logan.phinney10@gmail.com";
          name = "loganphinney";
        };
        core.editor = "nvim";
        init.defaultBranch = "main";
      };
    };
    fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultOptions = [
        "--style=full --layout=reverse --preview-window=right,66% --popup=center,95%"
        "--preview 'bat --color=always --theme=rose-pine --style=-numbers,-header,-grid,-changes {}'"
      ];
      historyWidget.options = [ "--no-preview --popup=center,66%" ];
      changeDirWidget.options = [ "--no-preview --popup=center,66%" ];
      fileWidget.options = [ "--preview-window=right,66%" ];
      colors = {
        fg = "#908caa";
        bg = "#191724";
        hl = "#ebbcba";
        "fg+" = "#e0def4";
        "bg+" = "#26233a";
        "hl+" = "#ebbcba";
        border = "#403d52";
        header = "#3e8fb0";
        gutter = "#191724";
        spinner = "#f6c177";
        info = "#9ccfd8";
        pointer = "#c4a7e7";
        marker = "#eb6f92";
        prompt = "#908caa";
      };
    };
    bat = {
      enable = true;
      config = {
        paging = "never";
        color = "always";
        theme = "rose-pine";
        style = "-numbers,-header,-grid,-changes";
      };
      themes.rose-pine = {
        src = pkgs.applyPatches {
          src = pkgs.fetchFromGitHub {
            owner = "rose-pine";
            repo = "tm-theme";
            rev = "6d556734541ccb04172e81fd58de4a35fff72d19";
            sha256 = "0sk4aq8ia5rh6p4vgmxc6449ypmn8lzr6czv7vfvc1wvabdwdrz7";
          };
          file = "dist/rose-pine.tmTheme";
          postPatch = ''
            substituteInPlace dist/rose-pine.tmTheme --replace-fail "#31748f" "#3e8fb0"
          '';
        };
      };
    };
    vim = {
      enable = true;
      packageConfigurable = pkgs.vim-full.override { guiSupport = "none"; };
      plugins = [
        (pkgs.vimUtils.buildVimPlugin {
          pname = "rose-pine-vim";
          version = "2026-06-05";
          src = pkgs.fetchFromGitHub {
            owner = "rose-pine";
            repo = "vim";
            rev = "d7bc0ccbbd71d632f5737a1a880a0ed32d1be6bf";
            sha256 = "1qia0hbcjfba4w4s6ax4l99f0hnnc1vqjkkhvgpicpk7jzq51r6h";
          };
          postInstall = ''
            substituteInPlace $out/colors/rosepine.vim --replace-fail "#31748f" "#3e8fb0"
          '';
        })
      ];
      extraConfig = ''
        set termguicolors
        set mouse=a
        syntax on
        set number
        set relativenumber
        set tabstop=4
        set softtabstop=4
        set shiftwidth=4
        set expandtab
        set smarttab
        set autoindent
        set smartindent
        set scrolloff=4
        set wildmenu
        set ignorecase
        set smartcase
        set nohlsearch
        set nowrap
        set signcolumn=yes
        let g:disable_bg = 1
        colorscheme rosepine
        highlight StatusLine guibg=NONE ctermbg=NONE
        highlight StatusLineNC guibg=NONE ctermbg=NONE
        let &t_SI = "\e[5 q"
        let &t_SR = "\e[3 q"
        let &t_EI = "\e[2 q"
        let &t_ti .= "\e[2 q"
        let &t_te .= "\e[0 q"
      '';
    };
    jq = {
      enable = true;
      colors = {
        null = "1;90";
        false = "0;39";
        true = "0;39";
        numbers = "0;39";
        strings = "0;37";
        arrays = "1;90";
        objects = "1;90";
        objectKeys = "0;32";
      };
    };
    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        dark = true;
        hunk-header-style = "omit";
        minus-style = "red normal";
        minus-emph-style = "red normal";
        plus-style = "green normal";
        plus-emph-style = "green normal";
        line-numbers-minus-style = "red";
        line-numbers-plus-style = "green";
        line-numbers-zero-style = "#524f67";
        zero-style = "#524f67 normal";
        file-style = "bold cyan";
        file-decoration-style = "magenta ul";
        line-numbers-right-style = "#21202e";
        syntax-theme = "none";
      };
    };
    lazygit = {
      enable = true;
      settings = {
        promptToReturnFromSubprocess = false;
        gui.theme.inactiveBorderColor = [ "#6e6a86" ];
        git.diffRenderers = [
          { command = "delta --paging=never"; }
          {
            command = builtins.replaceStrings [ "\n" ] [ " " ] ''
              delta --paging=never
              --plus-style="syntax normal" --plus-emph-style="syntax normal"
              --syntax-theme=rose-pine
            '';
          }
        ];
      };
    };
    eza = {
      enable = true;
      extraOptions = [ "--short-nix" ];
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      config.global = {
        warn_timeout = 0;
        hide_env_diff = true;
        log_format = "-";
      };
    };
  };
}
