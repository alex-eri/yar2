#!/bin/bash 
printf "FSline:kiosk\n"

if [[ $UID -ne 0 ]]; then
    sudo -p 'Restarting as root, password: ' bash $0 "$@"
    exit $?
fi

apt purge -y snapd 

apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys 4E1B983C5B393194
add-apt-repository -u -y 'deb http://ppa.launchpad.net/canonical-chromium-builds/stage/ubuntu bionic main'

apt install -y --no-install-recommends python3-pip metacity unclutter openssh-server x11vnc
apt install -y -t bionic chromium-browser chromium-browser-l10n chromium-chromedriver chromium-codecs-ffmpeg-extra
apt install -y ffmpeg sqlite3 va-driver-all libva2 libva-x11-2 libva-glx2 libva-drm2 libva-wayland2
useradd --shell /bin/bash --create-home --groups audio,video,tty,lp,uucp,dialout --home-dir /var/lib/kiosk kiosk

kioskpsw=$(dd if=/dev/urandom bs=1 count=9 | base64)
printf "${kioskpsw}\n${kioskpsw}" | passwd kiosk

pip3 install --upgrade --no-index --find-links wheels/ FSLine touch_calibrator
tar xf ./services.tar.gz -C / --group=root --owner=root

echo snapd hold | sudo dpkg --set-selections

printf "IP: "
ip a | grep global | cut -d " " -f 6

printf "Пароль сессии kiosk: ${kioskpsw}\n"