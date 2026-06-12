#!/usr/bin/env bash

validate_dependencies() {
    local dependencias=("gum" "fzf" "git" "github-cli" "less")
    local faltan=()

    for pkg in "${dependencias[@]}"; do
        if ! pacman -Qi "$pkg" &> /dev/null; then
            faltan+=("$pkg")
        fi
    done

    if [ ${#faltan[@]} -ne 0 ]; then
        echo -e "${YELLOW}[!] Dependencias ausentes detectadas: ${RED}${faltan[*]}${NC}"
        
        if command -v gum &> /dev/null; then
            if ! gum confirm "¿Deseas instalar las dependencias con pacman de inmediato?"; then
                echo "❌ Cancelado."; exit 1
            fi
        else
            echo -n -e "¿Instalar automáticamente? (s/n): "
            read -r ans
            [[ ! "$ans" =~ ^[Ss]$ ]] && { echo "❌ Cancelado."; exit 1; }
        fi

        echo -e "\n${CYAN}[*] Ejecutando pacman...${NC}"
        sudo pacman -Sy --noconfirm "${faltan[@]}"
    fi
}

validate_git_repo() {
    if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
        echo ""
        gum style --foreground 196 --bold "⚠️ Error de Contexto:"
        gum style --foreground 214 "Esta función requiere que el proyecto esté inicializado con Git."
        echo ""
        gum confirm "¿Deseas regresar al menú principal?" --default=true --selected.background=196
        return 1
    fi
    return 0
}

validate_github_auth() {
    if ! gh auth status &> /dev/null; then
        gum style --foreground 214 "⚠️ Aviso: Requiere autenticación de GitHub CLI."
        if gum confirm "¿Quieres iniciar sesión ahora?"; then
            gh auth login
        else
            return 1
        fi
    fi
    return 0
}