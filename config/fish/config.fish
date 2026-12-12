if status is-interactive
    set -g fish_greeting
    fastfetch
    abbr -a update 'sudo pacman -Syu && flatpak update -y && flatpak uninstall --unused -y && pacman -Qdtq | sudo pacman -Rns -'
end
