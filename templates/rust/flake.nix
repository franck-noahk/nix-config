{
  description = "Rust project";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        # Tools available inside this folder. Find more with `nix search nixpkgs`.
        packages = with pkgs; [
          cargo
          rustc
          rustfmt
          clippy
          rust-analyzer # language server
        ];

        # Lets rust-analyzer find the standard library source.
        RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
      };
    };
}
