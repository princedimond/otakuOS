{ ... }:
{
  # Nemo file manager, used without the Cinnamon desktop.
  #
  # Same shape as thunar.nix: this file contributes to the `princedimond-gui`
  # aspect, so import-tree picks it up with no extra wiring and no new flake
  # inputs (flake-file / flake.nix do not need regenerating).
  #
  # Theming is intentionally NOT redefined here. The GTK theme, Papirus icons
  # and cursor already come from the catppuccin-gui / catppuccin-cli aspects
  # (magnetic-catppuccin-gtk + catppuccin.enable). home-manager mirrors them
  # into dconf, which is what Nemo reads, so Nemo follows them automatically.

  flake.modules.nixos.princedimond-gui =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # Nemo plus plugins. The defaults of nemo-with-extensions are
        # folder-color-switcher, nemo-emblems and nemo-python;
        # nemo-fileroller is not a default any more, so it is added here.
        (nemo-with-extensions.override {
          extensions = [
            nemo-fileroller # "Extract here" / "Compress..." in the context menu
            nemo-seahorse # encrypt / sign files from the context menu
          ];
        })

        # Archive backends used by file-roller (file-roller itself comes in
        # with nemo-fileroller and is also listed in princedimond-gui.nix)
        _7zz
        zip
        unzip
        xz
        zstd
        lz4
        lzop
        lrzip
        cpio
        libarchive
        unrar # RAR extraction (unfree, see allowUnfreePackages below)

        # Thumbnails for video, WebP and HEIF
        ffmpegthumbnailer
        webp-pixbuf-loader
        libheif

        # Network shares: SMB/CIFS tooling (gvfs handles browsing and mounting)
        cifs-utils
      ];

      nixpkgs.config.allowUnfreePackages = [ "unrar" ];

      # Devices and Network sidebar entries, mounting, trash, SFTP/SMB/WebDAV/MTP
      services.gvfs.enable = true;
      services.udisks2.enable = true;

      # Network discovery of SMB/SFTP hosts via mDNS
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      # Lets Nemo remember share passwords. The ly login also has to unlock it.
      services.gnome.gnome-keyring.enable = true;
      security.pam.services.ly.enableGnomeKeyring = true;

      # Needed by seahorse (nemo-seahorse) and for home-manager's dconf settings
      programs.seahorse.enable = true;
      programs.dconf.enable = true;
      security.polkit.enable = true;
    };

  flake.modules.homeManager.princedimond-gui =
    { lib, ... }:
    {
      # Tells GTK3 apps (Nemo) and portals the session is dark, to match mocha.
      # Written into dconf by home-manager's gtk module, next to the theme,
      # icon and cursor names that catppuccin-gui already sets.
      gtk.colorScheme = lib.mkDefault "dark";

      # Same places as the Thunar bookmarks in thunar.nix. Thunar keeps using
      # ~/.gtk-bookmarks; Nemo reads the GTK3 bookmarks file written here.
      gtk.gtk3.bookmarks = [
        "file:///home/princedimond/Documents Documents"
        "file:///home/princedimond/Downloads Downloads"
        "file:///home/princedimond/Music Music"
        "file:///home/princedimond/Pictures Pictures"
        "file:///home/princedimond/Videos Videos"
      ];

      # Declarative Nemo settings, no dconf-editor. Same mechanism as gedit.nix.
      dconf.settings = {
        # "Open in Terminal". The schema path comes from the NixOS wiki; it
        # exists even though Cinnamon is not installed.
        "org/cinnamon/desktop/applications/terminal" = {
          exec = "ghostty";
          exec-arg = "-e";
        };

        # More options, e.g. from https://wiki.nixos.org/wiki/Nemo:
        # "org/nemo/preferences" = {
        #   default-folder-viewer = "list-view";
        #   show-hidden-files = true;
        #   date-format = "iso";
        #   size-prefixes = "base-10";
        # };
      };

      # Make Nemo the default for folders (Thunar is still installed).
      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = [ "nemo.desktop" ];
          "application/x-gnome-saved-search" = [ "nemo.desktop" ];
        };
      };
    };
}
