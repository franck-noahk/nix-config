{
  description = "Python project";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      python = pkgs.python3;
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        # Tools available inside this folder. Find more with `nix search nixpkgs`.
        # Python libraries go in pyproject.toml with `uv add <name>`, not here.
        packages = [
          python
          pkgs.uv
          pkgs.ruff # linter and formatter
        ];

        # Make uv use the Python above instead of downloading its own.
        UV_PYTHON = "${python}/bin/python3";
        UV_PYTHON_DOWNLOADS = "never";

        # Libraries that prebuilt wheels such as numpy expect the system to have.
        LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (with pkgs; [
          stdenv.cc.cc.lib
          zlib
        ]);
      };
    };
}
