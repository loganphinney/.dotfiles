{
  pkgs,
  lib,
  inputs,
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
    stateVersion = "25.11";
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
        lava = "lavat -c black -k magenta -s 3";
        cmatrix = "cmatrix -C magenta";
        nixed = "nvim -c 'cd $NH_FLAKE' $NH_FLAKE";
        nixupdate = "sudo nixos-rebuild switch --flake $NH_FLAKE";
        nixupgrade = "sudo nix flake update --flake $NH_FLAKE";
        nhupdate = "nh os switch --no-rom";
        nhupgrade = "nh os switch -u";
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
            PROMPT="%B%F{2}[%1~]%f%b%F{8}%#%f "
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
    kitty = {
      enable = true;
      font.name = "Hack Nerd Font Mono";
      font.size = 11;
      shellIntegration.mode = "no-rc no-title";
      settings = {
        sync_to_monitor = true;
        cursor_shape = "beam";
        cursor_trail = 1;
        cursor_trail_decay = "0.1 0.3";
        enable_audio_bell = false;
        tab_bar_style = "slant";
        tab_bar_align = "right";
        remember_window_size = false;
        initial_window_width = "120c";
        initial_window_height = "40c";
        window_padding_width = 3;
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
        wayland_titlebar_color = "#191724";
        hide_window_decorations = "titlebar-only";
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
      escapeTime = 0;
      historyLimit = 50000;
      shortcut = "s";
      extraConfig = ''
        set -s extended-keys on
        set -g set-clipboard external
        set -g renumber-windows on
        set -g status-position top
        set -g pane-border-lines "single"
        set -g pane-border-style "fg=#21202e"
        set -g pane-active-border-style "fg=#21202e"
        set -ga terminal-overrides '*:Ss=\E[%p1%d q:Se=\E[ q'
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
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      config.global = {
        warn_timeout = "60s";
        hide_env_diff = true;
        log_format = "-";
      };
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
    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        dark = true;
        syntax-theme = "none";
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
        gui.theme.inactiveBorderColor = [ "#6e6a86" ];
        git.diffRenderers = [
          { command = "delta --paging=never"; }
          {
            command = builtins.replaceStrings [ "\n" ] [ " " ] ''
              delta --paging=never --syntax-theme=rose-pine
              --plus-style="syntax normal" --plus-emph-style="syntax normal"
            '';
          }
        ];
      };
    };
    obsidian = {
      enable = true;
      vaults.notes = {
        target = "Documents/Notes";
        settings = {
          themes = [
            {
              pkg = pkgs.fetchFromGitHub {
                owner = "rose-pine";
                repo = "obsidian";
                rev = "08a7e5d35eb7c502a228f6a5ecfa4b3426dd9f7e";
                hash = "sha256-CCpuikEQ0XjG9+buYe4dupIOM0j44EQ0fxnSPWRc+b4=";
              };
              enable = true;
            }
          ];
          cssSnippets = [
            {
              name = "wide-body";
              enable = true;
              text = "body { --file-line-width: 33vw; }";
            }
          ];
        };
      };
    };
    niri = {
      enable = true;
      settings = {
        hotkey-overlay.skip-at-startup = true;
        spawn-at-startup = [ { command = [ "noctalia" ]; } ];
        outputs."dp-2".mode = {
          width = 2560;
          height = 1440;
          refresh = 239.970;
        };
        layout = {
          gaps = 0;
          border.enable = false;
          border.active = {
            color = "#403d52";
          };
          border.inactive = {
            color = "#21202e";
          };
          border.width = 2;
          focus-ring.enable = false;
          default-column-width.proportion = 0.5;
          always-center-single-column = true;
        };
        overview = {
          backdrop-color = "#000000"; # "#191724";
          zoom = 0.666;
        };
        cursor.theme = "BreezeX-RosePine-Linux";
        binds = {
          "Mod+Shift+Slash".action.show-hotkey-overlay = [ ];
          "Mod+Space".action.spawn-sh = "noctalia msg panel-toggle launcher";
          "Mod+Ctrl+Q".action.spawn-sh = "noctalia msg session lock";
          "Mod+T".action.spawn = "kitty";
          "Mod+B".action.spawn = "firefox";
          "Mod+N".action.spawn-sh = "nautilus -w ~";
          "XF86AudioRaiseVolume" = {
            action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0";
            allow-when-locked = true;
          };
          "XF86AudioLowerVolume" = {
            action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-";
            allow-when-locked = true;
          };
          "XF86AudioMute" = {
            action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
            allow-when-locked = true;
          };
          "XF86AudioMicMute" = {
            action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
            allow-when-locked = true;
          };
          "XF86AudioPlay" = {
            action.spawn-sh = "playerctl play-pause";
            allow-when-locked = true;
          };
          "XF86AudioStop" = {
            action.spawn-sh = "playerctl stop";
            allow-when-locked = true;
          };
          "XF86AudioPrev" = {
            action.spawn-sh = "playerctl previous";
            allow-when-locked = true;
          };
          "XF86AudioNext" = {
            action.spawn-sh = "playerctl next";
            allow-when-locked = true;
          };
          "XF86MonBrightnessUp" = {
            action.spawn = [
              "brightnessctl"
              "--class=backlight"
              "set"
              "+10%"
            ];
            allow-when-locked = true;
          };
          "XF86MonBrightnessDown" = {
            action.spawn = [
              "brightnessctl"
              "--class=backlight"
              "set"
              "10%-"
            ];
            allow-when-locked = true;
          };
          "Mod+O" = {
            action.toggle-overview = [ ];
            repeat = false;
          };
          "Mod+Q" = {
            action.close-window = [ ];
            repeat = false;
          };
          "Mod+Left".action.focus-column-left = [ ];
          "Mod+Down".action.focus-window-down = [ ];
          "Mod+Up".action.focus-window-up = [ ];
          "Mod+Right".action.focus-column-right = [ ];
          "Mod+H".action.focus-column-left = [ ];
          "Mod+J".action.focus-window-down = [ ];
          "Mod+K".action.focus-window-up = [ ];
          "Mod+L".action.focus-column-right = [ ];
          "Mod+Ctrl+Left".action.move-column-left = [ ];
          "Mod+Ctrl+Down".action.move-window-down = [ ];
          "Mod+Ctrl+Up".action.move-window-up = [ ];
          "Mod+Ctrl+Right".action.move-column-right = [ ];
          "Mod+Ctrl+H".action.move-column-left = [ ];
          "Mod+Ctrl+J".action.move-window-down = [ ];
          "Mod+Ctrl+K".action.move-window-up = [ ];
          "Mod+Ctrl+L".action.move-column-right = [ ];
          "Mod+Home".action.focus-column-first = [ ];
          "Mod+End".action.focus-column-last = [ ];
          "Mod+Ctrl+Home".action.move-column-to-first = [ ];
          "Mod+Ctrl+End".action.move-column-to-last = [ ];
          "Mod+Shift+Left".action.focus-monitor-left = [ ];
          "Mod+Shift+Down".action.focus-monitor-down = [ ];
          "Mod+Shift+Up".action.focus-monitor-up = [ ];
          "Mod+Shift+Right".action.focus-monitor-right = [ ];
          "Mod+Shift+H".action.focus-monitor-left = [ ];
          "Mod+Shift+J".action.focus-monitor-down = [ ];
          "Mod+Shift+K".action.focus-monitor-up = [ ];
          "Mod+Shift+L".action.focus-monitor-right = [ ];
          "Mod+Shift+Ctrl+Left".action.move-column-to-monitor-left = [ ];
          "Mod+Shift+Ctrl+Down".action.move-column-to-monitor-down = [ ];
          "Mod+Shift+Ctrl+Up".action.move-column-to-monitor-up = [ ];
          "Mod+Shift+Ctrl+Right".action.move-column-to-monitor-right = [ ];
          "Mod+Shift+Ctrl+H".action.move-column-to-monitor-left = [ ];
          "Mod+Shift+Ctrl+J".action.move-column-to-monitor-down = [ ];
          "Mod+Shift+Ctrl+K".action.move-column-to-monitor-up = [ ];
          "Mod+Shift+Ctrl+L".action.move-column-to-monitor-right = [ ];
          "Mod+Page_Down".action.focus-workspace-down = [ ];
          "Mod+Page_Up".action.focus-workspace-up = [ ];
          "Mod+U".action.focus-workspace-down = [ ];
          "Mod+I".action.focus-workspace-up = [ ];
          "Mod+Ctrl+Page_Down".action.move-column-to-workspace-down = [ ];
          "Mod+Ctrl+Page_Up".action.move-column-to-workspace-up = [ ];
          "Mod+Ctrl+U".action.move-column-to-workspace-down = [ ];
          "Mod+Ctrl+I".action.move-column-to-workspace-up = [ ];
          "Mod+Shift+Page_Down".action.move-workspace-down = [ ];
          "Mod+Shift+Page_Up".action.move-workspace-up = [ ];
          "Mod+Shift+U".action.move-workspace-down = [ ];
          "Mod+Shift+I".action.move-workspace-up = [ ];
          "Mod+WheelScrollDown" = {
            action.focus-workspace-down = [ ];
            cooldown-ms = 150;
          };
          "Mod+WheelScrollUp" = {
            action.focus-workspace-up = [ ];
            cooldown-ms = 150;
          };
          "Mod+Ctrl+WheelScrollDown" = {
            action.move-column-to-workspace-down = [ ];
            cooldown-ms = 150;
          };
          "Mod+Ctrl+WheelScrollUp" = {
            action.move-column-to-workspace-up = [ ];
            cooldown-ms = 150;
          };
          "Mod+WheelScrollRight".action.focus-column-right = [ ];
          "Mod+WheelScrollLeft".action.focus-column-left = [ ];
          "Mod+Ctrl+WheelScrollRight".action.move-column-right = [ ];
          "Mod+Ctrl+WheelScrollLeft".action.move-column-left = [ ];
          "Mod+Shift+WheelScrollDown".action.focus-column-right = [ ];
          "Mod+Shift+WheelScrollUp".action.focus-column-left = [ ];
          "Mod+Ctrl+Shift+WheelScrollDown".action.move-column-right = [ ];
          "Mod+Ctrl+Shift+WheelScrollUp".action.move-column-left = [ ];
          "Mod+1".action.focus-workspace = 1;
          "Mod+2".action.focus-workspace = 2;
          "Mod+3".action.focus-workspace = 3;
          "Mod+4".action.focus-workspace = 4;
          "Mod+5".action.focus-workspace = 5;
          "Mod+6".action.focus-workspace = 6;
          "Mod+7".action.focus-workspace = 7;
          "Mod+8".action.focus-workspace = 8;
          "Mod+9".action.focus-workspace = 9;
          "Mod+Ctrl+1".action.move-column-to-workspace = 1;
          "Mod+Ctrl+2".action.move-column-to-workspace = 2;
          "Mod+Ctrl+3".action.move-column-to-workspace = 3;
          "Mod+Ctrl+4".action.move-column-to-workspace = 4;
          "Mod+Ctrl+5".action.move-column-to-workspace = 5;
          "Mod+Ctrl+6".action.move-column-to-workspace = 6;
          "Mod+Ctrl+7".action.move-column-to-workspace = 7;
          "Mod+Ctrl+8".action.move-column-to-workspace = 8;
          "Mod+Ctrl+9".action.move-column-to-workspace = 9;
          "Mod+BracketLeft".action.consume-or-expel-window-left = [ ];
          "Mod+BracketRight".action.consume-or-expel-window-right = [ ];
          "Mod+Comma".action.consume-window-into-column = [ ];
          "Mod+Period".action.expel-window-from-column = [ ];
          "Mod+R".action.switch-preset-column-width = [ ];
          "Mod+Shift+R".action.switch-preset-window-height = [ ];
          "Mod+Ctrl+R".action.reset-window-height = [ ];
          "Mod+F".action.maximize-column = [ ];
          "Mod+Shift+F".action.fullscreen-window = [ ];
          #"Mod+M".action.maximize-window-to-edges = [ ];
          "Mod+Ctrl+F".action.expand-column-to-available-width = [ ];
          "Mod+C".action.center-column = [ ];
          "Mod+Ctrl+C".action.center-visible-columns = [ ];
          "Mod+Minus".action.set-column-width = "-10%";
          "Mod+Equal".action.set-column-width = "+10%";
          "Mod+Shift+Minus".action.set-window-height = "-10%";
          "Mod+Shift+Equal".action.set-window-height = "+10%";
          "Mod+V".action.toggle-window-floating = [ ];
          "Mod+Shift+V".action.switch-focus-between-floating-and-tiling = [ ];
          "Mod+W".action.toggle-column-tabbed-display = [ ];
          "Print".action.screenshot = [ ];
          "Ctrl+Print".action.screenshot-screen = [ ];
          "Alt+Print".action.screenshot-window = [ ];
          "Mod+Escape" = {
            action.toggle-keyboard-shortcuts-inhibit = [ ];
            allow-inhibiting = false;
          };
          "Mod+Shift+E".action.quit = [ ];
          "Ctrl+Alt+Delete".action.quit = [ ];
          "Mod+Shift+P".action.power-off-monitors = [ ];
        };
      };
    };
    noctalia = {
      enable = true;
      checkConfig = true;
      package =
        let
          fivesevenzero = fetchTarball {
            url = "https://github.com/NixOS/nixpkgs/archive/d17d4d68d6be8fd27e6238db93c19eaf165d5d00.tar.gz";
            sha256 = "sha256-tRLepHDE2dvPNm+ZOLXbBMCdPoIL1lLP1+Yrwt5s0pQ=";
          };
          pinnedPkgs = import fivesevenzero { system = pkgs.system; };
        in
        pinnedPkgs.noctalia;
      settings = {
        bar.widgets = {
          auto_hide = true;
          reserve_space = false;
          margin_edge = 0;
          margin_ends = 0;
          padding = 9;
          radius = 0;
          shadow = false;
          thickness = 28;
          widget_spacing = 9;
          start = [
            "launcher"
            "cpu"
            "temp"
            "ram"
            "network_rx"
            "sysmon"
          ];
          center = [ "workspaces" ];
          end = [
            "caffeine"
            "weather"
            "notifications"
            "clock"
            "w-engine-widget"
            "control-center"
            "session"
          ];
        };
        plugins.enabled = [ "tadomika_ari/w-engine" ];
        widget = {
          launcher.glyph = "terminal-2";
          cpu = {
            visualization = "none";
            stat = "cpu_temp";
          };
          temp = {
            visualization = "none";
            stat = "gpu_temp";
          };
          ram = {
            visualization = "none";
            stat = "ram_pct";
          };
          sysmon = {
            visualization = "none";
            stat = "disk_free";
          };
          network_rx.visualization = "none";
          weather.show_condition = false;
          notifications.hide_when_no_unread = true;
          clock.format = "{:%H:%M:%S}";
          control-center.glyph = "layout-dashboard";
          session.glyph = "power";
          w-engine-widget.type = "tadomika_ari/w-engine:w-engine-widget";
        };
        control_center.shortcuts = [
          { type = "wifi"; }
          { type = "bluetooth"; }
          { type = "power_profile"; }
          { type = "clipboard"; }
        ];
        desktop_widgets = {
          enabled = false;
          schema_version = 2;
          widget_order = [ ];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = { };
        };
        dock.auto_hide = true;
        idle = {
          behavior_order = [
            "lock"
            "screen-off"
            "lock-and-suspend"
          ];
          pre_action_fade_seconds = 0;
          behavior = {
            lock = {
              action = "lock";
              enabled = false;
              timeout = 1800.0;
            };
            lock-and-suspend = {
              action = "lock_and_suspend";
              enabled = false;
              timeout = 900.0;
            };
            screen-off = {
              action = "screen_off";
              enabled = true;
              timeout = 300.0;
            };
          };
        };
        location.address = "Charlotte, NC";
        lockscreen_widgets = {
          enabled = false;
          schema_version = 2;
          widget_order = [ "lockscreen-login-box@DP-2" ];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget."lockscreen-login-box@DP-2" = {
            box_height = 0.0;
            box_width = 0.0;
            cx = 1280.0;
            cy = 1317.0;
            output = "DP-2";
            rotation = 0.0;
            type = "login_box";
          };
        };
        notification.position = "bottom_left";
        shell = {
          avatar_path = "/home/loganp/Pictures/ribeye-pixel-art/rib3y3_rose-pine.png";
          time_format = "{:%H:%M:%S}";
          launcher.categories = false;
          panel = {
            launcher_placement = "attached";
            open_near_click_session = true;
          };
          screenshot.directory = "/home/loganp/Pictures/Screenshots";
        };
        theme = {
          builtin = "Rosé Pine";
          community_palette = "Rose Pine Alt";
          custom_palette = "rose-pine";
          source = "custom";
          mode = "dark";
          templates = {
            enable_builtin_templates = false;
            enable_community_templates = false;
          };
        };
        wallpaper = {
          directory = "/home/loganp/Pictures/backgrounds-rose-pine";
          default.path = "/home/loganp/Pictures/backgrounds-rose-pine/felix-bacher--jEEnRx38wo.jpg";
          monitors.DP-2.path = "/home/loganp/Pictures/backgrounds-rose-pine/felix-bacher--jEEnRx38wo.jpg";
        };
        weather.unit = "imperial";
      };
    };
    umbriel = {
      enable = true;
      settings = {
        general = {
          autostart = [ "noctalia" ];
          xwayland = true;
          show_cheatsheet = false;
          focus_on_activate = false;
        };
        output."ASUSTek COMPUTER INC XG27AQDMES W3LMTR023783" = {
          focus_at_startup = true;
          mode = "2560x1440@239.970";
          hdr = "on";
          sdr_white = 400;
          bit_depth = 10;
          tearing = true;
        };
        layout = {
          gap = 0;
          scrolling.default_extent_fraction = 0.5;
          extent_presets = [
            0.333
            0.5
            0.667
          ];
        };
        appearance = {
          border_width = 1;
          outer_border_width = 0;
          corner_radius = 0;
          blur.enabled = false;
        };
        input.cursor.theme = "BreezeX-RosePine-Linux";
        colors.border = {
          focused = "#26233AFF";
          unfocused = "#21202EFF";
          outer = "#000000FF";
        };
        keybinds = {
          # Applications and session
          "Mod+Return" = {
            action = "spawn kitty";
            repeat = false;
          };
          "Mod+B" = {
            action = "spawn firefox";
            repeat = false;
          };
          "Mod+N" = {
            action = "spawn nautilus -w ~";
            repeat = false;
          };
          "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
          "Mod+Q" = {
            action = "window-close";
            repeat = false;
          };
          "Mod+Escape" = "session-quit";
          "Mod+Shift+Escape" = {
            action = "shortcuts-inhibit-toggle";
            allow_when_inhibited = true;
            repeat = false;
          };
          # Media, volume and brightness
          "XF86AudioRaiseVolume" = {
            action = "spawn noctalia msg volume-up";
            allow_when_locked = true;
          };
          "XF86AudioLowerVolume" = {
            action = "spawn noctalia msg volume-down";
            allow_when_locked = true;
          };
          "XF86AudioMute" = {
            action = "spawn noctalia msg volume-mute";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioPlay" = {
            action = "spawn noctalia msg media toggle";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioNext" = {
            action = "spawn noctalia msg media next";
            allow_when_locked = true;
          };
          "XF86AudioPrev" = {
            action = "spawn noctalia msg media previous";
            allow_when_locked = true;
          };
          "XF86MonBrightnessUp" = {
            action = "spawn noctalia msg brightness-up";
            allow_when_locked = true;
          };
          "XF86MonBrightnessDown" = {
            action = "spawn noctalia msg brightness-down";
            allow_when_locked = true;
          };
          # Focus and movement
          "Mod+Left" = "window-focus-left";
          "Mod+Down" = "window-focus-down";
          "Mod+Up" = "window-focus-up";
          "Mod+Right" = "window-focus-right";
          "Mod+H" = "window-focus-left";
          "Mod+J" = "window-focus-down";
          "Mod+K" = "window-focus-up";
          "Mod+L" = "window-focus-right";
          "Mod+F1" = "window-focus-next";
          "Mod+Shift+Left" = "column-move-left";
          "Mod+Shift+Down" = "window-move-down";
          "Mod+Shift+Up" = "window-move-up";
          "Mod+Shift+Right" = "column-move-right";
          # Window state and layout
          "Mod+T" = {
            action = "window-toggle-floating";
            repeat = false;
          };
          "Mod+Shift+T" = {
            action = "window-focus-switch-floating";
            repeat = false;
          };
          "Mod+P" = {
            action = "window-toggle-pinned";
            repeat = false;
          };
          "Mod+M" = {
            action = "window-toggle-maximize-to-edges";
            repeat = false;
          };
          "Mod+F" = {
            action = "window-toggle-fullscreen";
            repeat = false;
          };
          "Mod+Ctrl+F" = {
            action = "window-toggle-maximize";
            repeat = false;
          };
          "Mod+R" = "window-cycle-primary-extent";
          "Mod+Shift+R" = "window-cycle-primary-extent-back";
          "Mod+Minus" = "window-modify-primary-extent -0.02";
          "Mod+Equal" = "window-modify-primary-extent +0.02";
          "Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.02";
          "Mod+Ctrl+Equal" = "window-modify-secondary-extent +0.02";
          "Mod+Comma" = "window-consume-left";
          "Mod+Period" = "window-consume-right";
          "Mod+Ctrl+Comma" = "window-consume-from-left";
          "Mod+Ctrl+Period" = "window-consume-from-right";
          "Mod+W" = {
            action = "column-toggle-tabbed";
            repeat = false;
          };
          "Mod+Alt+Right" = "column-focus-tab-next";
          "Mod+Alt+Left" = "column-focus-tab-previous";
          "Mod+WheelUp" = "window-focus-left";
          "Mod+WheelDown" = "window-focus-right";
          "Mod+O" = {
            action = "overview-toggle";
            repeat = false;
          };
          # Workspaces
          "Mod+1" = "workspace-switch 1";
          "Mod+2" = "workspace-switch 2";
          "Mod+3" = "workspace-switch 3";
          "Mod+4" = "workspace-switch 4";
          "Mod+5" = "workspace-switch 5";
          "Mod+6" = "workspace-switch 6";
          "Mod+7" = "workspace-switch 7";
          "Mod+8" = "workspace-switch 8";
          "Mod+9" = "workspace-switch 9";
          "Mod+Shift+1" = "window-move-to-workspace 1";
          "Mod+Shift+2" = "window-move-to-workspace 2";
          "Mod+Shift+3" = "window-move-to-workspace 3";
          "Mod+Shift+4" = "window-move-to-workspace 4";
          "Mod+Shift+5" = "window-move-to-workspace 5";
          "Mod+Shift+6" = "window-move-to-workspace 6";
          "Mod+Shift+7" = "window-move-to-workspace 7";
          "Mod+Shift+8" = "window-move-to-workspace 8";
          "Mod+Shift+9" = "window-move-to-workspace 9";
          # Scratchpad
          "Mod+Shift+Space" = {
            action = "window-move-to-scratchpad";
            repeat = false;
          };
          #"Mod+Space" = "scratchpad-toggle";
          "Mod+Ctrl+Space" = {
            action = "window-restore-from-scratchpad";
            repeat = false;
          };
          "Mod+Tab" = "scratchpad-focus-next";
        };
        window_rule = [
          { blur = false; }
          {
            match.app_id = "^dev.noctalia.Noctalia$";
            default_floating = true;
            default_floating_size_px = {
              width = 1020;
              height = 900;
            };
          }
          {
            match.app_id = "^dev.noctalia.UmbrielSharePicker$";
            default_floating = true;
            default_floating_size_px = {
              width = 800;
              height = 600;
            };
          }
          {
            match.title = "^(Picture-in-Picture|Picture in picture)$";
            default_floating = true;
            default_maximize = false;
            default_position = {
              x = 20;
              y = 20;
              anchor = "bottom_right";
            };
          }
          {
            match.title = "^notificationtoasts_.+_desktop";
            default_position = {
              x = 0;
              y = 0;
              anchor = "bottom_right";
            };
            default_focused = false;
            default_pinned = true;
          }
        ];
        layer_rule = [
          {
            match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
            blur = true;
            blur_ignore_alpha = 0.5;
            blur_popups = true;
          }
          {
            match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
            blur_optimized = false;
          }
        ];
        hot_corners.top_left = {
          enabled = true;
          delay_ms = 500;
          action = "overview-open";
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
    ".config/noctalia/palettes/rose-pine.json".text = ''
      {
          "dark": {
              "mPrimary": "#ebbcba",
              "mOnPrimary": "#191724",
              "mSecondary": "#9ccfd8",
              "mOnSecondary": "#191724",
              "mTertiary": "#3e8fb0",
              "mOnTertiary": "#e0def4",
              "mError": "#eb6f92",
              "mOnError": "#191724",
              "mSurface": "#191724",
              "mOnSurface": "#e0def4",
              "mSurfaceVariant": "#26233a",
              "mOnSurfaceVariant": "#908caa",
              "mOutline": "#403d52",
              "mShadow": "#191724",
              "mHover": "#524f67",
              "mOnHover": "#e0def4",
              "terminal": {
                  "foreground": "#e0def4",
                  "background": "#191724",
                  "normal": {
                      "black": "#26233a",
                      "red": "#eb6f92",
                      "green": "#3e8fb0",
                      "yellow": "#f6c177",
                      "blue": "#9ccfd8",
                      "magenta": "#c4a7e7",
                      "cyan": "#ebbcba",
                      "white": "#e0def4"
                  },
                  "bright": {
                      "black": "#6e6a86",
                      "red": "#eb6f92",
                      "green": "#3e8fb0",
                      "yellow": "#f6c177",
                      "blue": "#9ccfd8",
                      "magenta": "#c4a7e7",
                      "cyan": "#ebbcba",
                      "white": "#e0def4"
                  },
                  "cursor": "#e0def4",
                  "cursorText": "#191724",
                  "selectionFg": "#e0def4",
                  "selectionBg": "#403d52"
              }
          },
          "light": {
              "mPrimary": "#d7827e",
              "mOnPrimary": "#faf4ed",
              "mSecondary": "#56949F",
              "mOnSecondary": "#faf4ed",
              "mTertiary": "#286983",
              "mOnTertiary": "#faf4ed",
              "mError": "#b4637a",
              "mOnError": "#faf4ed",
              "mSurface": "#fffaf3",
              "mOnSurface": "#575279",
              "mSurfaceVariant": "#f2e9e1",
              "mOnSurfaceVariant": "#797593",
              "mOutline": "#dfdad9",
              "mShadow": "#faf4ed",
              "mHover": "#cecacd",
              "mOnHover": "#575279",
              "terminal": {
                  "foreground": "#575279",
                  "background": "#faf4ed",
                  "normal": {
                      "black": "#f2e9e1",
                      "red": "#b4637a",
                      "green": "#286983",
                      "yellow": "#ea9d34",
                      "blue": "#56949F",
                      "magenta": "#907aa9",
                      "cyan": "#d7827e",
                      "white": "#575279"
                  },
                  "bright": {
                      "black": "#9893a5",
                      "red": "#b4637a",
                      "green": "#286983",
                      "yellow": "#ea9d34",
                      "blue": "#56949F",
                      "magenta": "#907aa9",
                      "cyan": "#d7827e",
                      "white": "#575279"
                  },
                  "cursor": "#575279",
                  "cursorText": "#faf4ed",
                  "selectionFg": "#575279",
                  "selectionBg": "#dfdad9"
              }
          }
      }
    '';
  };
}
