{ ... }:
{
  flake.modules.homeManager.niri = {
    xdg.configFile."niri/workspaces.kdl".text = ''
      workspace "1"
      workspace "2"
      workspace "3"
      workspace "4"
      workspace "5"
      workspace "6"
      workspace "7"
      workspace "8"
      workspace "9"

      // You can refer to workspaces by index. However, keep in mind that
      // niri is a dynamic workspace system, so these commands are kind of
      // "best effort". Trying to refer to a workspace index bigger than
      // the current workspace count will instead refer to the bottommost
      // (empty) workspace.
      //
      // For example, with 2 workspaces + 1 empty, indices 3, 4, 5 and so on
      // will all refer to the 3rd workspace.
      binds {
      Mod+1 { focus-workspace "1"; }
      Mod+2 { focus-workspace "2"; }
      Mod+3 { focus-workspace "3"; }
      Mod+4 { focus-workspace "4"; }
      Mod+5 { focus-workspace "5"; }
      Mod+6 { focus-workspace "6"; }
      Mod+7 { focus-workspace "7"; }
      Mod+8 { focus-workspace "8"; }
      Mod+9 { focus-workspace "9"; }
      Mod+Shift+1 { move-column-to-workspace "1"; }
      Mod+Shift+2 { move-column-to-workspace "2"; }
      Mod+Shift+3 { move-column-to-workspace "3"; }
      Mod+Shift+4 { move-column-to-workspace "4"; }
      Mod+Shift+5 { move-column-to-workspace "5"; }
      Mod+Shift+6 { move-column-to-workspace "6"; }
      Mod+Shift+7 { move-column-to-workspace "7"; }
      Mod+Shift+8 { move-column-to-workspace "8"; }
      Mod+Shift+9 { move-column-to-workspace "9"; }
      }
    '';
  };
}
