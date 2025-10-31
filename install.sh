#!/bin/bash

# Función para mostrar mensajes de bienvenida
show_welcome_message() {
    echo "----------------------------------------------------"
    echo "         Instalador de WSYSFDash"
    echo "----------------------------------------------------"
    echo "Este script automatizará la instalación y configuración"
    echo "del panel de control para pYSFReflector."
    echo
}

# Llama a la función de bienvenida
show_welcome_message

# Función para verificar la instalación de pYSFReflector
check_pysfreflector_installation() {
    echo "Verificando la instalación de pYSFReflector..."
    if [ -f /usr/local/bin/YSFReflector ] || [ -f /usr/bin/YSFReflector ]; then
        echo "pYSFReflector encontrado."
    else
        echo "Error: pYSFReflector no se encuentra en las rutas de instalación comunes."
        echo "Por favor, instale pYSFReflector antes de continuar."
        exit 1
    fi
}

# Llama a la función para verificar pYSFReflector
check_pysfreflector_installation

# Función para recopilar la información necesaria
gather_info() {
    echo "Por favor, introduzca la siguiente información:"
    read -p "Puerto para el panel de control (por defecto: 8000): " dashboard_port
    dashboard_port=${dashboard_port:-8000}

    read -p "Puerto para el websocket (por defecto: 5678): " websocket_port
    websocket_port=${websocket_port:-5678}

    read -p "Ruta del directorio de registro de YSFReflector (por defecto: /var/log/YSFReflector/): " log_dir
    log_dir=${log_dir:-/var/log/YSFReflector/}

    echo "----------------------------------------------------"
    echo "Configuración:"
    echo "Puerto del panel de control: $dashboard_port"
    echo "Puerto del websocket: $websocket_port"
    echo "Directorio de registro: $log_dir"
    echo "----------------------------------------------------"

    # Actualizar archivos de configuración
    sed -i "s/^\(Port=\).*/\1$websocket_port/" logtailer.ini
    sed -i "s|^\(Logdir=\).*|\1$log_dir|" logtailer.ini
    sed -i "s/^\(var WebsocketsPath = \).*/\1\"YSFReflector\";/" html/js/config.js

    echo "Archivos de configuración actualizados."
}

# Llama a la función para recopilar información
gather_info

# Función para instalar dependencias
install_dependencies() {
    echo "Instalando dependencias..."
    if [ -x "$(command -v apt)" ]; then
        sudo apt update
        sudo apt install -y python3-websockets python3-psutil
        sudo pip3 install ansi2html
    elif [ -x "$(command -v dnf)" ]; then
        sudo dnf install -y python3-websockets python3-psutil
        sudo pip3 install ansi2html
    elif [ -x "$(command -v yum)" ]; then
        sudo yum install -y python3-websockets python3-psutil
        sudo pip3 install ansi2html
    else
        echo "Error: No se pudo encontrar un gestor de paquetes compatible."
        exit 1
    fi
    echo "Dependencias instaladas."
}

# Llama a la función para instalar dependencias
install_dependencies

# Función para copiar archivos y configurar los servicios del sistema
setup_system() {
    echo "Configurando el sistema..."
    sudo mkdir -p /opt/WSYSFDash
    sudo cp -r . /opt/WSYSFDash/
    sudo chown -R $USER:$USER /opt/WSYSFDash

    sudo cp /opt/WSYSFDash/systemd/http.server.service /lib/systemd/system/
    sudo cp /opt/WSYSFDash/systemd/logtailer.service /lib/systemd/system/

    sudo sed -i "s/<your username>/$USER/" /lib/systemd/system/http.server.service
    sudo sed -i "s/8000/$dashboard_port/" /lib/systemd/system/http.server.service
    sudo sed -i "s/<your username>/$USER/" /lib/systemd/system/logtailer.service

    sudo systemctl daemon-reload
    sudo systemctl enable http.server.service
    sudo systemctl enable logtailer.service
    sudo systemctl start http.server.service
    sudo systemctl start logtailer.service

    echo "----------------------------------------------------"
    echo "Instalación completada."
    echo "Puede acceder al panel de control en http://<su_ip>:$dashboard_port"
    echo "----------------------------------------------------"
}

# Llama a la función para configurar el sistema
setup_system
