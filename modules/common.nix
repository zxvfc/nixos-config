{ pkgs, inputs, ... }: {

  imports = [ inputs.agenix.nixosModules.default ];

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      http-connections = 50;
      max-substitution-jobs = 64;
      download-buffer-size = 536870912;
      connect-timeout = 5;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 3d";
    };
  };

  documentation.enable = false;
  zramSwap.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  environment.systemPackages = with pkgs; [
    git
    bat
    jq
    gnumake
    unzip
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    # util-linux
    # coreutils
    # gnugrep
    # iw
  ];
}
