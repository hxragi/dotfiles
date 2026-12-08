{ inputs, ... }: {
  imports = [ inputs.process-compose-flake.flakeModule ];

  flake-file.inputs.process-compose-flake.url = "github:Platonic-Systems/process-compose-flake";

  perSystem = { pkgs, ... }: {
    process-compose.example = {
      settings.processes.hello = {
        command = "${pkgs.lib.getExe' pkgs.coreutils "echo"} 'process-compose-flake ready'";
      };
    };
  };
}
