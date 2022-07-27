#!/bin/bash 
printf "FSline:kiosk\n"

if [[ $UID -ne 0 ]]; then
    sudo -p 'Restarting as root, password: ' bash $0 "$@"
    exit $?
fi

apt purge -y snapd 
apt remove -y apport

#apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys 4E1B983C5B393194
#add-apt-repository -u -y 'deb http://ppa.launchpad.net/canonical-chromium-builds/stage/ubuntu bionic main'

apt install -y --no-install-recommends python3-pip metacity unclutter openssh-server x11vnc curl
#apt install -y --allow-downgrades -t bionic chromium-browser chromium-browser-l10n chromium-chromedriver chromium-codecs-ffmpeg
#apt install -y --allow-downgrades -t bionic chromium-codecs-ffmpeg-extra

wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list

apt update -y

apt-mark unhold google-chrome-stable

apt install google-chrome-stable

apt-mark hold google-chrome-stable

CHVER=$(google-chrome --version | cut -d ' ' -f3 | rev | cut -d '.' -f2- | rev)

CHDVER=$(wget -O- https://chromedriver.storage.googleapis.com/LATEST_RELEASE_$CHVER )

wget https://chromedriver.storage.googleapis.com/$CHDVER/chromedriver_linux64.zip -O ./chromedriver_linux64.zip && \
unzip -u chromedriver_linux64.zip chromedriver && \
mv chromedriver /usr/local/bin/

apt install -y ffmpeg sqlite3 va-driver-all libva2 libva-x11-2 libva-glx2 libva-drm2 libva-wayland2
useradd --shell /bin/bash --create-home --groups audio,video,tty,lp,uucp,dialout --home-dir /var/lib/kiosk kiosk

kioskpsw=$(dd if=/dev/urandom bs=1 count=9 | base64)
printf "${kioskpsw}\n${kioskpsw}" | passwd kiosk

pip3 install --upgrade --no-index --find-links wheels/ ATM FSLine touch_calibrator
tar xf ./services.tar.gz -C / --group=root --owner=root

chown -R kiosk:kiosk /var/lib/kiosk

apt-mark hold snapd

printf "IP: "
ip a | grep global | cut -d " " -f 6

printf "Пароль сессии kiosk: ${kioskpsw}\n"

rm -rf ./
