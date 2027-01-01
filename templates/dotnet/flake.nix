{
  description = ".NET project";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      dotnet = pkgs.dotnetCorePackages.sdk_10_0;
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        # Tools available inside this folder. Find more with `nix search nixpkgs`.
        packages = [
          dotnet
        ];

        # Environment variables: every other attribute becomes one.
        # Built apps look for the runtime here.
        DOTNET_ROOT = "${dotnet}/share/dotnet";
      };
    };
}
