#!/usr/bin/env bash

modulo_auxilio() {
    if ! validate_git_repo; then return; fi
    
    while true; do
        clear
        gum style --foreground 196 --border-foreground 196 --border double \
            --align center --width 65 --margin "1" "" "🚨 MÓDULO DE EMERGENCIAS Y RESCATE DE CÓDIGO v3.0 🚨" ""
        
        local SELECTION=$(gum choose \
            "🧹 Limpiar cambios locales (Borrón y cuenta nueva - Hard Reset)" \
            "↩️ Deshacer último commit (Manteniendo tus archivos modificados)" \
            "🛠️ Corregir/Modificar último commit (Ver mensaje anterior y archivos)" \
            "⏪ Revertir commit antiguo publicado (Generar commit inverso seguro)" \
            "🩺 Resucitar commits o ramas borradas (Acceder al Reflog oculto)" \
            "🗑️ Limpieza profunda de archivos basura (Git Clean Inteligente)" \
            "↩️ Volver al Menú Principal")

        case "$SELECTION" in
            *"Limpiar cambios locales"*)
                clear
                gum style --foreground 214 --bold "⚠️ ATENCIÓN: ESTOS ARCHIVOS PERDERÁN SUS CAMBIOS ACTUALES:"
                echo "────────────────────────────────────────────────────────────"
                git status -s
                echo "────────────────────────────────────────────────────────────"
                echo ""
                if gum confirm "¿Estás completamente seguro de destruir estos cambios locales?"; then
                    gum spin --spinner bomb --title "Restableciendo espacio de trabajo..." -- git reset --hard HEAD
                    gum style --foreground 82 "✔ Directorio de trabajo restaurado al estado del último commit de forma limpia."
                    sleep 2
                fi
                ;;
                
            *"Deshacer último commit"*)
                clear
                local last_sha=$(git log -1 --format="%h")
                local last_msg=$(git log -1 --format="%s")
                
                gum style --foreground 214 --bold "⏪ COMMIT LOCAL QUE SE VA A DESHACER:"
                gum style --foreground 99 "• ID del Commit: $last_sha"
                gum style --foreground 99 "• Mensaje actual: \"$last_msg\""
                echo "────────────────────────────────────────────────────────────"
                gum style --foreground 212 "ℹ NOTA: El commit se borrará del historial, pero los archivos"
                echo "      quedarán intactos en tu editor para que puedas corregirlos."
                echo "────────────────────────────────────────────────────────────"
                echo ""
                if gum confirm "¿Deseas deshacer este commit?"; then
                    git reset --soft HEAD~1
                    gum style --foreground 82 "✔ Commit deshecho con éxito. Los archivos volvieron a tu área de preparación."
                    sleep 2
                fi
                ;;

            *"Corregir/Modificar último commit"*)
                clear
                # Obtener metadatos del último commit realizado
                local antiguo_sha=$(git log -1 --format="%h")
                local antiguo_msg=$(git log -1 --format="%s")
                
                gum style --foreground 76 --bold "🛠️ MODIFICAR ÚLTIMO COMMIT O MENSAJE"
                echo "────────────────────────────────────────────────────────────"
                gum style --foreground 244 "📝 COMMIT ACTUAL DETECTADO:"
                echo -e "  • SHA-1  : \033[1;35m$antiguo_sha\033[0m"
                echo -e "  • Mensaje: \033[1;36m\"$antiguo_msg\"\033[0m"
                echo "────────────────────────────────────────────────────────────"
                
                local sub_opcion=$(gum choose \
                    "✍️ Corregir/Cambiar el texto del mensaje" \
                    "📦 Inyectar archivos modificados actuales al mismo commit" \
                    "↩️ Cancelar")
                
                if [[ "$sub_opcion" == *"Texto del mensaje"* ]]; then
                    echo ""
                    gum style --foreground 212 "Escribe el nuevo mensaje (Original: \"$antiguo_msg\"):"
                    # Pre-cargamos el valor del mensaje anterior en el input para facilitar la edición
                    local nuevo_msg=$(gum input --value "$antiguo_msg" --placeholder "Escribe el mensaje corregido")
                    
                    if [ -n "$nuevo_msg" ] && [ "$nuevo_msg" != "$antiguo_msg" ]; then
                        git commit --amend -m "$nuevo_msg"
                        echo "────────────────────────────────────────────────────────────"
                        gum style --foreground 82 "✔ ¡Mensaje actualizado con éxito!"
                        echo -e "📝 De: \"\033[0;31m$antiguo_msg\033[0m\""
                        echo -e "🚀 A : \"\033[0;32m$nuevo_msg\033[0m\""
                    else
                        gum style --foreground 214 "ℹ No se realizaron cambios en el mensaje."
                    fi
                    sleep 3
                    
                elif [[ "$sub_opcion" == *"Inyectar archivos"* ]]; then
                    clear
                    gum style --foreground 39 "📦 Archivos que se van a fusionar dentro del commit anterior ($antiguo_sha):"
                    git status -s
                    echo "────────────────────────────────────────────────────────────"
                    if gum confirm "¿Quieres meter estos archivos en el último commit sin alterar el mensaje?"; then
                        git add -A
                        git commit --amend --no-edit
                        gum style --foreground 82 "✔ El último commit ha absorbido los archivos actuales de forma transparente."
                        sleep 2
                    fi
                fi
                ;;

            *"Revertir commit antiguo"*)
                clear
                gum style --foreground 214 --bold "⏪ REVERSIÓN SEGURA DE COMMITS REMOTOS"
                echo " Navega por los commits. A la derecha verás qué código vas a revertir:"
                echo "────────────────────────────────────────────────────────────"
                
                # FZF dinámico mostrando el Diff exacto del commit seleccionado a la derecha
                local target_commit=$(git log --oneline --color=always | fzf \
                    --ansi \
                    --prompt="Selecciona commit a revertir ❯ " \
                    --height=70% \
                    --border=rounded \
                    --preview-window="right:60%:border-left" \
                    --preview="echo -e '\033[1;31m🚨 CAMBIOS QUE ESTE COMMIT GENERÓ (SE HARÁN AL REVÉS):\033[0m\n'; \
                               git show --color=always --stat {1}")
                               
                if [ -n "$target_commit" ]; then
                    local sha=$(echo "$target_commit" | awk '{print $1}')
                    local msg=$(echo "$target_commit" | cut -d' ' -f2-)
                    clear
                    gum style --foreground 196 --bold "⚠️ SE CREARÁ UN COMMIT INVERSO PARA DESHACER:"
                    gum style --foreground 212 "• Commit objetivo: $sha - $msg"
                    echo "────────────────────────────────────────────────────────────"
                    if gum confirm "¿Ejecutar reversión de seguridad en caliente?"; then
                        git revert --no-edit "$sha"
                        gum style --foreground 82 "✔ Commit revertido con éxito. Cambios anulados en el historial."
                        sleep 2
                    fi
                fi
                ;;

            *"Resucitar commits o ramas"*)
                clear
                gum style --foreground 99 --bold "🩺 ASISTENTE FORENSE DE GIT (REFLOG)"
                echo " Selecciona un punto exacto del pasado. A la derecha verás los commits de esa época:"
                echo "────────────────────────────────────────────────────────────"
                
                # FZF forense: Te muestra un preview del log de ramas partiendo desde ese punto del Reflog
                local reflog_line=$(git reflog --color=always | fzf \
                    --ansi \
                    --prompt="Selecciona punto de restauración ❯ " \
                    --height=70% \
                    --border=rounded \
                    --preview-window="right:55%:border-left" \
                    --preview="echo -e '\033[1;36m🌿 LÍNEA DE TIEMPO EN ESTE PUNTO HASTA EL INICIO:\033[0m\n'; \
                               git log --oneline --graph --color=always {1}")
                               
                if [ -n "$reflog_line" ]; then
                    local target_sha=$(echo "$reflog_line" | awk '{print $1}')
                    clear
                    gum style --foreground 196 --bold "⚠️ ADVERTENCIA DE ALTERACIÓN TEMPORAL:"
                    gum style --foreground 214 "Vas a forzar a tu proyecto a regresar al estado del SHA: $target_sha"
                    echo "────────────────────────────────────────────────────────────"
                    if gum confirm "¿Quieres ejecutar esta restauración de emergencia?"; then
                        git reset --hard "$target_sha"
                        gum style --foreground 82 "🎉 ¡Restauración forense completada! Tu código ha vuelto a la vida."
                        sleep 2
                    fi
                fi
                ;;

            *"Limpieza profunda"*)
                clear
                gum style --foreground 214 --bold "🗑️ REVISIÓN DE ARCHIVOS BASURA EN EL REPOSITORIO"
                echo "────────────────────────────────────────────────────────────"
                
                local basura=$(git clean -nd)
                if [ -z "$basura" ]; then
                    gum style --foreground 82 "✔ El repositorio está perfectamente limpio. No hay basura residual."
                    sleep 2
                else
                    gum style --foreground 196 "Se detectaron los siguientes archivos basura / sin rastrear:"
                    echo "$basura"
                    echo "────────────────────────────────────────────────────────────"
                    if gum confirm "¿Deseas eliminar físicamente todos estos archivos del disco duro?"; then
                        git clean -fd
                        gum style --foreground 82 "✔ Repositorio desinfectado."
                        sleep 2
                    fi
                fi
                ;;

            *) break ;;
        esac
    done
}