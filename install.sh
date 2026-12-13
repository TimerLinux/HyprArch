#!/usr/bin/env bash
main() {
    cd "$HOME" || exit 1

    # Pakiety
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
        unrar
        unzip
        uwsm
        xdg-desktop-portal-hyprland
    )
    sudo pacman -S --needed --noconfirm "${PKGS[@]}"

    # Pobranie repo
    rm -rf ~/HyprArch
    git clone https://github.com/TimerLinux/HyprArch.git

    # Konfiguracja użytkownika
    cp -a ~/HyprArch/config/. ~/.config/
    chmod +x ~/.config/hypr/scripts/theme-reload
    xdg-mime default org.gnome.Nautilus.desktop inode/directory
    sudo chsh -s /usr/bin/fish "$USER"
    sudo usermod -c "Arch Linux" "$USER"

    # Konfiguracja systemu
    sudo cp ~/HyprArch/system/reflector/reflector.conf /etc/xdg/reflector/reflector.conf
    sudo cp ~/HyprArch/system/greetd/config.toml /etc/greetd/config.toml
    sudo mkdir -p /var/lib/noctalia-greeter
    sudo cp ~/HyprArch/system/noctalia-greeter/greeter.toml /var/lib/noctalia-greeter/greeter.toml
    sudo noctalia-greeter passwordless-sync enable "$USER"
    echo "ntsync" | sudo tee /etc/modules-load.d/ntsync.conf

    # Usługi
    sudo systemctl disable getty@tty1.service
    sudo systemctl enable greetd
    sudo systemctl enable --now btrfs-scrub@-.timer
    sudo systemctl enable --now paccache.timer
    sudo systemctl enable --now reflector.timer

    # Flatpak
    sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    FLATPAKS=(
        app.zen_browser.zen
        com.discordapp.Discord
        com.valvesoftware.Steam
        com.vscodium.codium
        io.github.Faugus.faugus-launcher
        io.github.giantpinkrobots.varia
        io.github.ilya_zlobintsev.LACT
        io.github.kolunmi.Bazaar
        io.github.radiolamp.mangojuice
        org.gimp.GIMP
        org.kde.ark
        org.qbittorrent.qBittorrent
        org.videolan.VLC
        com.ktechpit.whatsie
        org.freedesktop.Platform.VulkanLayer.MangoHud/x86_64/26.08
        com.valvesoftware.Steam.CompatibilityTool.Proton-GE
    )
    sudo flatpak install -y --noninteractive flathub "${FLATPAKS[@]}"

    # Flatpak overrides
    sudo flatpak override --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro
    sudo flatpak override --filesystem='~/.var/app/com.valvesoftware.Steam' io.github.Faugus.faugus-launcher
    
    # Reguły udev dla padów (Steam z Flatpaka)
    sudo curl -L -o /etc/udev/rules.d/60-steam-input.rules https://raw.githubusercontent.com/ValveSoftware/steam-devices/master/60-steam-input.rules
    sudo udevadm control --reload

    # Ukrycie zbędnych skrótów w launcherze (przetrwa aktualizacje pakietów)
    mkdir -p ~/.local/share/applications
    for app in lstopo dev.noctalia.Noctalia uuctl qv4l2 qvidcap; do
        printf '[Desktop Entry]\nType=Application\nName=%s\nNoDisplay=true\n' "$app" > ~/.local/share/applications/"$app".desktop
    done

    # Kernel i initramfs
    for p in quiet fbcon=vc:2-6; do grep -qw -- "$p" /etc/kernel/cmdline || sudo sed -i "1 s|\$| $p|" /etc/kernel/cmdline; done
    sudo sed -i 's/^HOOKS=.*/HOOKS=(systemd autodetect microcode modconf block filesystems)/' /etc/mkinitcpio.conf
    sudo mkinitcpio -P

    # Sprzątanie
    rm -rf ~/HyprArch
}
main "$@"; exit
