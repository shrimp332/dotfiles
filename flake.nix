# prior art https://github.com/the-nix-way/dev-templates
# direnv .envrc: use flake ~/dotfiles#zig or github:shrimp332/dotfiles#zig
{
  description = "devshells";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    zig = {
      url = "github:silversquirl/zig-flake/compat";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zls = {
      url = "github:zigtools/zls";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.zig-flake.follows = "zig";
    };
  };

  outputs =
    {
      nixpkgs,
      zig,
      zls,
      ...
    }:
    let
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };

      mkZigShell =
        zig: zls:
        pkgs.mkShellNoCC {
          packages = [
            zig
            zls
            pkgs.pkg-config
          ];
        };

      webShell = pkgs.mkShellNoCC {
        packages = with pkgs; [
          emmet-language-server
          superhtml
        ];
      };

      nodeShell = pkgs.mkShellNoCC {
        inputsFrom = [ webShell ];
        packages = with pkgs; [
          nodejs
          typescript
        ];
      };


      goShell = pkgs.mkShellNoCC {
        inputsFrom = [ webShell ];
        packages = with pkgs; [
          go
          gopls
          gotools
          delve
          templ
        ];
      };
    in
    {
      devShells.x86_64-linux = {
        zig = mkZigShell pkgs.zig pkgs.zls;
        zig-nightly = mkZigShell zig.packages.x86_64-linux.nightly zls.packages.x86_64-linux.zls;

        web = webShell;
        node = nodeShell;

        go = goShell;

        # project_name = pkgs.mkShellNoCC {
        #   inputsFrom = [ zigShell ];
        #   packages = with pkgs; [ ];
        #   buildInputs = with pkgs; [ ];
        #   shellHook = ''
        #   '';
        # };
      };
    };
}
