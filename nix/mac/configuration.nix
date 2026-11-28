{ pkgs, self, ... }: {
  system.stateVersion = 6;
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.primaryUser = "loganphinney";
  networking.hostName = "nix-mac";
  nixpkgs = {
    hostPlatform = "aarch64-darwin";
    config.allowUnfree = true;
  };
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "@admin"
        "loganphinney"
      ];
      extra-substituters = [ "https://install.determinate.systems" ];
      extra-trusted-public-keys = [ "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM=" ];
    };
  };
  users.users.loganphinney = {
    name = "loganphinney";
    home = "/Users/loganphinney";
    packages = import ./packages.nix pkgs;
  };
  security.sudo.extraConfig = ''
    %admin ALL=(ALL) NOPASSWD: ALL
  '';
  security.pam.services.sudo_local = {
    enable = true;
    reattach = true;
    touchIdAuth = true;
  };
  services = {
    openssh.enable = true;
    tailscale.enable = true;
  };
  programs = {
    zsh = {
      enable = true;
      enableBashCompletion = true;
      enableCompletion = true;
      enableGlobalCompInit = false;
      promptInit = "";
    };
  };
  environment = {
    pathsToLink = [ "/share/zsh" ];
    systemPath = [
      "/opt/homebrew/bin"
      "/opt/homebrew/sbin"
    ];
  };
  fonts.packages = with pkgs; [
    nerd-fonts.hack
    nerd-fonts.noto
  ];
  homebrew = {
    enable = true;
    greedyCasks = true;
    global.autoUpdate = true;
    onActivation.cleanup = "zap";
    casks = [
      "firefox"
      "docker-desktop"
      "macs-fan-control"
      "yubico-authenticator"
      "protonvpn"
    ];
  };
}
