#!/bin/bash

set -euo pipefail

kubeconfig_dir="${HOME}/.kube"

usage() {
  cat <<'EOF' >&2
Usage:
  rancher_fetch_kubeconfigs.sh <command>

Commands:
  fetch-kubeconfigs  Retrieve kubeconfigs for every Rancher cluster into ~/.kube/.
  set-env            List ~/.kube/ YAML files and emit a KUBECONFIG export.
EOF
  exit 1
}

emit_env() {
  local -a files

  shopt -s nullglob
  files=("${kubeconfig_dir}"/*.yaml "${kubeconfig_dir}"/*.yml)
  shopt -u nullglob

  if [[ ${#files[@]} -eq 0 ]]; then
    echo "No kubeconfig files found in ${kubeconfig_dir}" >&2
    exit 3
  fi

  echo "Discovered kubeconfig files:" >&2
  for file in "${files[@]}"; do
    echo "  ${file}" >&2
  done

  local joined
  joined=$(IFS=:; printf '%s' "${files[*]}")
  printf 'export KUBECONFIG="%s"\n' "${joined}"
}

fetch_kubeconfigs() {
  if ! which rancher > /dev/null; then
    echo "Rancher CLI not installed, exiting..."
    exit 1
  fi

  if ! rancher cluster > /dev/null 2>&1; then
    echo "Could not retrieve cluster list, authenticate first? exiting..."
    exit 2
  fi

  # shellcheck disable=SC2016
  rancher cluster list \
    | sed 's/*/ /' \
    | awk 'NR>1 {print $3}' \
    | xargs -P 5 -I {} sh -c 'echo "Fetching ${1}..."; rancher cluster kubeconfig ${1} > ~/.kube/${1}.yaml' _ {}
}

if [[ $# -ne 1 ]]; then
  usage
fi

case "${1}" in
  fetch-kubeconfigs)
    fetch_kubeconfigs
    ;;
  set-env)
    emit_env
    ;;
  *)
    usage
    ;;
esac
