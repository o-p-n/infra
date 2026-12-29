#! /usr/bin/env bash

ssh-keyscan localhost | grep -v '#' > ~/.ssh/known_hosts

CMD="$1"
shift

case "${CMD}" in
  "cluster")
    # Run the environment's stages in order (upgrade, then main), each
    # playbook in its own ansible-playbook run; a failing stage aborts
    # the remaining stages. Stages without a playbook file are skipped.
    ENVIRONMENT="$1"
    shift
    case "${ENVIRONMENT}" in
      "local"|"public") ;;
      *)
        echo "usage: cluster <local|public> [ansible-playbook args]" >&2
        exit 1
        ;;
    esac
    STAGE_PLAYBOOKS=()
    for STAGE in upgrade main; do
      PLAYBOOK="playbooks/${ENVIRONMENT}-${STAGE}.yaml"
      if [[ -f "${PLAYBOOK}" ]]; then
        STAGE_PLAYBOOKS+=("${PLAYBOOK}")
      else
        echo "cluster: skipping ${ENVIRONMENT}-${STAGE} (no ${PLAYBOOK})"
      fi
    done
    if [[ ${#STAGE_PLAYBOOKS[@]} -eq 0 ]]; then
      echo "cluster: no playbooks found for environment '${ENVIRONMENT}'" >&2
      exit 1
    fi
    for PLAYBOOK in "${STAGE_PLAYBOOKS[@]}"; do
      echo "cluster: running ${PLAYBOOK}"
      ansible-playbook "${PLAYBOOK}" "$@" || exit $?
    done
    ;;
  "playbook")
    PLAYBOOK="$1"
    shift
    case "${PLAYBOOK}" in
      "local-main"|"public-main"|"public-upgrade")
        ansible-playbook playbooks/${PLAYBOOK}.yaml "$@"
        ;;
      *)
        ansible-playbook ${PLAYBOOK} "$@"
        ;;
    esac
    ;;
  "run")
    ansible "$@"
    ;;
  "shell")
    exec /bin/bash "$@"
    ;;
esac
