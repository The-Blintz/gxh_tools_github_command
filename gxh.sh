#!/usr/bin/env bash

export RUTA_ORIGINAL="$PWD"
unset git

SOURCE="${BASH_SOURCE[0]}"
while [ -h "$SOURCE" ]; do
    DIR_REAL="$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )"
    SOURCE="$(readlink "$SOURCE")"
    [[ "$SOURCE" != /* ]] && SOURCE="$DIR_REAL/$SOURCE"
done
export DIR_HERRAMIENTA="$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )"

funcion_instalar_gxh() {
    clear
    gum style --foreground 99 "🐙 INSTALADOR AUTOMÁTICO DE ENTORNO 'gxh'"
    echo "────────────────────────────────────────────────────────────"
    chmod +x "${DIR_HERRAMIENTA}/gxh.sh"
    
    local METODO=$(gum choose \
        "👤 Local (Agrega ~/.local/bin a tu configuración .zshrc)" \
        "💻 Global System (Crea enlace en /usr/local/bin usando sudo)" \
        "❌ Cancelar")

    if [[ "$METODO" == *"Local"* ]]; then
        mkdir -p "$HOME/.local/bin"
        ln -sf "${DIR_HERRAMIENTA}/gxh.sh" "$HOME/.local/bin/gxh"
        if ! grep -q ".\local/bin" "$HOME/.zshrc" 2>/dev/null; then
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
        fi
        exit 0
    elif [[ "$METODO" == *"Global System"* ]]; then
        sudo ln -sf "${DIR_HERRAMIENTA}/gxh.sh" /usr/local/bin/gxh
        exit 0
    else
        exit 0
    fi
}

if [[ "$1" == "--install" ]]; then
    if ! pacman -Qi gum &> /dev/null; then
        sudo pacman -Sy --noconfirm gum
    fi
    funcion_instalar_gxh
fi

# CARGA DE LIBRERÍAS
cd "$DIR_HERRAMIENTA"
source lib/config.sh
source lib/validate.sh
source lib/visual.sh
source lib/ramas.sh
source lib/github.sh
source lib/rescue.sh

mkdir -p logs backups
validate_dependencies  # Valida paquetes de pacman, no si hay git.

cd "$RUTA_ORIGINAL"

while true; do
    clear
    show_welcome
    
    # Renderizar Menú Principal (Ahora no se rompe si no hay Git)
    SELECTION=$(show_main_menu)
    [ -z "$SELECTION" ] && { echo "Operación finalizada."; exit 0; }

    if [[ "$SELECTION" == *"Ver Git Graph"* ]]; then
        run_git_graph
    elif [[ "$SELECTION" == *"Módulo de Ramas"* ]]; then
        modulo_ramas
    elif [[ "$SELECTION" == *"Guardado Rápido"* ]]; then
        modulo_guardar
    elif [[ "$SELECTION" == *"Módulo GitHub"* ]]; then
        modulo_github  # <-- Este módulo ahora te dejará inicializar el repositorio
    elif [[ "$SELECTION" == *"Módulo de Emergencias"* ]]; then
        modulo_auxilio
    elif [[ "$SELECTION" == *"Salir"* ]]; then
        clear
        echo "👋 ¡Gracias por usar gxh!"
        exit 0
    fi
done