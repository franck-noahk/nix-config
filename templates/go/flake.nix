{
  description = "Go project";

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
          go
          gopls # language server
          gotools # goimports and friends
          delve # debugger
        ];
      };
    };
}
