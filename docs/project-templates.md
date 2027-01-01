# Project templates

A template is a starter folder for a new project. It holds a `flake.nix` that
lists the tools the project needs. When you `cd` into the project, direnv loads
those tools; when you leave, they are gone. Nothing is installed system-wide.

| Template | You get |
|---|---|
| `dotnet` | .NET 10 SDK |
| `go` | Go, gopls, goimports, delve |
| `python` | Python 3, uv, ruff |
| `rust` | cargo, rustc, rustfmt, clippy, rust-analyzer |

## Start a project

```fish
mkdir ~/src/myapp && cd ~/src/myapp
git init
nix flake init -t ~/nixos#rust
git add -A
direnv allow
```

Typing `newproj` and a space expands to `nix flake init -t ~/nixos#`; add the
template name to the end.

The first `direnv allow` downloads the tools, so it can take a few minutes. Then
create the project itself with the language's own command:

| Template | Next command |
|---|---|
| `dotnet` | `dotnet new console` |
| `go` | `go mod init myapp` |
| `python` | `uv init --bare`, then `uv add <library>` |
| `rust` | `cargo init` |

Commit `flake.nix`, `flake.lock`, `.envrc` and `.gitignore`. `flake.lock` appears
the first time the tools load and records their exact versions, so the project
gets the same ones on any machine.

To add tools to a project you already have, run the same `nix flake init` in its
folder. It never overwrites files: if one already exists with different content
(often `.gitignore`), it says so, and you merge that one by hand.

## Change the tools in one project

Edit `flake.nix` in the project. The part you will change is `mkShell`:

```nix
devShells.${system}.default = pkgs.mkShell {
  packages = with pkgs; [
    go
    gopls
    postgresql_17 # added: psql for this project
  ];

  DATABASE_URL = "postgres:///myapp"; # added: an environment variable
};
```

- **Add a tool:** put its name in `packages`. Find names with
  `nix search nixpkgs <word>` or at <https://search.nixos.org/packages>.
- **Set a variable:** add `NAME = "value";` next to `packages`. Don't put
  passwords here. The file is committed, and Nix copies it to a folder every
  user on the machine can read.
- **Run a command on entry:** add `shellHook = '' echo hello '';`.
- **Use another version:** many tools have versioned names, such as `python313`,
  `nodejs_24` or `dotnetCorePackages.sdk_8_0`.

Save, then press Enter at the prompt: direnv reloads by itself. To get newer
versions of everything, run `nix flake update` in the project.

## Make your own template

This adds a Node.js template called `node`. Copying an existing one is the
easiest start.

1. Copy the simplest template:

   ```fish
   cd ~/nixos
   cp -r templates/go templates/node
   ```

2. In `templates/node/flake.nix`, change the description and the packages:

   ```nix
   packages = with pkgs; [
     nodejs
     pnpm
     typescript-language-server
   ];
   ```

3. Put `node_modules/` in `templates/node/.gitignore`. Any other file you add to
   the folder is copied into new projects too, such as a `justfile` or an
   `.editorconfig`.

4. Register it in `~/nixos/flake.nix`, next to the others:

   ```nix
   templates = {
     # ...
     node = { path = ./templates/node; description = "Node.js, pnpm"; };
   };
   ```

5. Tell git about it. Nix ignores files git doesn't know:

   ```fish
   git add templates/node flake.nix
   ```

6. Try it in a scratch folder:

   ```fish
   cd (mktemp -d)
   nix flake init -t ~/nixos#node
   nix develop path:. -c node --version
   ```

Templates are read straight from `~/nixos`, so you don't need to rebuild the
system. Changing a template affects new projects only, not ones already made.

## When something goes wrong

| Message or symptom | Fix |
|---|---|
| `does not provide attribute 'templates.…'` | Check the name in `~/nixos/flake.nix`. `nix flake show ~/nixos` lists them. |
| `is not tracked by Git` | `git add` the file or folder it names. |
| `.envrc is blocked` | Read `.envrc`, then run `direnv allow`. |
| `undefined variable 'foo'` | The package has another name. Look it up with `nix search nixpkgs foo`. |
| Tools missing in VS Code | Start it from the project folder with `code .`. |
| `refusing to overwrite existing file` | That file already exists. Merge it by hand. |

Each template pins `nixos-26.11`. When you upgrade the laptop to a new NixOS
release, change that line in `templates/*/flake.nix` too. Existing projects keep
working on the old one until you change them.
