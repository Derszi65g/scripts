#!/bin/bash

# -----------------------------------------------------------------------------
# Script para construir e instalar Vesktop en Void Linux usando xbps-src.
#
# Uso:
# 1. Guarda este archivo como 'instalar-vesktop.sh'.
# 2. Dale permisos de ejecución: chmod +x instalar-vesktop.sh
# 3. Ejecútalo: ./instalar-vesktop.sh
# -----------------------------------------------------------------------------

# Salir inmediatamente si un comando falla.
set -e

# --- Colores para una salida más clara ---
C_RESET='\033[0m'
C_RED='\033[0;31m'
C_GREEN='\033[0;32m'
C_YELLOW='\033[0;33m'
C_BLUE='\033[0;34m'

# --- Funciones auxiliares para imprimir mensajes ---
info() {
    echo -e "${C_BLUE}[INFO]${C_RESET} $1"
}
success() {
    echo -e "${C_GREEN}[ÉXITO]${C_RESET} $1"
}
warn() {
    echo -e "${C_YELLOW}[AVISO]${C_RESET} $1"
}
error() {
    echo -e "${C_RED}[ERROR]${C_RESET} $1" >&2
    exit 1
}

# --- Función Principal ---
main() {
    info "Iniciando la instalación de Vesktop para Void Linux."
    warn "Este script clonará el repositorio void-packages (si no existe) y construirá el paquete desde la fuente."

    # 1. Comprobar dependencias
    info "Comprobando dependencias necesarias (git, xtools)..."
    for pkg in git xtools; do
        if ! xbps-query -p pkg-name "$pkg" &>/dev/null; then
            error "El paquete '$pkg' no está instalado. Por favor, instálalo con 'sudo xbps-install -S $pkg' y vuelve a ejecutar el script."
        fi
    done
    success "Las dependencias están instaladas."

    # 2. Configurar el repositorio void-packages
    local VP_DIR="$HOME/void-packages"
    if [ -d "$VP_DIR" ]; then
        info "El directorio '$VP_DIR' ya existe. Actualizando..."
        cd "$VP_DIR" && git pull origin master
    else
        info "Clonando el repositorio void-packages en '$VP_DIR'..."
        git clone --depth 1 https://github.com/void-linux/void-packages.git "$VP_DIR"
        cd "$VP_DIR"
    fi

    # 3. Inicializar el entorno de construcción (si no está hecho)
    if [ ! -d "masterdir" ]; then
        info "Inicializando el entorno de construcción con './xbps-src binary-bootstrap'..."
        ./xbps-src binary-bootstrap
        success "Entorno de construcción inicializado."
    else
        info "El entorno de construcción ya está inicializado."
    fi

    # 4. Descargar la plantilla de Vesktop
    local template_url="https://raw.githubusercontent.com/CODJointOps/vesktop-void-template/main/template"
    local vesktop_pkg_dir="srcpkgs/vesktop"
    info "Descargando la plantilla de Vesktop..."
    mkdir -p "$vesktop_pkg_dir"
    curl -L "$template_url" -o "$vesktop_pkg_dir/template" || error "La descarga de la plantilla falló."
    success "Plantilla descargada correctamente."

    # 5. Construir el paquete
    info "Construyendo el paquete 'vesktop'. Este proceso puede tardar bastante."
    warn "Por favor, ten paciencia y no interrumpas el script."
    ./xbps-src pkg vesktop || error "La construcción del paquete falló. Revisa los mensajes de error para más detalles."
    success "¡El paquete de Vesktop se ha construido con éxito!"

    # 6. Instalar el paquete construido
    info "Instalando el paquete local de Vesktop."
    warn "Se te pedirá tu contraseña de administrador (sudo)."
    sudo xbps-install --repository=hostdir/binpkgs vesktop || error "La instalación del paquete falló."

    echo
    success "¡Vesktop ha sido instalado correctamente en tu sistema!"
    info "Puedes ejecutarlo desde el menú de aplicaciones o escribiendo 'vesktop' en la terminal."
    info "Para actualizarlo en el futuro, simplemente vuelve a ejecutar este script."
}

# --- Iniciar la ejecución del script ---
main
