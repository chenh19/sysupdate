#!/usr/bin/env bash

# set terminal font color
TEXT_YELLOW="$(tput bold)$(tput setaf 3)"
TEXT_GREEN="$(tput bold)$(tput setaf 2)"
TEXT_RESET="$(tput sgr0)"

# check internet connection
sudo echo ""
wget -q --spider http://google.com
until [[ $? -eq 0 ]] ; do
    read -n1 -s -r -p "$(echo -e $TEXT_YELLOW'No internet connection! Please first connect to internet then press [Enter] to continue.'$TEXT_RESET)"$'\n'
    echo ""
    wget -q --spider http://google.com
done

# notify start
echo -e "${TEXT_YELLOW}Updating system...${TEXT_RESET}\n" && sleep 1

# sysupdate update
if ! dpkg -l | grep -q "^ii.*wget" ; then sudo apt install wget -y && sleep 1 ; fi
if ! dpkg -l | grep -q "^ii.*desktop-file-utils" ; then sudo apt install desktop-file-utils -y && sleep 1 ; fi
wget -q https://raw.githubusercontent.com/chenh19/sysupdate/refs/heads/main/.update.sh -O ~/.update.sh.tmp
wget -q https://raw.githubusercontent.com/chenh19/sysupdate/refs/heads/main/.shortcut.sh -O ~/.shortcut.sh
wget -q https://raw.githubusercontent.com/chenh19/sysupdate/refs/heads/main/.size-restore.sh -O ~/.size-restore.sh
if command -v R &> /dev/null; then
    wget -q https://raw.githubusercontent.com/chenh19/sysupdate/refs/heads/main/.update.R -O ~/.update.R
    if ! grep -q "alias rupdate='sudo Rscript ~/.update.R'" ~/.bashrc ; then echo -e "alias rupdate='sudo Rscript ~/.update.R'" >> ~/.bashrc ; fi
fi
[ -f ~/miniconda3/etc/profile.d/conda.sh ] && source ~/miniconda3/etc/profile.d/conda.sh
if command -v conda &> /dev/null; then
    wget -q https://raw.githubusercontent.com/chenh19/sysupdate/refs/heads/main/.conda_update.sh -O ~/.conda_update.sh
    if ! grep -q "alias pyupdate='bash ~/.conda_update.sh'" ~/.bashrc ; then echo -e "alias pyupdate='bash ~/.conda_update.sh'" >> ~/.bashrc ; fi
fi

# fix potential chrome repository i386 notice
if [ -f /etc/apt/sources.list.d/google-chrome.sources ] ; then
    if ! grep -q "Architectures: amd64" /etc/apt/sources.list.d/google-chrome.sources ; then
        echo -e "Architectures: amd64" | sudo tee -a /etc/apt/sources.list.d/google-chrome.sources >/dev/null 2>&1
    fi
fi

# apt update
sudo apt update && sudo apt full-upgrade -y
#sudo apt -t $(lsb_release -cs)-backports --with-new-pkgs upgrade -y
sudo apt autoremove -y && sudo apt clean && echo ""

# grub update
if grep -q "GRUB_TIMEOUT=0" /etc/default/grub ; then sudo sed -i 's+GRUB_TIMEOUT=0+GRUB_TIMEOUT=1+g' /etc/default/grub && sudo update-grub ; fi
if grep -q "GRUB_TIMEOUT=5" /etc/default/grub ; then sudo sed -i 's+GRUB_TIMEOUT=5+GRUB_TIMEOUT=1+g' /etc/default/grub && sudo update-grub ; fi
if grep -q "GRUB_TIMEOUT=30" /etc/default/grub ; then sudo sed -i 's+GRUB_TIMEOUT=30+GRUB_TIMEOUT=1+g' /etc/default/grub && sudo update-grub ; fi

# shortcuts and window sizes update
[ -f ~/.scale.sh ] && bash ~/.scale.sh >/dev/null 2>&1
[ -f ~/.shortcut.sh ] && bash ~/.shortcut.sh >/dev/null 2>&1
[ -f ~/.size-restore.sh ] && bash ~/.size-restore.sh >/dev/null 2>&1

# notify end
echo -e "${TEXT_GREEN}System up to date!${TEXT_RESET}\n" && sleep 1
if [ -s ~/.update.sh.tmp ] && bash -n ~/.update.sh.tmp 2>/dev/null; then mv ~/.update.sh.tmp ~/.update.sh ; else rm -f ~/.update.sh.tmp; fi
