#!/usr/bin/env bash

modulo_github() {
    while true; do
        clear
        gum style --foreground 212 "🐙 AUTOMATIZACIÓN DE REMOTOS (GITHUB)"
        echo "────────────────────────────────────────────────────────────"

        # Menú rediseñado con opciones explícitas y separadas
        local SELECTION=$(gum choose \
            "📦 1. Inicializar SÓLO Git Local (Mantener seguro en mi PC)" \
            "🚀 2. Publicar Proyecto existente en GitHub (Subir a la nube)" \
            "🔄 3. Sincronizar Rama de un Golpe (Pull + Push)" \
            "📄 4. Crear una Pull Request (PR)" \
            "↩️ Volver al Menú Principal")

        case "$SELECTION" in
            *"1. Inicializar SÓLO Git Local"*)
                clear
                if git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
                    gum style --foreground 214 "ℹ Este proyecto ya tiene un repositorio Git local activo."
                    sleep 2
                    continue
                fi

                gum style --foreground 39 "📦 Preparando inicialización local..."
                if gum confirm "¿Deseas crear el repositorio Git local y congelar tus archivos en la rama 'main'?"; then
                    gum spin --spinner dot --title "Inicializando repositorio en disco..." -- bash -c "
                        git init >> '$LOG_FILE' 2>&1
                        git add -A
                        git commit -m 'Initial commit (Estructurado localmente por gxh)' >> '$LOG_FILE' 2>&1
                        git branch -M main
                    "
                    echo "────────────────────────────────────────────────────────────"
                    gum style --foreground 82 --bold "🎉 ¡PROYECTO INICIALIZADO LOCALMENTE!"
                    gum style --foreground 244 "Tus archivos están respaldados en tu historial local de Arch Linux."
                    gum style --foreground 244 "No se ha enviado nada a internet. Tú tienes el control."
                    echo "────────────────────────────────────────────────────────────"
                fi
                read -n 1 -s -r -p "Presiona cualquier tecla para continuar..."
                ;;

            *"2. Publicar Proyecto existente en GitHub"*)
                clear
                # Si el usuario no ha inicializado Git, lo forzamos a hacerlo primero de forma local
                if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
                    gum style --foreground 196 "⚠️ Error: No puedes publicar en GitHub un proyecto sin Git Local."
                    if gum confirm "¿Quieres inicializar el Git Local ahora mismo para poder continuar?"; then
                        git init >> "$LOG_FILE" 2>&1
                        git add -A
                        git commit -m "Initial commit (Autogestionado por gxh)" >> "$LOG_FILE" 2>&1
                        git branch -M main
                    else
                        continue
                    fi
                fi

                # Validación rigurosa de credenciales de GitHub CLI antes de avanzar
                if ! validate_github_auth; then continue; fi

                local default_repo_name=$(basename "$PWD")
                local repo_name=$(gum input --value "$default_repo_name" --placeholder "Nombre del repositorio en GitHub")
                if [ -z "$repo_name" ]; then continue; fi

                local visibilidad=$(gum choose "Público" "Privado")
                local flag_vis="--public"
                [ "$visibilidad" == "Privado" ] && flag_vis="--private"

                gum style --foreground 39 "⚡ Conectando y desplegando en los servidores de GitHub..."
                
                gum spin --spinner monkey --title "Enlazando flujos remotos upstream con GitHub..." -- \
                    gh repo create "$repo_name" "$flag_vis" --source=. --remote=origin --push
                
                if [ $? -eq 0 ]; then
                    echo "────────────────────────────────────────────────────────────"
                    gum style --foreground 82 --bold "🎉 ¡PROYECTO PUBLICADO EN GITHUB EXITOSAMENTE!"
                else
                    gum style --foreground 196 "❌ Ocurrió un problema de red, permisos o el repositorio ya existe."
                fi
                read -n 1 -s -r -p "Presiona cualquier tecla para continuar..."
                ;;

            *"3. Sincronizar Rama"*)
                if ! validate_git_repo; then return; fi
                if ! validate_github_auth; then continue; fi
                local current_branch=$(git branch --show-current)
                
                gum spin --spinner aesthetic --title "Sincronizando flujos con origin/$current_branch..." bash -c "
                    git pull origin '$current_branch' 2>>'$LOG_FILE' || true
                    git push origin '$current_branch' >>'$LOG_FILE' 2>&1
                "
                gum style --foreground 82 "✔ Datos actualizados en el servidor remoto."
                sleep 1.5
                ;;

            *"4. Crear una Pull Request"*)
                if ! validate_git_repo; then return; fi
                if ! validate_github_auth; then continue; fi
                gum style --foreground 39 "Abriendo navegador web para estructurar la PR..."
                gh pr create --web
                sleep 1
                ;;
            *) break ;;
        esac
    done
}

modulo_guardar() {
    if ! validate_git_repo; then return; fi
    clear
    
    gum style --foreground 76 --bold "💾 CONTROL DE CAMBIOS INTERNO (SMART COMMIT)"
    echo "────────────────────────────────────────────────────────────"
    
    local status_output=$(git status -s)
    if [ -z "$status_output" ]; then
        gum style --foreground 214 "ℹ No hay cambios detectados en el repositorio de trabajo."
        sleep 2
        return
    fi

    gum style --foreground 99 --bold "📊 Resumen de cambios estructurado:"
    
    local nuevos=$(echo "$status_output" | grep '^??' | awk '{print "  ✨ " $2}')
    if [ -n "$nuevos" ]; then
        gum style --foreground 46 --bold "🆕 Archivos Nuevos / Sin Rastrear:"
        echo "$nuevos"; echo ""
    fi

    local modificados=$(echo "$status_output" | grep -E '^[[:space:]]?M' | awk '{print "  📝 " $2}')
    if [ -n "$modificados" ]; then
        gum style --foreground 39 --bold "✏️ Archivos Modificados:"
        echo "$modificados"; echo ""
    fi

    local eliminados=$(echo "$status_output" | grep -E '^[[:space:]]?D' | awk '{print "  ❌ " $2}')
    if [ -n "$eliminados" ]; then
        gum style --foreground 196 --bold "🗑️ Archivos Eliminados:"
        echo "$eliminados"; echo ""
    fi

    echo "────────────────────────────────────────────────────────────"

    local commit_msg=$(gum input --placeholder "Escribe el mensaje de tu commit...")
    if [ -z "$commit_msg" ]; then
        gum style --foreground 196 "❌ Operación cancelada: No se permiten mensajes vacíos."
        sleep 1.5
        return
    fi

    git add -A
    git commit -m "$commit_msg"
    gum style --foreground 82 --bold "✔ Cambios confirmados localmente."
    echo ""

    if gum confirm "¿Deseas empujar (Push) estos cambios inmediatamente a tu servidor remoto GitHub?"; then
        if ! validate_github_auth; then return; fi
        local current_branch=$(git branch --show-current)
        gum spin --spinner dot --title "Subiendo tus commits a origin/$current_branch..." -- git push origin "$current_branch"
        gum style --foreground 82 "✔ ¡Repositorio remoto sincronizado con éxito!"
    fi
    sleep 2
}