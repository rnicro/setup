#!/bin/sh

set -e

if [ "$(id -u)" -eq 0 ]; then
    echo "Do not run this script as root."
    exit 1
fi

echo "Installing base packages"
sudo xbps-install -Sy void-repo-nonfree
sudo xbps-install -Sy foot pipewire wireplumber vim zathura-pdf-mupdf yazi elogind \
    grim libspa-bluetooth bluez polkit mesa-dri mesa-vulkan-intel vulkan-loader intel-media-driver tlp wlroots0.20-devel \
    make pkg-config gcc noto-fonts-ttf intel-ucode gnupg

sudo xbps-reconfigure -f "linux$(uname -r | cut -d. -f1-2)"

cd "$HOME"

rnicro=https://github.com/rnicro/setup/raw/refs/heads/main/HOME

download() {
    aria2c -x16 -s16 -k1M --allow-overwrite=true "$1" -d "$2"
}

cd "$HOME"

echo "Enabling selected services"

sudo ln -s /etc/sv/tlp /var/service/tlp
sudo ln -s /etc/sv/dbus /var/service/dbus
sudo ln -s /etc/sv/elogind /var/service/elogind

sudo usermod -aG bluetooth "$USER"

echo "Removing unused services"

cd /var/service

sudo rm -f agetty-tty3
sudo rm -f agetty-tty4
sudo rm -f agetty-tty5
sudo rm -f agetty-tty6

cd "$HOME"

echo "Creating user directories"
mkdir -p .config/tofi .config/foot .config/velotype
mkdir -p Downloads Pictures

echo "Downloading configuration files and dotfiles"

download "$rnicro/.bash_profile" "$HOME"
download "$rnicro/.bashrc" "$HOME"

download "$rnicro/.config/foot/foot.ini" "$HOME/.config/foot"
download "$rnicro/.config/tofi/config" "$HOME/.config/tofi"
download "$rnicro/.config/tofi/tofi-status.sh" "$HOME/.config/tofi"
download "$rnicro/.config/velotype/config.toml" "$HOME/.config/velotype"

download "$rnicro/start.sh" "$HOME"
download "$rnicro/bookmarks.html.gpg" "$HOME"
download "$rnicro/aftermath" "$HOME"
download "$rnicro/dwl.tar" "$HOME"
download "$rnicro/notes.tar.gpg" "$HOME"

chmod +x .config/tofi/tofi-status.sh
chmod +x start.sh

echo "Extracting and configuring dwl"
tar xf notes.tar.gpg
rm notes.tar.gpg

echo "Downloading optional software"

if ldd --version 2>&1 | grep -qi musl; then

    echo "musl detected"

    # download $repo/linux7.3-7.3.5_1.x86_64-musl.xbps "$HOME"
    # download $repo/linux7.3-headers-7.3.5_1.x86_64-musl.xbps "$HOME"

    # download $repo/velotype-0.7.8_1.x86_64-musl.xbps "$HOME"

    # download $repo/librewolf-161.0_7.x86_64-musl.xbps "$HOME"

    # download $repo/wlsunset-0.4.0_2.x86_64-musl.xbps "$HOME"

    # download $repo/brightnessctl-0.5.1_2.x86_64-musl.xbps "$HOME"

    # download $repo/tofi-0.9.1_2.x86_64-musl.xbps "$HOME"

    # download $repo/aria2-1.37.0_3.x86_64-musl.xbps "$HOME"

    # xbps-rindex -a *.xbps

    # sudo xbps-install -R . -y aria2-1.37.0_3 brightnessctl-0.5.1_2 linux7.3-7.3.5_1 linux7.3-headers-7.3.5_1 tofi-0.9.1_2 velotype-0.7.8_1 wlsunset-0.4.0_2

    # rm *.xbps

else

    echo "glibc detected"

    sudo xbps-install -Sy binutils curl xz

    mkdir -p xdeb

    download https://github.com/xdeb-org/xdeb/raw/refs/heads/master/xdeb "$HOME/xdeb"
    chmod +x xdeb/xdeb

    aria2c -x5 -s5 -k1M https://github.com/rnicro/repo/releases/download/xbps-build-92-1/wlsunset-0.4.0_1.x86_64.xbps https://github.com/rnicro/repo/releases/download/xbps-build-91-1/velotype-0.7.8_1.x86_64.xbps https://github.com/rnicro/repo/releases/download/xbps-build-90-1/tofi-0.9.1_1.x86_64.xbps https://github.com/rnicro/repo/releases/download/xbps-build-88-1/foot-1.28.0_1.x86_64.xbps https://github.com/rnicro/repo/releases/download/xbps-build-88-1/foot-terminfo-1.28.0_1.x86_64.xbps https://github.com/rnicro/repo/releases/download/xbps-build-85-1/dwl-0.9_1.x86_64.xbps https://github.com/rnicro/repo/releases/download/xbps-build-84-1/aria2-1.37.0_1.x86_64.xbps https://github.com/rnicro/repo/releases/download/xbps-build-83-1/brightnessctl-0.5.1_1.x86_64.xbps

    sudo xbps-install -R . -y aria2-1.37.0_1 brightnessctl-0.5.1_1 tofi-0.9.1_1 velotype-0.7.8_1 wlsunset-0.4.0_1
    
    echo "Downloading helium browser"
    download https://github.com/imputnet/helium-linux/releases/download/0.22.5.1/helium-bin_0.22.5.1-1_amd64.deb "$HOME"

fi

echo "Setup complete. Review ~/aftermath for remaining tasks."
