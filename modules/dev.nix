{ config, pkgs, inputs, lib, ... }:

{

  # pulling things in from upstream cache so I don't have to rebuild every time
  nix.settings = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };


  # ---------------------------------------------------------------------------
  # The FHS escape hatch. Non-negotiable on a .NET machine.
  #
  # Nix has no /lib64/ld-linux-x86-64.so.2, so any binary you download (a
  # `dotnet tool`, a vendor SDK, a JetBrains installer, an npm package with a
  # prebuilt .node) fails with "No such file or directory" on a file that
  # visibly exists. nix-ld fakes the loader and makes those work.
  # ---------------------------------------------------------------------------
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    openssl
    icu
    krb5          # .NET needs this for Kerberos/Integrated Security to MSSQL
    libgdiplus
    fontconfig
    curl
  ];

  # ---------------------------------------------------------------------------
  # .NET — system-wide, because it's your daily language.
  #
  # Everything ELSE (Rust, Go, node, Postgres client libs) lives in per-project
  # `nix develop` shells. That split is intentional: by Day 30 you should feel
  # why project-scoped toolchains are the whole point.
  # ---------------------------------------------------------------------------
  environment.systemPackages = (with pkgs; [
    (with dotnetCorePackages; combinePackages [
      sdk_10_0        # LTS, Nov 2025
      sdk_8_0         # for older customer solutions
      # If sdk_10_0 fails to evaluate on your nixpkgs pin, try `dotnet-sdk_10`
      # or drop to sdk_9_0 and file it in FAILLOG.md.
    ])

    # --- Language support
    go

    # --- databases you talk to -----------------------------------------------
    postgresql_17            # client tools: psql, pg_dump
    # MSSQL CLI (the Go rewrite). If this attribute is missing on your pin,
    # `nix search nixpkgs sqlcmd` and adjust — nixpkgs has renamed it before.
    unstable.sqlcmd

    # --- containers ----------------------------------------------------------
    podman-compose
    dive                     # inspect image layers
    skopeo

    # --- editors / terminal --------------------------------------------------
    neovim
    gnumake                  # Neovim config needs
    gcc
    python3
    tree-sitter

    vscode-fhs               # the -fhs variant. Plain `vscode` fights nix-ld.
    helix
    ghostty
    lazygit                  # you already use it
    git
    gh
    delta
    jq
    yq-go
    ripgrep
    fd
    bat
    eza
    fzf
    zoxide
    btop
    tmux
    just                     # command runner; the divert repo uses it

    # --- network / protocol work (your SATO/Status5 world) -------------------
    socat
    netcat-gnu
    tcpdump
    termshark
    curlie
    websocat
    xh

    # --- nix tooling ---------------------------------------------------------
    nixpkgs-fmt
    nixd                     # nix language server
    nix-tree                 # explore closures: "why is my system 12GB?"
    nvd                      # diff two generations
    nh                       # friendlier nixos-rebuild wrapper
  ]) 
  ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
    claude-code
    codex
    gemini-cli
    herdr
  ]);

  # DOTNET_ROOT so `dotnet` finds its own runtime, and telemetry off.
  environment.sessionVariables = {
    DOTNET_ROOT = "${pkgs.dotnetCorePackages.sdk_10_0}/share/dotnet";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DOTNET_NOLOGO = "1";
    # Keep `dotnet tool install --global` inside $HOME instead of the store.
    DOTNET_CLI_HOME = "$HOME/.dotnet";
  };

  # ---------------------------------------------------------------------------
  # Containers: Podman, not Docker.
  #
  # Rootless, daemonless, and it's what your RHEL-shop customers will already
  # have. dockerCompat gives you a `docker` command that is really podman, so
  # every tutorial still works.
  # ---------------------------------------------------------------------------
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    dockerSocket.enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  virtualisation.containers.containersConf.settings.network.default_subnet_pools = [
    { base = "172.28.0.0/16"; size = 24; }
  ];

  # ---------------------------------------------------------------------------
  # direnv — the single highest-value thing in this file.
  #
  # `cd` into the divert repo and your Rust toolchain, Postgres client, and
  # sqlx-cli appear. `cd` out and they're gone. No rustup, no version managers,
  # no PATH archaeology.
  # ---------------------------------------------------------------------------
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # A local Postgres for Week 2. You'll replace this with a container in Week 4
  # and compare the two experiences.
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_17;
    ensureDatabases = [ "divert" ];
    ensureUsers = [{
      name = "liam";
      ensureClauses.superuser = true;
      ensureClauses.createdb = true;
    }];
    authentication = lib.mkOverride 10 ''
      #type database DBuser  auth-method
      local all      all     trust
      host  all      all     127.0.0.1/32 trust
      host  all      all     ::1/128      trust
    '';
  };






}
