{ pkgs, username, ... }:
{
  security.pki.installCACerts = true;

  # 2. 인증서 파일 경로 추가
  security.pki.certificateFiles = [
    ./certs/daekyo-ca.pem # 대교 공개키
  ];

  nix = {
    enable = false;
    settings = {
      experimental-features = "nix-command flakes";
    };
  };

  nixpkgs = {
    config = {
      allowUnfree = true;
    };
    hostPlatform = "aarch64-darwin";
  };

  # nix-direnv의 direnvrc를 /run/current-system/sw/share/nix-direnv 에 노출
  environment.pathsToLink = [ "/share/nix-direnv" ];

  environment.systemPackages = with pkgs; [
    docker
    docker-compose
    docker-buildx
    docker-credential-helpers

    imagemagick # for nvim_snack.image
    pngpaste # for nvim_img-clip, nvim_obsidian
    lazygit
    bottom
    yazi
    antidote
    nixfmt
    delta
    bat
    # direnv
    nix-direnv
    fzf
    awscli2
    ripgrep
    wget
    gnupg
    gh
    ddgr
    zoxide

    jujutsu
    jjui
    pandoc
    # ghgrab
    # tmux
    # zellij
    # stu # aws s3 tui
    # deno

    # rustup
    # git

    # codecrafters-cli
    # pipx
    # terraform
    # neovim-remote

    ffmpeg
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.hack
    noto-fonts-cjk-sans # for ghostty
    pretendard
  ];

  homebrew = {
    enable = true;
    taps = [
      "ShayanAbbas1/dbdelve"
      {
        name = "fieldwork-ai/tap";
        trusted = true;
      }
      # "hashicorp/tap" # office
    ];
    brews = [
      "direnv"
      "zig"
      "tree-sitter-cli"
      "neovim"
      # "anomalyco/tap/opencode"
      # "rtk"
      "typst"
      "lazydocker"
      "wrangler"
      # "mas"
      "mise"

      # "neurosnap/tap/zmx"
      # "flow-control"
      # "tuicr"
      "pi-coding-agent"
      "poppler" # pdf read, edit
      "lighter" # docker
      "jrnl"
    ];
    casks = [
      "tinycast"
      "hammerspoon"
      "homerow"
      "ghostty"

      "figma"
      "google-chrome"
      # "duckduckgo"
      "slack"

      "obsidian"
      "zed"

      "codex"
      "claude-code"

      # office
      # "hashicorp-boundary-desktop"
      "openvpn-connect"
      "bruno"
      "gcloud-cli"

      # "intellij-idea"
      "openusage"
      "dbdelve"

      "codingnoye/tap/gksdud"
    ];
    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
  };
  # masApps = {
  #   "kakaotalk" = 869223134;
  #   "adguard-for-safari" = 1440147259;
  # };

  programs.zsh = {
    enable = true;
    enableBashCompletion = false;
    enableCompletion = false;
    variables = {
      ZDOTDIR = "$HOME/.config/zsh";
    };
    promptInit = ''
      fpath=(${pkgs.antidote}/share/antidote/functions $fpath)
      autoload -Uz antidote
    '';
  };

  system = {
    primaryUser = username;
    # $ darwin-rebuild changelog
    stateVersion = 6;

    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToControl = true;
    };

    defaults = {
      trackpad = {
        Clicking = true;
        TrackpadThreeFingerDrag = true;
      };

      controlcenter = {
        BatteryShowPercentage = true;
      };

      NSGlobalDomain = {
        # 120, 90, 60, 30, 12, 6, 2
        KeyRepeat = 2;

        # 120, 94, 68, 35, 25, 15
        InitialKeyRepeat = 15;
        "com.apple.mouse.tapBehavior" = 1;
        "com.apple.sound.beep.volume" = 0.0;
        "com.apple.sound.beep.feedback" = 0;

        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        ApplePressAndHoldEnabled = false;
      };

      CustomUserPreferences = {
        "org.hammerspoon.Hammerspoon" = {
          MJConfigFile = "~/.config/hammerspoon/init.lua";
        };

        # macOS 키보드 단축키 설정
        "com.apple.symbolichotkeys" = {
          AppleSymbolicHotKeys = {
            # Select the previous input source
            # 입력 소스를 이전 항목으로 전환하는 단축키
            "60" = {
              # 단축키 활성화
              enabled = true;

              value = {
                # macOS 표준 키보드 단축키 형식
                type = "standard";

                parameters = [
                  65535 # 키보드 장치 ID (기본값)
                  80 # F19의 macOS Virtual Key Code
                  0 # Modifier 없음 (Fn, Control, Option 등)
                ];
              };
            };
            # Spotlight 검색 단축키 (Cmd + Space) 비활성화
            # tinycast로 대체하여 사용
            "64" = {
              enabled = false;
            };
          };
        };
      };

      # dock = {
      #   autohide = true;
      #   show-recents = false;
      #   autohide-delay = 0.03;
      #   autohide-time-modifier = 0.03;
      #   # launchanim = true;
      #   orientation = "bottom";
      #   # tilesize = 48;
      # };
    };
  };
}
