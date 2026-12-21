{ pkgs, lib, ... }:

{
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_16;
    ensureUsers = [
      {
        name = "rijan";
        ensureClauses = {
          superuser = true;
          login = true;
        };
      }
    ];
    ensureDatabases = [ "rijan" ];
    authentication = lib.mkOverride 10 ''
      # TYPE  DATABASE  USER  ADDRESS        METHOD
      local   all       all                  peer
      host    all       all   127.0.0.1/32   scram-sha-256
      host    all       all   ::1/128        scram-sha-256
    '';
  };

  # Keep PostgreSQL installed without starting it at boot. Start it only when
  # needed with: sudo systemctl start postgresql.target
  systemd.targets.postgresql.wantedBy = lib.mkForce [ ];
}
