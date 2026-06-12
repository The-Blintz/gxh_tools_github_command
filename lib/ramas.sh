#!/usr/bin/env bash

modulo_ramas() {
    if ! validate_git_repo; then return; fi
    
    while true; do
        clear
        gum style --foreground 39 "🌿 GESTIÓN DE RAMAS INTERACTIVA"
        echo "────────────────────────────────────────────────────────────"
        
        local SELECTION=$(gum choose \
            "🔍 Cambiar de Rama (Checkout con Preview)" \
            "➕ Crear Nueva Rama" \
            "🤝 Fusionar Ramas (Merge)" \
            "↩️ Volver al Menú Principal")

        case "$SELECTION" in
            *"Cambiar de Rama"*)
                local target_branch
                target_branch=$(git branch --all | grep -v 'HEAD ->' | sed "s/.* //" | sort -u | fzf --prompt="Selecciona rama ❯ " --height=60% --border --preview "git log -n 5 --oneline --color=always {}")
                if [ -n "$target_branch" ]; then
                    local clean_branch=$(echo "$target_branch" | sed 's|remotes/origin/||')
                    gum spin --spinner dot --title "Cambiando de rama a $clean_branch..." -- git checkout "$clean_branch"
                    sleep 1
                fi
                ;;
            *"Crear Nueva Rama"*)
                local branch_name=$(gum input --placeholder "Escribe el nombre de la nueva rama")
                if [ -n "$branch_name" ]; then
                    gum spin --spinner line --title "Generando estructura de rama..." -- git checkout -b "$branch_name"
                    gum style --foreground 82 "✔ Rama '$branch_name' desplegada e inyectada con éxito."
                    sleep 1.5
                fi
                ;;
            *"Fusionar Ramas"*)
                local merge_target=$(git branch | grep -v '*' | sed "s/ //g" | fzf --prompt="Selecciona la rama que vas a incorporar aquí ❯ ")
                if [ -n "$merge_target" ]; then
                    if gum confirm "¿Estás totalmente seguro de fusionar '$merge_target' dentro de la rama actual?"; then
                        gum spin --spinner pulse --title "Consolidando fusión de código..." -- git merge "$merge_target"
                        read -n 1 -s -r -p "Fusión completada. Presiona cualquier tecla para continuar..."
                    fi
                fi
                ;;
            *) break ;;
        esac
    done
}