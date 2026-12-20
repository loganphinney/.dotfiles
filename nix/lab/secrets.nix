let
  nix-lab-github = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC1zzisuTr+RYuzWFnsHdaBsGuSULTGq5Dvkua8Y7dlR";
  nix-lab-sys = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHZLhpfX9/QXTRGlAhag4JEy/+qWbcCnTFVwU7kzqWOB";
  systems = [ nix-lab-sys ];
  users = [ nix-lab-github ];
in
{
  "secrets/grafana.key.age".publicKeys = users ++ systems;
  "secrets/k3s.key.age".publicKeys = users ++ systems;
  "secrets/proton.key.age".publicKeys = users ++ systems;
}
