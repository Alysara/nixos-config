{ inputs, config, pkgs, nixpkgs, ... }:

{
  imports = [
    inputs.catppuccin.homeModules.catppuccin

    ./hypr/hyprland.nix
    ./waybar/waybar.nix
    ./rofi/rofi.nix
    ./kitty/kitty.nix
    ./vesktop/vesktop.nix
    ./theme/theme.nix
    # ./satty.nix
		# ./grabit.nix
    ./fonts.nix
    ./vscode.nix
    ./zen.nix
    ./cursor.nix
    ./starship.nix
    ./yazi.nix
    ./git.nix
    ./vim.nix
		./helix.nix
    # ./hytale.nix
  ];

	nixpkgs.overlays = [
		inputs.self.overlays.local
		(final: _prev: {
			pnpm_10_29_2 = final.pnpm_10;
		})
	];

  catppuccin = {
    flavor = "mocha";
    accent = "lavender";
  };

	catppuccin.autoEnable = false;
	catppuccin.enable = true;

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "alysara";
  home.homeDirectory = "/home/alysara";

  programs.git = {
    enable = true;
    settings = {
      user = {
        email = "alysara@proton.me";
        name = "Alysara";
      };
      init.defaultBranch = "main";
    };
  };

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };




  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  nixpkgs.config.allowUnfree = true;

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    wl-clipboard
    lshw
    unzip
    brightnessctl
    jq
    inxi
    fastfetch
    # sqlitestudio
    vivaldi
    obs-studio
    zip
    vlc
    kdePackages.kdenlive
    # clion
    # zoom-us
    # renderdoc

    libreoffice-qt
    hunspell
    hunspellDicts.en_US
    prismlauncher
    nh
    element-desktop
    geekbench
    # cinny-desktop
		bluetuith
		discord

    gimp
    obsidian
    ripgrep
    # cargo
    # rustc
		direnv
		nix-direnv
		linuxPackages.cpupower

		# mysql-workbench

    # inputs.hytale-launcher.packages.${stdenv.hostPlatform.system}.default
    # self.packages.${stdenv.hostPlatform.system}.hytale-launcher.default
    (callPackage ./hytale.nix {})

    # inputs.zen-browser.packages."{$system}".default

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')

    (writeShellScriptBin "fastcommit" (builtins.readFile ../scripts/fastcommit.sh))
    # (writeShellScriptBin "buildnix" (builtins.readFile ../scripts/buildnix.sh))
    # (writeShellScriptBin "buildhome" (builtins.readFile ../scripts/buildhome.sh))
    (writeShellScriptBin "add-extension" (builtins.readFile ../scripts/add-extension.sh))
  ];

	programs.direnv = {
		enable = true;
		nix-direnv.enable = true;
	};


  programs.btop = {
    enable = true;
    package = pkgs.btop.override {
      cudaSupport = true;
    };
    settings.disks_filter = "exclude=/nix /home";
  };
  catppuccin.btop.enable = true;

  services.swaync.enable = true;
  catppuccin.swaync.enable = true;

  programs.fish.enable = true;
  catppuccin.fish.enable = true;

  # services.blueman-applet.enable = true;

  programs.vesktop.enable = true;
  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/alysara/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
    # GDK_BACKEND = "wayland";
  };

  #programs.bash.enable = true; 
  #programs.bash.shellAliases = {
  #  ll = "ls -l";
  #  ".." = "cd ..";
  #  buildhome = "home-manager switch --flake ~/.dotfiles";
  #  buildnix = "sudo nixos-rebuild switch --flake ~/.dotfiles";
  #};

  services.cliphist = {
    enable = true;
    allowImages = true;
    extraOptions = [
      "-max-items" "100"
      "-max-dedupe-search" "10"
    ];
  };

  programs.bash = {
    enable = true; 
    shellAliases = {
      ll = "ls -l";
      ".." = "cd ..";
      buildhome = "home-manager switch --flake ~/.dotfiles";
      buildnix = "sudo nixos-rebuild switch --flake ~/.dotfiles";
			bh = "buildhome";
			bn = "buildnix";
    };
  };
  
  programs.home-manager.enable = true;

}
