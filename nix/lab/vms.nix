{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  sharedConfig = {
    microvm = {
      hypervisor = "qemu";
      mem = 256;
      vcpu = 1;
      shares = [
        {
          tag = "ro-store";
          source = "/nix/store";
          mountPoint = "/nix/.ro-store";
          proto = "virtiofs";
        }
      ];
    };
    system.stateVersion = "27.05";
    boot.kernelPackages = pkgs.linuxPackages_latest;
    networking = {
      useNetworkd = true;
      useDHCP = false;
      firewall = {
        allowedTCPPorts = [ 8080 ];
      };
    };
    security.sudo.wheelNeedsPassword = false;
    services.openssh = {
      enable = true;
      ports = [ 2222 ];
    };
    environment.systemPackages = with pkgs; [
      btop
      curl
      dig
      eza
      kitty.terminfo
      nmap
      rsync
    ];
    users.users.loganp = {
      isNormalUser = true;
      shell = pkgs.zsh;
      extraGroups = [ "wheel" ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC4O1vANM4piUIfJe77+ENlKQis+iuKERGG4L3duVBYn loganp@nix-lab"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIH4GJjV2o/IE2URjc6OEJkkiTCa7QvJxVY1fpcO0XM7 loganp@nixos-loganp"
      ];
    };
    programs = {
      zsh = {
        enable = true;
        enableBashCompletion = true;
        enableCompletion = true;
        enableGlobalCompInit = false;
        promptInit = "PROMPT='%B%F{1}[%1~]%f%b%F{8}%#%f '";
        shellInit = "zsh-newuser-install() { }";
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
        };
      };
      neovim.enable = true;
      rust-motd = {
        enable = true;
        enableMotdInSSHD = true;
        settings.banner = {
          color = "white";
          command = "${pkgs.fastfetch}/bin/fastfetch --pipe false -l none --structure-disabled shell:terminal:packages:display:locale:colors:host:swap:cpu:title";
        };
      };
    };
  };
  mkVm =
    {
      name,
      vmId,
      extraConfig ? { },
    }:
    let
      ip = "10.1.1.${toString (10 + vmId)}";
      mac = "02:00:00:01:00:${lib.strings.fixedWidthString 2 "0" (toString (vmId + 1))}";
    in
    {
      pkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
      config = lib.mkMerge [
        sharedConfig
        {
          networking.hostName = name;
          microvm = {
            interfaces = [
              {
                type = "tap";
                id = "vm-${name}";
                mac = mac;
              }
            ];
            volumes = [
              {
                image = "${name}.img";
                mountPoint = "/var";
                size = 2048;
              }
            ];
          };
          systemd.network.networks."20-lan" = {
            matchConfig.MACAddress = mac;
            addresses = [ { Address = "${ip}/32"; } ];
            routes = [
              {
                Destination = "10.1.1.1/32";
                GatewayOnLink = true;
              }
              {
                Destination = "0.0.0.0/0";
                Gateway = "10.1.1.1";
                GatewayOnLink = true;
              }
            ];
            dns = [
              "1.1.1.1"
              "8.8.8.8"
            ];
          };
          services.nginx = {
            enable = true;
            virtualHosts."_" = {
              locations."/".return = "200 'Hello from ${name}'";
              listen = [
                {
                  addr = "0.0.0.0";
                  port = 8080;
                }
              ];
            };
          };
        }
        extraConfig
      ];
    };
