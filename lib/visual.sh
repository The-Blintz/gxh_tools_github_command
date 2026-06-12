#!/usr/bin/env bash

show_welcome() {
    gum style \
        --foreground 99 --border-foreground 99 --border double \
        --align center --width 65 --margin "1" --padding "0 1" \
        "" "🐙 GXH: GIT & GITHUB INTERACTIVE MANAGER v3.0 🐙" "Control de Flujo Visual para Arch Linux" ""
}

show_main_menu() {
    local dir_name=$(basename "$PWD")
    local branch_name
    
    if git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
        branch_name="🌿 Rama: $(git branch --show-current)"
        gum style --foreground 212 " 📂 Proyecto: $dir_name │ $branch_name"
    else
        # Advertencia amigable integrada en el diseño del panel
        gum style --foreground 214 " 📂 Proyecto: $dir_name │ ⚠️ CARPETA SIN RASTRAR (NO GIT)"
    fi
    echo "────────────────────────────────────────────────────────────"
    
    gum choose \
        "📊 Ver Git Graph (Árbol Dinámico Interactivo)" \
        "🌿 Módulo de Ramas (Crear, cambiar o fusionar)" \
        "💾 Guardado Rápido e Intuitivo (Smart Commit)" \
        "🚀 Módulo GitHub (Inicializar, Subir Proyecto o PRs)" \
        "🚨 Módulo de Emergencias (Auxilio y Contingencias)" \
        "❌ Salir"
}

run_git_graph() {
    # Aquí sí bloqueamos porque no se puede graficar la nada
    if ! validate_git_repo; then return; fi
    clear
    
    gum style --foreground 99 --bold " 📊 VISOR GRÁFICO INTERACTIVO DE ENTORNO"
    echo " Use las flechas [↑↓] para navegar │ [ENTER] para inspeccionar │ [ESC] salir"
    echo "────────────────────────────────────────────────────────────"

    local commit_sha
    commit_sha=$(git log --oneline --color=always | fzf \
        --ansi \
        --height=80% \
        --border=rounded \
        --prompt="🔍 Filtrar historial ❯ " \
        --pointer="▶" \
        --marker="*" \
        --header="Historial de Commits" \
        --preview-window="right:60%:border-left" \
        --preview="echo -e '\033[1;35m🌿 ÁRBOL DE BIFURCACIONES Remotas/Locales:\033[0m\n'; \
                   git --no-pager log --graph --color=always --oneline --decorate --all | grep -C 5 {1}; \
                   echo -e '\n\033[1;36m📝 DETALLE DEL COMMIT SELECCIONADO:\033[0m\n'; \
                   git show --color=always --stat {1}")

    if [ -n "$commit_sha" ]; then
        local sha=$(echo "$commit_sha" | awk '{print $1}')
        clear
        gum style --foreground 39 "📂 Cambios del Commit [$sha]:"
        echo "────────────────────────────────────────────────────────────"
        git show --color=always "$sha" | less -R
    fi
}