#!/usr/bin/env bash
main() {
    cd "$HOME" || exit 1
        PKGS=(
        adw-gtk-theme
        base-devel
        btop
        fastfetch
        ffmpegthumbnailer
        fish
        flatpak
        fuse2
        git
        hyprland
        icoextract
        kitty
        nautilus
        noctalia
        noctalia-greeter
        nvidia-open
        nwg-look
        oxygen-cursors
        pacman-contrib
        papirus-icon-theme
        power-profiles-daemon
        python-pillow
        qt5-wayland
        qt6-wayland
        reflector
        uwsm
        xdg-desktop-portal-hyprland
    )
    sudo pacman -S --needed --noconfirm "${PKGS[@]}"
    git clone https://github.com/TimerLinux/HyprArch.git
    cp -a ~/HyprArch/config/. ~/.config/
    chmod +x ~/.config/hypr/scripts/theme-reload
    sudo cp ~/HyprArch/system/reflector/reflector.conf /etc/xdg/reflector/reflector.conf
    sudo cp ~/HyprArch/system/greetd/config.toml /etc/greetd/config.toml
    sudo mkdir -p /var/lib/noctalia-greeter
    sudo cp ~/HyprArch/system/noctalia-greeter/greeter.toml /var/lib/noctalia-greeter/greeter.toml
    sudo systemctl disable getty@tty1.service
    sudo systemctl enable greetd
    sudo chsh -s /usr/bin/fish $USER
    sudo usermod -c "Arch Linux" $USER
    sudo noctalia-greeter passwordless-sync enable $USER
    sudo systemctl enable --now btrfs-scrub@-.timer
    sudo systemctl enable --now paccache.timer
    sudo systemctl enable --now reflector.timer
    echo "ntsync" | sudo tee /etc/modules-load.d/ntsync.conf
    xdg-mime default org.gnome.Nautilus.desktop inode/directory
    sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    sudo flatpak install -y --noninteractive flathub io.github.kolunmi.Bazaar
    sudo flatpak override --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro
    for p in quiet fbcon=vc:2-6; do grep -qw -- "$p" /etc/kernel/cmdline || sudo sed -i "1 s|\$| $p|" /etc/kernel/cmdline; done
    sudo sed -i 's/^HOOKS=.*/HOOKS=(systemd autodetect microcode modconf block filesystems)/' /etc/mkinitcpio.conf
    sudo mkinitcpio -P
    cd "$HOME"
    rm -rf ~/HyprArch
    sudo rm /usr/share/applications/lstopo.desktop
    sudo rm /usr/share/applications/dev.noctalia.Noctalia.desktop
    sudo rm /usr/share/applications/uuctl.desktop
    sudo rm /usr/share/applications/qv4l2.desktop
    sudo rm /usr/share/applications/qvidcap.desktop
}
main "$@"; exit
