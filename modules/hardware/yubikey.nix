{ pkgs, ... }: {
  security.pam.u2f.settings = {
    pinverification = 1;
    cue = true;
  };

  security.pam.services = {
    login.u2fAuth = true;
    sudo.u2fAuth = true;
    polkit-1.u2fAuth = true;
  };

  services.pcscd.enable = true;

  environment.systemPackages = with pkgs; [
    yubikey-manager
    yubico-piv-tool
  ];

  programs.ssh = {
    startAgent = true;
    agentPKCS11Whitelist = "${pkgs.yubico-piv-tool}/lib/*";
  };

  systemd.services."polkit-agent-helper@".serviceConfig = {
    PrivateDevices = false;
    DeviceAllow = [ "char-hidraw rw" "/dev/urandom r" ];
    ProtectHome = "read-only";
  };
}
