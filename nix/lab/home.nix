{
  pkgs,
  inputs,
  lib,
  ...
}:
let
  c = {
    base = "#191724";
    surface = "#1f1d2e";
    overlay = "#26233a";
    muted = "#6e6a86";
    subtle = "#908caa";
    text = "#e0def4";
    love = "#eb6f92";
    gold = "#f6c177";
    rose = "#ebbcba";
    pine = "#3e8fb0";
    pine-orig = "#31748f";
    foam = "#9ccfd8";
    iris = "#c4a7e7";
    hlLow = "#21202e";
    hlMed = "#403d52";
    hlHigh = "#524f67";
  };
in
{
  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  home = {
    username = "loganp";
    homeDirectory = "/home/loganp";
    stateVersion = "26.05";
    sessionPath = [ "$HOME/scripts" ];
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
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
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      '';
      history = {
        size = 250000;
        share = true;
        append = true;
        ignoreDups = true;
        ignoreAllDups = true;
        findNoDups = true;
        expireDuplicatesFirst = true;
      };
      setOptions = [
        "HIST_REDUCE_BLANKS"
        "LIST_PACKED"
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
        l = "eza -glo";
        ll = "eza -aglo";
        l1 = "eza -1";
        lt = "eza -T";
        nv = "nvim";
        nvsu = "sudo -E nvim";
        lg = "lazygit";
        nixed = "nvim -c 'cd $NH_FLAKE' $NH_FLAKE";
        nixupdate = "sudo nixos-rebuild switch --flake $NH_FLAKE";
        nixupgrade = "sudo nix flake update --flake $NH_FLAKE";
        nhupdate = "nh os switch --no-rom";
        nhupgrade = "nh os switch -u";
        nhclean = "nh clean all -k 3";
      };
      plugins = [
        {
          name = "zsh-patina";
          src = pkgs.zsh-patina.src;
        }
      ];
      initContent =
        let
          prompt = lib.mkOrder 500 ''
            PROMPT="%B%F{2}[lab:%1~]%f%b%F{8}%#%f "
          '';
          misc = lib.mkOrder 1000 ''
            source <(kubectl completion zsh)
          '';
        in
        lib.mkMerge [
          prompt
          misc
        ];
    };
    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
      config.global = {
        warn_timeout = "60s";
        hide_env_diff = true;
        log_format = "-";
      };
    };
    tmux = {
      enable = true;
      baseIndex = 1;
      mouse = true;
      focusEvents = true;
      clock24 = true;
      escapeTime = 0;
      historyLimit = 50000;
      shortcut = "s";
      extraConfig = ''
        set -g default-terminal "xterm-256color"
        set -as terminal-overrides ',xterm*:Tc'
        set -s extended-keys on
        set -g set-clipboard external
        set -g renumber-windows on
        set -g status-position top
        set -g pane-border-lines "single"
        set -g pane-border-style "fg=#21202e"
        set -g pane-active-border-style "fg=#21202e"
        set -ga terminal-overrides '*:Ss=\E[%p1%d q:Se=\E[5 q'
        set -g mode-keys vi
        bind "|" split-window -h -c "#{pane_current_path}"
        bind "\\" split-window -fh -c "#{pane_current_path}"
        bind "-" split-window -v -c "#{pane_current_path}"
        bind "_" split-window -fv -c "#{pane_current_path}"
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
            set -g @rose_pine_session_icon '•'
            set -g @rose_pine_date_time '%b-%d-%Y %H:%M:%S'
            set -g @rose_pine_disable_active_window_menu 'on'
            set -g @rose_pine_show_current_program 'on'
            set -g @rose_pine_host 'on'
            set -g @rose_pine_user 'on' 
            set -g @rose_pine_directory 'on'
            set -g @rose_pine_field_separator ' '
            set -g @rose_pine_right_separator ' '
            set -g @rose_pine_status_right_prepend_section '#[fg=green]#{cpu_icon}#{cpu_percentage}#[default]'
          '';
        }
        cpu
      ];
    };
    vim = {
      enable = true;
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
        set wildmenu
        set ignorecase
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
        let &t_ti = "\e[2 q"
        let &t_te = "\e[0 q"
      '';
    };
    eza = {
      enable = true;
      extraOptions = [
        "--group-directories-first"
        "--short-nix"
      ];
    };
    fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultOptions = [
        "--style=full --layout=reverse --popup=center,90%"
        "--preview 'bat --color=always --theme=rose-pine --style=-numbers,-header,-grid,+changes {}'"
      ];
      historyWidget.options = [ "--popup=center,66% --no-preview" ];
      changeDirWidget.options = [ "--popup=center,66% --no-preview" ];
      fileWidget.options = [ "--preview-window=right:66%" ];
      colors = {
        fg = "#908caa";
        bg = "#191724";
        hl = "#ebbcba";
        "fg+" = "#e0def4";
        "bg+" = "#26233a";
        "hl+" = "#ebbcba";
        border = "#403d52";
        header = "#31748f";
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
    jq = {
      enable = true;
      colors = {
        null = "0;90";
        false = "0;39";
        true = "0;39";
        numbers = "0;39";
        strings = "0;37";
        arrays = "1;90";
        objects = "1;90";
        objectKeys = "0;34";
      };
    };
    lazygit = {
      enable = true;
      settings = {
        promptToReturnFromSubprocess = false;
        gui.theme = {
          inactiveBorderColor = [ "#6e6a86" ];
        };
        git = {
          diffRenderers = [
            {
              command = builtins.replaceStrings [ "\n" ] [ " " ] ''
                delta --dark --paging=never --hunk-header-style=omit
                --minus-style="red normal" --minus-emph-style="red normal"
                --plus-style="green normal" --plus-emph-style="green normal"
                --line-numbers-minus-style="red" --line-numbers-plus-style="green"
                --line-numbers-zero-style="#524f67" --zero-style="#524f67 normal"
                --file-style="bold cyan" --file-decoration-style="magenta ul"
                --line-numbers-right-style="#21202e" --syntax-theme=none
              '';
            }
            {
              command = builtins.replaceStrings [ "\n" ] [ " " ] ''
                delta --dark --paging=never --hunk-header-style=omit
                --minus-style="red normal" --minus-emph-style="red normal"
                --plus-style="syntax normal" --plus-emph-style="syntax normal"
                --line-numbers-minus-style="red" --line-numbers-plus-style="green"
                --line-numbers-zero-style="#524f67" --zero-style="#524f67 normal"
                --file-style="bold cyan" --file-decoration-style="magenta ul"
                --line-numbers-right-style="#21202e" --syntax-theme=rose-pine
              '';
            }
          ];
        };
      };
    };
    k9s = {
      enable = true;
      settings = {
        k9s = {
          refreshRate = 3;
          logger.textWrap = true;
          ui = {
            enableMouse = true;
            logoless = true;
            noIcons = true;
            reactive = true;
            skin = "rose-pine";
          };
        };
      };
      skins.rose-pine = {
        k9s = {
          body = {
            fgColor = c.text;
            bgColor = c.base;
            logoColor = c.iris;
          };
          prompt = {
            fgColor = c.text;
            bgColor = c.surface;
            suggestColor = c.foam;
          };
          info = {
            fgColor = c.pine;
            sectionColor = c.text;
          };
          help = {
            fgColor = c.text;
            bgColor = c.base;
            sectionColor = c.pine;
            keyColor = c.foam;
            numKeyColor = c.rose;
          };
          dialog = {
            fgColor = c.text;
            bgColor = c.overlay;
            buttonFgColor = c.base;
            buttonBgColor = c.text;
            buttonFocusFgColor = c.base;
            buttonFocusBgColor = c.iris;
            labelFgColor = c.rose;
            fieldFgColor = c.text;
          };
          frame = {
            border = {
              fgColor = c.hlMed;
              focusColor = c.iris;
            };
            menu = {
              fgColor = c.text;
              fgStyle = "dim";
              keyColor = c.foam;
              numKeyColor = c.rose;
            };
            crumbs = {
              fgColor = c.text;
              bgColor = c.iris;
              activeColor = c.rose;
            };
            title = {
              fgColor = c.text;
              bgColor = c.surface;
              highlightColor = c.iris;
              counterColor = c.gold;
              filterColor = c.pine;
            };
            status = {
              newColor = c.foam;
              modifyColor = c.iris;
              addColor = c.pine;
              pendingColor = c.gold;
              errorColor = c.love;
              highlightColor = c.rose;
              killColor = c.iris;
              completedColor = c.subtle;
            };
          };
          views = {
            table = {
              fgColor = c.text;
              bgColor = c.base;
              cursorFgColor = c.surface;
              cursorBgColor = c.hlMed;
              markColor = c.pine;
              header = {
                fgColor = c.gold;
                bgColor = c.base;
                sorterColor = c.rose;
              };
            };
            xray = {
              fgColor = c.text;
              bgColor = c.base;
              cursorColor = c.hlHigh;
              cursorTextColor = c.text;
              graphicColor = c.iris;
              showIcons = false;
            };
            charts = {
              bgColor = c.base;
              chartBgColor = c.surface;
              dialBgColor = c.overlay;
              defaultDialColors = [
                c.iris
                c.foam
                c.pine
                c.gold
                c.rose
                c.love
              ];
              defaultChartColors = [
                c.iris
                c.foam
                c.pine
                c.gold
                c.rose
                c.love
              ];
              resourceColors = {
                cpu = [
                  c.iris
                  c.foam
                ];
                mem = [
                  c.gold
                  c.love
                ];
              };
            };
            yaml = {
              keyColor = c.pine;
              valueColor = c.text;
              colonColor = c.subtle;
            };
            logs = {
              fgColor = c.text;
              bgColor = c.base;
              indicator = {
                fgColor = c.text;
                bgColor = c.surface;
                toggleOnColor = c.pine;
                toggleOffColor = c.subtle;
              };
            };
          };
        };
      };
    };
  };
  home.file = {
    ".config/zsh-patina/config.toml".text = ''
      [highlighting]
      theme = "file:$HOME/.config/zsh-patina/rose-pine.toml"
    '';
    ".config/zsh-patina/rose-pine.toml".text = ''
      "comment" = "#6e6a86"
      "string" = "blue"
      "keyword" = "#6e6a86"
      "variable.parameter" = "blue"
      "dynamic.callable" = "green"
      "dynamic.path" = { foreground = "magenta", underline = false }
      [metadata]
      extends = "patina"
    '';
  };
}
