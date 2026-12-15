{
  description = "T3 Code - Minimal web GUI for coding agents";

  # Prebuilt packages from CI. Nix applies these only for trusted users, and
  # asks first unless run with --accept-flake-config.
  nixConfig = {
    extra-substituters = ["https://nix-t3code.cachix.org"];
    extra-trusted-public-keys = ["nix-t3code.cachix.org-1:3mn7I8R+lGi6NZfsVJl17eCOBOm0ukA79cGtuzUDqo8="];
  };

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      versions = import ./versions.nix;
      t3code = pkgs.callPackage ./package.nix {
        inherit (versions.stable) version hash url;
      };
      t3code-nightly = pkgs.callPackage ./package.nix {
        pname = "t3code-nightly";
        inherit (versions.nightly) version hash url;
      };
    in {
      packages.${system} = {
        default = t3code;
        inherit t3code t3code-nightly;
      };

      overlays.default = final: prev: {
        t3code = final.callPackage ./package.nix {
          inherit (versions.stable) version hash url;
        };
        t3code-nightly = final.callPackage ./package.nix {
          pname = "t3code-nightly";
          inherit (versions.nightly) version hash url;
        };
      };

      nixosModules.default = { pkgs, ... }: {
        programs.appimage.enable = true;
        programs.appimage.binfmt = true;

        environment.systemPackages = [
          self.packages.${system}.t3code
        ];
      };
    };
}
