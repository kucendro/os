{
  config,
  pkgs,
  lib,
  me,
  ...
}:

{
  imports = [
    ../development/neovim.nix
    ../development/tmux.nix
    ../development/git.nix
    ../dotfiles/symlinks.nix
    ../development/docker.nix
    ../development/tools.nix
  ];

  home = {
    sessionVariables = {
      KUBECONFIG = "${config.home.homeDirectory}/.kube/work-prod:${config.home.homeDirectory}/.kube/work-test";
      PNPM_HOME = "${config.home.homeDirectory}/.local/share/pnpm";
      NPM_CONFIG_PREFIX = "${config.home.homeDirectory}/.npm";
    };

    sessionPath = [
      "${config.home.homeDirectory}/.local/share/pnpm"
      "${config.home.homeDirectory}/.npm/bin"
    ];

    packages = with pkgs; [
      fd
      lsd
      tldr
      jq
      yq
    ];

    stateVersion = "25.11";
  };

  programs.home-manager = {
    enable = true;
  };

  nix = {
    settings = {
      auto-optimise-store = !pkgs.stdenv.hostPlatform.isDarwin;
      warn-dirty = false;
      allowed-users = [
        me.name
        "root"
      ];
    };
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 3d";
    };
  };

  programs = {

    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          ForwardAgent = false;
          AddKeysToAgent = "no";
          Compression = false;
          ServerAliveInterval = 0;
          ServerAliveCountMax = 3;
          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";
          ControlMaster = "no";
          ControlPath = "~/.ssh/master-%r@%n:%p";
          ControlPersist = "no";
        };
        mac.User = me.name;
        # stockholm.User = me.name;
        edge.User = me.name;
      };
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      history.size = 10000;
      shellAliases = {
        ls = "lsd";
        cl = "clear";
        ex = "exit";
        k = "kubectl";
        n = "nvim .";
        nd = "nix develop";
        c = "claude";
        cw = "claude-work";
        d = "docker";
        dc = "docker compose";
        d-clean-non-destruct = "docker builder prune -a && docker image prune -a";
        gs = "git status";
        ga = "git add .";
        gc = "git commit -m";
        gp = "git push";
        gpl = "git pull";
        gd = "git diff";
        gstats = "tokei";
        j = "just";
        p = "python";
        qore = "cd ~/qore/ && cargo run --release --bin qore";
        link-phone = "adb tcpip 5555";
        options = "manix";

      };
      initContent = ''
        eval "$(${pkgs.any-nix-shell}/bin/any-nix-shell zsh --info-right)"
      '';
      plugins = with pkgs; [
        {
          name = "zsh-autopair";
          src = fetchFromGitHub {
            owner = "hlissner";
            repo = "zsh-autopair";
            rev = "34a8bca0c18fcf3ab1561caef9790abffc1d3d49";
            sha256 = "1h0vm2dgrmb8i2pvsgis3lshc5b0ad846836m62y8h3rdb3zmpy1";
          };
          file = "autopair.zsh";
        }
        {
          name = "fzf-tab";
          src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
          file = "fzf-tab.plugin.zsh";
        }
        {
          name = "zsh-you-should-use";
          src = "${pkgs.zsh-you-should-use}/share/zsh/plugins/you-should-use";
          file = "you-should-use.plugin.zsh";
        }
      ];
    };

    starship = {
      enable = true;
      enableTransience = true;
      settings = {
        format = lib.concatStrings [
          "$custom"
          "$nix_shell"
          "$all"
        ];
        nix_shell = {
          disabled = false;
          symbol = "❄️";
          format = "[$symbol]($style) ";
          style = "bold cyan";
          heuristic = false;
        };
        custom = {
          fhs = {
            command = "echo 🐧";
            when = "[ -e /lib/libc.so.6 ]";
            format = "[$output]($style) ";
            style = "bold blue";
          };
          darwin = {
            command = "echo 🍏";
            when = ''[ "$(uname)" = "Darwin" ]'';
            format = "[$output]($style) ";
            style = "bold white";
          };
        };
      };
    };

    yazi = {
      enable = true;
      shellWrapperName = "f";
    };

    atuin = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        auto_sync = false;
        update_check = false;
        style = "compact";
        inline_height = 20;
        show_preview = true;
        exit_mode = "return-query";
        filter_mode_shell_up_key_binding = "session";
        filter_mode = "global";
      };
    };
  };
}
