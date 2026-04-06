{
  description = "Create a fully configured nushell environment with polars for analytics";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }: 
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    devShells.${system}.default = pkgs.mkShell {
      buildInputs = with pkgs; [
        nushell
        nushellPlugins.polars
      ];
      shellHook = ''
        echo "Creating project nushell configuration"

        export NU_CONFIG_DIR="$PWD/.nu"
        mkdir -p "$NU_CONFIG_DIR"

        # Generate config if missing
          if [ ! -f "$NU_CONFIG_DIR/config.nu" ]; then
    cat <<'EOF' > "$NU_CONFIG_DIR/config.nu"
$env.config = {
  show_banner: false
}
EOF
  fi

        echo "Registering polars plugin..."
        nu -c "plugin add ${pkgs.nushellPlugins.polars}/bin/nu_plugin_polars"

        echo "Entering nushell environment"
        export SHELL="${pkgs.nushell}/bin/nu"
        exec ${pkgs.nushell}/bin/nu
      '';
    };
  };
}
