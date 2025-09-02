#!/bin/bash

# Script mejorado para instalar la última versión de Waterfox en Void Linux,
# incluyendo la creación de un archivo .desktop para la integración con el menú de aplicaciones.

# --- Variables ---
INSTALL_DIR="/opt/waterfox"
SYMLINK_PATH="/usr/local/bin/waterfox"
DOWNLOAD_URL="https://cdn1.waterfox.net/waterfox/releases/latest/linux"
TEMP_FILE="/tmp/waterfox.tar.bz2"
DESKTOP_FILE_PATH="/usr/share/applications/waterfox.desktop"

# --- Comprobación de permisos ---
if [ "$(id -u)" -ne 0 ]; then
  echo "Este script debe ser ejecutado como root. Por favor, utiliza 'sudo'."
  exit 1
fi

# --- Comprobación de que curl esté instalado ---
if ! command -v curl &> /dev/null; then
    echo "El comando 'curl' no se encuentra. Por favor, instálalo primero."
    echo "Puedes instalarlo en Void Linux con: sudo xbps-install -S curl"
    exit 1
fi

# --- Funciones ---

# Función para limpiar en caso de error
cleanup() {
  echo "Ha ocurrido un error. Limpiando..."
  rm -f "$TEMP_FILE"
  rm -rf /tmp/waterfox
  exit 1
}

# --- Inicio del Script ---

# Captura de errores
trap cleanup ERR

# 1. Descargar la última versión de Waterfox
echo "Descargando la última versión de Waterfox..."
curl -L -o "$TEMP_FILE" "$DOWNLOAD_URL"

# 2. Extraer el archivo
echo "Extrayendo el archivo..."
tar -xjf "$TEMP_FILE" -C /tmp/

# 3. Mover los archivos al directorio de instalación
echo "Instalando Waterfox en $INSTALL_DIR..."
if [ -d "$INSTALL_DIR" ]; then
  rm -rf "$INSTALL_DIR"
fi
mv /tmp/waterfox "$INSTALL_DIR"

# 4. Crear un enlace simbólico para el ejecutable
echo "Creando un enlace simbólico en $SYMLINK_PATH..."
ln -sf "$INSTALL_DIR/waterfox" "$SYMLINK_PATH"

# 5. Crear el archivo .desktop para el menú de aplicaciones
echo "Creando la entrada de escritorio en $DESKTOP_FILE_PATH..."
# Usamos una ruta absoluta para el ejecutable para evitar fallos.
cat <<EOF > "$DESKTOP_FILE_PATH"
[Desktop Entry]
Version=1.0
Name=Waterfox
Comment=Navegador web de código abierto basado en Firefox
GenericName=Web Browser
Keywords=Internet;Browser;Web;
Exec=$INSTALL_DIR/waterfox %u
Terminal=false
Type=Application
Icon=$INSTALL_DIR/browser/chrome/icons/default/default128.png
Categories=Network;WebBrowser;
StartupWMClass=Waterfox
EOF

# 6. Actualizar la base de datos de aplicaciones del escritorio
echo "Actualizando la base de datos de aplicaciones..."
# Este comando asegura que el nuevo .desktop sea detectado por el entorno de escritorio.
update-desktop-database -q

# 7. Limpieza de archivos temporales
echo "Limpiando archivos temporales..."
rm -f "$TEMP_FILE"

echo ""
echo "¡Waterfox se ha instalado y configurado correctamente!"
echo "Ahora debería aparecer en tu menú de aplicaciones."
echo "También puedes ejecutarlo escribiendo 'waterfox' en la terminal."

exit 0
