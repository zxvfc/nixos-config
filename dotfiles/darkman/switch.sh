#!/bin/sh

if ! swaymsg -t get_version >/dev/null 2>&1; then
	SWAYSOCK=$(ls -t "$XDG_RUNTIME_DIR"/sway-ipc.*.sock 2>/dev/null | head -n 1)
	export SWAYSOCK
fi

case "$1" in
dark)
	theme="Bibata-Modern-Ice"
	ln -sf ~/.config/alacritty-themes/github_dark_high_contrast.toml ~/.config/alacritty-theme.toml
	cp --no-preserve=mode,timestamps ~/.config/waybar/dark.css ~/.config/waybar/colors.css
	ln -sf ~/.config/tofi/github_dark_high_contrast.conf ~/.config/tofi/config
	ln -sf ~/.config/mako/github_dark_high_contrast.conf ~/.config/mako/colors
	ln -sf ~/.config/sway/themes/github_dark_high_contrast ~/.config/sway-theme
	;;
light)
	theme="Bibata-Modern-Classic"
	ln -sf ~/.config/alacritty-themes/github_light_high_contrast.toml ~/.config/alacritty-theme.toml
	cp --no-preserve=mode,timestamps ~/.config/waybar/light.css ~/.config/waybar/colors.css
	ln -sf ~/.config/tofi/github_light_high_contrast.conf ~/.config/tofi/config
	ln -sf ~/.config/mako/github_light_high_contrast.conf ~/.config/mako/colors
	ln -sf ~/.config/sway/themes/github_light_high_contrast ~/.config/sway-theme
	;;
esac

gsettings set org.gnome.desktop.interface cursor-theme "$theme"
swaymsg seat '*' xcursor_theme "$theme" 24
grep '^client\.' ~/.config/sway-theme | while read -r cmd; do
	swaymsg -- "$cmd"
done
makoctl reload
