{ pkgs }:
let
  jdk = pkgs.temurin-bin-25;
in
pkgs.mkShell {
  packages = [
    jdk
    pkgs.jdt-language-server
    pkgs.gradle
  ];

  JAVA_HOME = "${jdk}";
}
