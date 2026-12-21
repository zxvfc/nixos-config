{ pkgs, ... }: {
  environment.systemPackages = [ pkgs.godotPackages_4_8.godot ];
}
