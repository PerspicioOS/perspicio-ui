#!/bin/sh
# Gera os pacotes .deb do Perspicio UI (rodar dentro da pasta do projeto, no Debian 13).
set -e
cd "$(dirname "$0")"

# Evita erro de "relógio" quando o zip veio de outro computador
find . -type f -exec touch {} +

sudo apt install -y build-essential debhelper dpkg-dev fakeroot cmake ninja-build pkg-config \
    qt6-base-dev qt6-declarative-dev qt6-declarative-dev-tools libkf6windowsystem-dev kwayland-dev

dpkg-buildpackage -us -uc -b

echo
echo "Pronto! Os pacotes estão na pasta acima:"
ls -1 ../qml6-module-perspicio-ui_*.deb ../perspicio-ui-gallery_*.deb
echo
echo "Instalar a biblioteca:          sudo apt install ../qml6-module-perspicio-ui_*.deb"
echo "Instalar também a Gallery:      sudo apt install ../qml6-module-perspicio-ui_*.deb ../perspicio-ui-gallery_*.deb"
