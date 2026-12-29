#!/bin/bash

# Check if NOT running in a virtual machine
if [[ $(systemd-detect-virt) == "none" ]]; then
  echo "Not running in a virtual machine. Aborting."
  exit 1 # Exit with an error code
fi

# Virtual machine detected. Continuing with Kali setup.
echo "Virtual machine detected. Continuing with Kali setup."

# Global variables
ZSHRC="$HOME/.zshrc"
MAIN_URL='https://raw.githubusercontent.com/JavaliMZ/setup_kali/main'

############################################
############# Main script ##################
############################################

# Install necessary packages
packages=(
    git
    nala
    libpcap-dev
    pipx
    i3
    alacritty
    picom
    rofi
    python3-i3ipc
    podman
    feh
    seclists
    golang
    fzf
    moreutils
    jq
    xclip
    massdns
    netexec
    nmap
    html2text
    htop
    bat
    python3-impacket
    goshs
    isc-dhcp-client
)

sudo apt install -y "${packages[@]}"

curl -sS https://starship.rs/install.sh | sh

go install -v github.com/projectdiscovery/pdtm/cmd/pdtm@latest
go install -v github.com/heartbeatsjp/check-tls-cert@latest
go install -v github.com/s0md3v/smap/cmd/smap@latest

$HOME/go/bin/pdtm -ia

pipx install git+https://github.com/JavaliMZ/javali_tools.git
pipx install git+https://github.com/JavaliMZ/pylog.git

# Download and setup config files
mkdir -p $HOME/.config/i3
wget -O $HOME/.config/i3/config $MAIN_URL/config
wget -O $HOME/.config/i3/alternating_layouts.py $MAIN_URL/alternating_layouts.py
chmod +x $HOME/.config/i3/alternating_layouts.py

mkdir -p $HOME/.config/alacritty
wget -O $HOME/.config/alacritty/alacritty.toml $MAIN_URL/alacritty.toml

wget -O $HOME/.config/gromit-mpx.cfg $MAIN_URL/gromit-mpx.cfg
wget -O $HOME/.zshrc_javali $MAIN_URL/.zshrc_javali
wget -O $HOME/.tmux.conf $MAIN_URL/.tmux.conf
wget -O $HOME/.nanorc $MAIN_URL/.nanorc



# Add .zshrc_javali to .zshrc
if ! grep -q "source $HOME/.zshrc_javali" $ZSHRC; then
    echo "source $HOME/.zshrc_javali" >> $ZSHRC
fi


# Add custom nuclei templates from my personal GitHub 
NUCLEI_TEMPLATES_URL='https://github.com/JavaliMZ/nuclei-templates/archive/refs/heads/main.zip'
wget -O $HOME/Documents/nuclei-templates.zip $NUCLEI_TEMPLATES_URL
unzip $HOME/Documents/nuclei-templates.zip -d $HOME/Documents/
mv $HOME/Documents/nuclei-templates-main/Templates $HOME/Documents/nuclei-templates-javali
rm $HOME/Documents/nuclei-templates.zip
rm -rf $HOME/Documents/nuclei-templates-main

# Add repository docker to podman
mkdir -p "$HOME/.config/containers"
echo 'unqualified-search-registries = ["docker.io"]' | sudo tee -a /etc/containers/registries.conf

sudo apt autoremove


# 1. Login automático no LightDM
sudo install -d /etc/lightdm/lightdm.conf.d

sudo tee /etc/lightdm/lightdm.conf.d/50-autologin.conf >/dev/null <<'EOF'
[Seat:*]
autologin-user=kali
autologin-user-timeout=0
EOF

# 2. Desativar screensaver e bloqueio
xfconf-query -c xfce4-screensaver -p /saver/enabled --create -t bool -s false
xfconf-query -c xfce4-screensaver -p /lock/enabled --create -t bool -s false

# 3. Desativar suspensão e hibernação por inatividade (alimentação AC)
xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/inactivity-on-ac --create -t int -s 0
xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/inactivity-sleep-mode-on-ac --create -t int -s 0

# 4. Impedir que o ecrã se desligue
xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/dpms-enabled --create -t bool -s false
xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/blank-on-ac --create -t int -s 0

echo "Setup completed successfully!"