in
{
  systemd.network.networks = builtins.listToAttrs (
    map
      (vmId: {
        name = "30-vm${toString vmId}";
        value = {
          matchConfig.Name = "vm-vm${toString vmId}";
          address = [ "10.1.1.1/32" ];
          routes = [ { Destination = "10.1.1.${toString (10 + vmId)}/32"; } ];
          networkConfig.IPv4Forwarding = true;
        };
      })
      [
        0
        1
        2
      ]
  );
  networking = {
    nat = {
      enable = true;
      internalIPs = [ "10.1.1.0/24" ];
      externalInterface = "enp0s31f6";
    };
    firewall.extraCommands = ''
      iptables -t nat -A PREROUTING -i enp0s31f6 -p tcp --dport 9991 -j DNAT --to-destination 10.1.1.10:8080
      iptables -t nat -A PREROUTING -i enp0s31f6 -p tcp --dport 9992 -j DNAT --to-destination 10.1.1.11:8080
      iptables -t nat -A PREROUTING -i enp0s31f6 -p tcp --dport 9993 -j DNAT --to-destination 10.1.1.12:8080
      iptables -A FORWARD -i enp0s31f6 -o vm-vm0 -p tcp --dport 8080 -d 10.1.1.10/32 -j ACCEPT
      iptables -A FORWARD -i enp0s31f6 -o vm-vm1 -p tcp --dport 8080 -d 10.1.1.11/32 -j ACCEPT
      iptables -A FORWARD -i enp0s31f6 -o vm-vm2 -p tcp --dport 8080 -d 10.1.1.12/32 -j ACCEPT
      iptables -A FORWARD -i vm-vm0 -o enp0s31f6 -s 10.1.1.10/32 -m state --state RELATED,ESTABLISHED -j ACCEPT
      iptables -A FORWARD -i vm-vm1 -o enp0s31f6 -s 10.1.1.11/32 -m state --state RELATED,ESTABLISHED -j ACCEPT
      iptables -A FORWARD -i vm-vm2 -o enp0s31f6 -s 10.1.1.12/32 -m state --state RELATED,ESTABLISHED -j ACCEPT
      iptables -I FORWARD 1 -i vm-vm0 -o vm-vm1 -j ACCEPT
      iptables -I FORWARD 1 -i vm-vm0 -o vm-vm2 -j ACCEPT
      iptables -I FORWARD 1 -i vm-vm1 -o vm-vm0 -j ACCEPT
      iptables -I FORWARD 1 -i vm-vm1 -o vm-vm2 -j ACCEPT
      iptables -I FORWARD 1 -i vm-vm2 -o vm-vm0 -j ACCEPT
      iptables -I FORWARD 1 -i vm-vm2 -o vm-vm1 -j ACCEPT
    '';
  };
  microvm.autostart = [
    "vm0"
    "vm1"
    "vm2"
  ];
  microvm.vms = {
    vm0 = mkVm {
      name = "vm0";
      vmId = 0;
      extraConfig = {
        microvm.mem = lib.mkForce 2560;
        microvm.vcpu = lib.mkForce 2;
        services.nginx.enable = lib.mkForce false;
        networking.firewall.allowedTCPPorts = [
          6443
          10250
        ];
        networking.firewall.allowedUDPPorts = [ 8472 ];
        services.k3s = {
          enable = true;
          role = "server";
          token = "k3s-lab-token-insecure";
          extraFlags = [
            "--disable=traefik"
            "--disable=servicelb"
          ];
          manifests.nginx.content = [
            {
              apiVersion = "v1";
              kind = "Namespace";
              metadata.name = "services";
            }
            {
              apiVersion = "apps/v1";
              kind = "Deployment";
              metadata = {
                name = "nginx";
                namespace = "services";
              };
              spec = {
                replicas = 1;
                selector.matchLabels.app = "nginx";
                template = {
                  metadata.labels.app = "nginx";
                  spec.containers = [
                    {
                      name = "nginx";
                      image = "nginx:alpine";
                      ports = [ { containerPort = 80; } ];
                    }
                  ];
                };
              };
            }
            {
              apiVersion = "v1";
              kind = "Service";
              metadata = {
                name = "nginx";
                namespace = "services";
              };
              spec = {
                type = "NodePort";
                selector.app = "nginx";
                ports = [
                  {
                    port = 80;
                    targetPort = 80;
                    nodePort = 30080;
                    protocol = "TCP";
                  }
                ];
              };
            }
          ];
        };
      };
    };
    vm1 = mkVm {
      name = "vm1";
      vmId = 1;
      extraConfig = {
        microvm.mem = lib.mkForce 512;
        services.nginx.enable = lib.mkForce false;
        services.k3s = {
          enable = true;
          role = "agent";
          serverAddr = "https://10.1.1.10:6443";
          token = "k3s-lab-token-insecure";
        };
        networking.firewall.allowedTCPPorts = [ 10250 ];
        networking.firewall.allowedUDPPorts = [ 8472 ];
      };
    };
    vm2 = mkVm {
      name = "vm2";
      vmId = 2;
      extraConfig = {
        microvm.mem = lib.mkForce 512;
        services.nginx.enable = lib.mkForce false;
        services.k3s = {
          enable = true;
          role = "agent";
          serverAddr = "https://10.1.1.10:6443";
          token = "k3s-lab-token-insecure";
        };
        networking.firewall.allowedTCPPorts = [ 10250 ];
        networking.firewall.allowedUDPPorts = [ 8472 ];
      };
    };
  };
}
