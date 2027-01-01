{ config, pkgs, lib, ... }:

# School: Microsoft Teams for classes/meetings, Thunderbird for O365 mail
# and calendar, LibreOffice for docx/xlsx/pptx coursework.
#
# Teams — Microsoft killed the official Linux client, so this uses
# teams-for-linux: an actively-maintained Electron wrapper around the Teams
# web app. It picks up NIXOS_OZONE_WL (set in modules/hyprland.nix) for
# native Wayland, and screen sharing needs the Hyprland xdg-desktop-portal,
# also wired up there.
#
# Mail — Thunderbird has native Exchange Web Services support with OAuth2,
# so it talks to an O365/Exchange Online mailbox (mail + calendar) directly:
# add the account, sign in through the browser popup, done. No IMAP/SMTP
# needing to be enabled on the school tenant.
#
# Office — libreoffice-fresh for the latest OOXML (.docx/.xlsx/.pptx) import
# filters, since that's what professors hand out and expect back.
#
# Academic writing/reading — grad CS runs on papers, not just code:
#   - texlive: the medium scheme plus three collections covers nearly every
#     package a CS course assigns (algorithms pseudocode, IEEEtran/ACM paper
#     classes, biblatex, minted, TikZ) without the multi-GB scheme-full.
#     texlab is the language server, since you're already on neovim.
#   - zotero: reference manager with a browser connector for grabbing
#     PDFs/citations, exports BibTeX straight into LaTeX.
#   - zathura: vim-keys PDF reader for readings, fits the tiling/
#     keyboard-driven setup better than a mouse-driven GUI reader.
#   - anki: spaced-repetition flashcards.
#   - graphviz: for algorithms/systems diagrams you can version in git.
{
  environment.systemPackages = with pkgs; [
    teams-for-linux
    thunderbird
    libreoffice-fresh
    hunspell
    hunspellDicts.en_US

    (texliveMedium.withPackages (ps: with ps; [
      collection-publishers # IEEEtran, acmart and other paper classes
      collection-bibtexextra # biblatex and biber
      collection-latexextra # minted, cleveref, ...
    ]))
    texlab
    # Disabled for 26.11: nixpkgs' Zotero 10 bundles end-of-life Firefox ESR 140,
    # so it is marked insecure. Re-enable once nixpkgs has Zotero 11
    # (https://github.com/NixOS/nixpkgs/issues/605887).
    # zotero
    zathura
    anki
    graphviz
  ];
}
