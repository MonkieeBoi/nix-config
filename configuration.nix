# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, nixpkgs-stable, system, ... }:
let
    stable = import nixpkgs-stable {
        inherit system;
        # This allows unfree for the 'stable' package set
        config.allowUnfree = true;
    };
in
{
    imports = [
        ./hardware-configuration.nix
        ./mic-filter.nix
    ];

    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    # # Bootloader.
    boot = {
        kernelPackages = pkgs.linuxPackages_latest;
        consoleLogLevel = 0;
        kernelParams = [
            "quiet"
            "splash"
            "rd.udev.log_level=3"
            "boot.shell_on_fail"
            "i915.enable_guc=2"
            "nowatchdog"
            "snd_intel_dspcfg.dsp_driver=1"
        ];
        loader = {
            efi.canTouchEfiVariables = true;
            systemd-boot.enable = true;
            timeout = 1;
        };
        extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];
        extraModprobeConfig = ''
            options snd-hda-intel model=alc255-acer,headset-mode
            options v4l2loopback devices=1 video_nr=9 card_label="OBS Cam" exclusive_caps=1
        '';
    };

    networking.hostName = "nixbtw";
    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Enable networking
    networking.networkmanager.enable = true;
    networking.networkmanager.insertNameservers = [ "1.1.1.1" "8.8.8.8" ];
    networking.networkmanager.wifi.powersave = false;

    time.timeZone = "Australia/Sydney";
    i18n.defaultLocale = "en_AU.UTF-8";
    i18n.extraLocaleSettings = {
        LC_ADDRESS = "en_AU.UTF-8";
        LC_IDENTIFICATION = "en_AU.UTF-8";
        LC_MEASUREMENT = "en_AU.UTF-8";
        LC_MONETARY = "en_AU.UTF-8";
        LC_NAME = "en_AU.UTF-8";
        LC_NUMERIC = "en_AU.UTF-8";
        LC_PAPER = "en_AU.UTF-8";
        LC_TELEPHONE = "en_AU.UTF-8";
        LC_TIME = "en_AU.UTF-8";
    };

    # Configure keymap in X11
    services.xserver.xkb = {
        layout = "us";
        variant = "";
    };

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users.monke = {
        isNormalUser = true;
        description = "monke";
        extraGroups = [ "networkmanager" "wheel" "input" "storage" "video" "render" "optical" "docker" ];
        packages = with pkgs; [];
    };

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    # List packages installed in system profile
    environment.systemPackages = with pkgs; [
        # --------- My Packages ---------
        (callPackage ./pkgs/ninb.nix {})
        (callPackage ./pkgs/paceman.nix {})
        (callPackage ./pkgs/wordle-helper.nix {})
        (callPackage ./pkgs/Nordic.nix {})
        # -------------------------------
        (lib.hiPrio clang-tools)
        (mpv.override {scripts = [mpvScripts.mpris];})
        (pass.withExtensions (exts: [exts.pass-otp]))
        (wrapOBS { plugins = with obs-studio-plugins; [ obs-pipewire-audio-capture ]; })
        (python3.withPackages(ps: with ps; [ python-lsp-server ] ++ python-lsp-server.optional-dependencies.all ))
        (prismlauncher.override { additionalLibs = [ libxt libxtst libxkbcommon jemalloc ]; })
        (nordzy-cursor-theme.overrideAttrs (old: {
            installPhase = ''
                runHook preInstall
                mkdir -p $out/share/icons
                cp -r xcursors/Nordzy-cursors $out/share/icons/
                cp -r hyprcursors/themes/Nordzy-hyprcursors $out/share/icons/
                runHook postInstall
            '';
        }))
        alsa-utils
        anki
        anyrun
        ashell
        # audacity
        auto-cpufreq
        bash-language-server
        blobdrop
        brightnessctl
        cava
        # google-chrome
        chafa
        chatterino2
        clipse
        cmus
        dotool
        dunst
        entr
        fastfetch
        fbcat
        ffmpeg
        firefox
        foot
        fzf
        gcc
        gdb
        git
        gnumake
        gnupg
        gopls
        grim
        hyprlock
        hyprpicker
        imagemagick
        imv
        java-language-server
        jdk
        jdk25
        jq
        kdePackages.qt6ct
        killall
        lazygit
        libclang
        libnotify
        libsForQt5.qt5ct
        # localsend
        lua-language-server
        lxqt.lxqt-policykit
        man-pages
        man-pages-posix
        mmv-go
        # mongodb-compass
        networkmanagerapplet
        ngrok
        nixd
        nixfmt
        nnn
        nodejs_22
        onlyoffice-desktopeditors
        # orca-slicer
        osu-lazer-bin
        papirus-nord
        pinentry-curses
        pinta
        playerctl
        progress
        ps_mem
        pulsemixer
        qpwgraph
        qrcp
        quickshell
        qutebrowser
        ripgrep
        satty
        # simple-mtpfs
        slurp
        sqls
        sshfs
        swaybg
        techmino
        # texliveSmall
        thermald
        tldr
        tmux
        tofi
        tor-browser
        transmission_4
        trash-cli
        tty-clock
        typescript-language-server
        typst
        udisks
        unzip
        upower
        vesktop
        vim
        vscode-langservers-extracted
        waybar
        wayshot
        waywall
        wget
        wl-clipboard
        wl-screenrec
        xdg-user-dirs
        xdg-utils
        # yambar
        yt-dlp
        zathura
        zip
        zoxide
    ];

    fonts.packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        nerd-fonts.jetbrains-mono
        carlito
    ];

    documentation.dev.enable = true;

    programs = {
        hyprland.enable = true;
        mango.enable = true;
        dconf.enable = true;
        direnv.enable = true;
        gamemode.enable = true;
        neovim = {
            enable = true;
            defaultEditor = true;
        };
        appimage = {
            enable = true;
            binfmt = true;
        };
        steam = {
            enable = true;
            remotePlay.openFirewall = true;
            dedicatedServer.openFirewall = true;
            localNetworkGameTransfers.openFirewall = true;
        };
    };

    boot.loader.systemd-boot.configurationLimit = 5;
    nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
    };
    nix.settings.auto-optimise-store = true;

    programs.nix-ld = {
        enable = true;
        # libraries = pkgs.steam-run.fhsenv.args.multiPkgs pkgs;
        libraries = with pkgs; [
            glfw3-minecraft
            # (glfw3.overrideAttrs (old: {
            #     patches = [
            #         (fetchpatch2 {
            #           url = "https://raw.githubusercontent.com/tesselslate/waywall/be3e018bb5f7c25610da73cc320233a26dfce948/contrib/glfw.patch";
            #           hash = "sha256-2PYmEUJVO9WrTbvnZp+RgJ9tTIqB9q4QVeABplH0tQY=";
            #         })
            #     ];
            # }))
        ];
    };

    # hardware.bluetooth = {
    #     enable =  true;
    #     powerOnBoot = true;
    #     settings = {
    #         General = {
    #             Experimental = true;
    #         };
    #     };
    # };
    hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
            intel-media-driver # LIBVA_DRIVER_NAME=iHD
            # intel-vaapi-driver # LIBVA_DRIVER_NAME=i965
            libvdpau-va-gl
            vpl-gpu-rt
        ];
    };

    # Environment variables
    environment = {
        wordlist.enable = true;
        sessionVariables = {
            LIBVA_DRIVER_NAME = "iHD";
            NIX_SHELL_PRESERVE_PROMPT = 1;
        };
    };

    # XDG Portals
    xdg = {
        autostart.enable = true;
        portal = {
            enable = true;
            extraPortals = [
                pkgs.xdg-desktop-portal-wlr
                pkgs.xdg-desktop-portal-gtk
            ];
            config.common = {
                default = [ "hyprland" "wlr" "gtk" ];
            };
            wlr = {
                enable = true;
                settings.screencast = {
                    chooser_type = "dmenu";
                    chooser_cmd = "${pkgs.tofi}/bin/tofi -c ~/.config/tofi/vert --prompt-text=Share";
                };
            };
        };
    };

    security.rtkit.enable = true;
    security.polkit.enable = true;

    services = {
        dbus.enable = true;
        udisks2.enable = true;
        upower.enable = true;
        envfs.enable = true;
        # ratbagd.enable = true;
        # printing = {
        #     enable = true;
        #     drivers = with pkgs; [ gutenprint brlaser ];
        # };
        # avahi = {
        #   enable = true;
        #   nssmdns4 = true;
        #   openFirewall = true;
        # };
        thermald.enable = true;
        getty = {
            loginOptions = "-p -- monke";
            extraArgs = [ "--skip-login" ];
            greetingLine = ''[0mNixOS ${config.system.nixos.release} - \l'';
            helpLine = lib.mkForce "";
        };
        # This allows users in group input to use dotool without root permissions.
        udev.extraRules = ''
            KERNEL=="uinput", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput"
        '';
        keyd = {
            enable = true;
            keyboards.default = {
                ids = [ "*" ];
                extraConfig = builtins.readFile ./keyd.conf;
            };
        };
        pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
            wireplumber = {
                enable = true;
                extraConfig = {
                    "10-disable-camera" = {
                        "wireplumber.profiles" = {
                            main."monitor.libcamera" = "disabled";
                        };
                    };
                };
            };
        };
        auto-cpufreq = {
            enable = true;
            settings = {
                battery = {
                    governor = "powersave";
                    turbo = "never";
                };
                charger = {
                    governor = "performance";
                    turbo = "auto";
                };
            };
        };
        transmission = {
            enable = true;
            user = "monke";
            package = pkgs.transmission_4;
            settings = {
                incomplete-dir-enabled = false;
                download-dir = "/home/${config.services.transmission.user}/Downloads/.torrent";
                blocklist-enabled = true;
                blocklist-url = "https://github.com/Naunter/BT_BlockLists/raw/master/bt_blocklists.gz";
            };
        };
        flatpak.enable = true;
    };

    i18n.inputMethod = {
        enable = true;
        type = "fcitx5";
        fcitx5.addons = with pkgs; [
            fcitx5-anthy
            fcitx5-gtk
            fcitx5-nord
            libsForQt5.fcitx5-qt
            kdePackages.fcitx5-unikey
        ];
        fcitx5.waylandFrontend = true;
    };

    virtualisation.podman = {
        enable = false;
        dockerCompat = true;
        defaultNetwork.settings.dns_enabled = true;
    };

    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    programs.mtr.enable = true;
    services.pcscd.enable = true;
    programs.gnupg.agent = {
        enable = true;
        enableSSHSupport = true;
        pinentryPackage = pkgs.pinentry-curses;
    };

    services.openssh = {
        enable = true;
        ports = [ 6942 ];
    };

    environment.pathsToLink = [ "/share/fcitx5" ];

    systemd.services = {
        transmission.wantedBy = lib.mkForce [];
    };

    services.systembus-notify.enable = true;
    systemd.user.services.fnotify = {
        script = ''
            ${pkgs.libnotify}/bin/notify-send "f"
            '';
        serviceConfig = {
            Type = "oneshot";
        };
    };
    systemd.user.timers.fnotify = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
            OnCalendar = "*-*-* 23:59:00";
            Unit = "fnotify.service";
            Persistent = true;
        };
    };

    systemd.user.targets.mango-session = {
        description = "mango compositor session";
        documentation = [ "man:systemd.special(7)" ];
        bindsTo = [ "graphical-session.target" ];
        wants = [ "graphical-session-pre.target" ];
        after = [ "graphical-session-pre.target" "xdg-desktop-autostart.target" ];
    };

    environment.etc."libinput/local-overrides.quirks".text = ''
        [Logitech G502 HERO No Debounce]
        MatchVendor=0x046D
        MatchProduct=0xC08B
        ModelBouncingKeys=1
    '';

    system.stateVersion = "24.05";
}
