#! /bin/bash

# validate the new docker-compose.yml
# backup the current docker-compose 
# replace current compose with the new compose
# docker compose pull
# docker compose up -d
# health check for both db and app
# rollback.sh (if deployment failed)

set -euo pipefail 

source "$(dirname "$0")/scripts/common.sh"

Has_Previous_Compose=false



replace_old_compose(){

    echo "[INFO] - Replacing the old compose with the new compose in '$RUNTIME_DIR'"
    
    cp "$CANDIDATE_COMPOSE" "${RUNTIME_COMPOSE}"
    
    echo "[INFO] - Old compose replaced."

}

handle_deployment_failure() {

    local reason="$1"
    echo "[ERROR] - Deployment failed: ${reason}"

    if [[ -f "$RUNTIME_COMPOSE" ]]; then
    docker compose -f "${RUNTIME_COMPOSE}" logs --tail=100 || true
    fi

    if [ "${Has_Previous_Compose}" == true ]; then

        echo "[INFO] - Attempting to restore the previous conpose configuration"

        if "$ROLLBACK"; then 
            echo "[SUCCESS] - Rollback completed successfully."
        else 
            echo "[ERROR] - Rollback failed, manual investigation is required."
        fi

    else

        echo "[WARNING] - This is was the first deployment on this container."
        echo "[WARNING] - No previous compose configuration is available for rollback."

    fi

    return 1

}

main () {

    #Initialize directories required for deployment.
    mkdir -p ${RUNTIME_DIR}

    "$VALIDATE_COMPOSE"

    #Determine whether this is a first deployment or an upgrade.
    if [ -f "${RUNTIME_COMPOSE}" ]; then
        Has_Previous_Compose = true
        echo "[INFO] Existing runtime compose file found."
        echo "[INFO] Backing up the previous configuration"
        "$BACKUP_COMPOSE" 
    else
        echo "[INFO] No previous runtime compose file found."
        echo "[INFO] Skipping compose backup for first deployment."
    fi

    echo "[INFO] - Pulling latest image."

    if ! docker compose -f "${RUNTIME_COMPOSE}" pull; then
        handle_deployment_failure "Failed to pull image."
        return 1
    fi 

    replace_old_compose

    echo "[INFO] - Starting Deployment."

    if ! docker compose -f "${RUNTIME_COMPOSE}" up -d; then
        handle_deployment_failure "Failed to start compose services."
        return 1
    fi

    echo "[INFO] - Starting health check."

    if "$HEALTH_CHECK"; then

        echo "Deployment successfully completed."

    else 

        handle_deployment_failure "Health Check failed."
        exit 1

    fi

}

main 