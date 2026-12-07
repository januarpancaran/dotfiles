#!/bin/bash

USER_GROUPS=(
    docker
    gamemode
)

add_user_groups() {
  local username="${USER:-$(id -un)}"
  echo "Adding user to groups..."

  for group in "${USER_GROUPS[@]}"; do
    if ! getent group "$group" > /dev/null; then
      echo "Warning: Group $group does not exist. Skipping..."
      continue
    fi

    if groups "$username" | grep -q "\\b${group}\\b"; then
      echo "User $username is already in group $group"
    else
      add_group "$group"
      echo "Added $username to group: $group"
    fi
  done

  echo ""
  echo "Note: Group changes require logout/login to take effect"
}
