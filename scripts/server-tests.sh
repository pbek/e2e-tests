#!/bin/bash

# Test both mail servers.
# https://github.com/jetmore/swaks/blob/v20201014.0/doc/base.pod
check_smtp() {
  local server=$1
  local max_attempts=10
  local retry_delay=60
  local attempt status

  echo "Checking SMTP on $server"
  for ((attempt = 1; attempt <= max_attempts; attempt++)); do
    status=0
    swaks --server="$server" --helo bekerle.com --quit-after EHLO || status=$?

    # Swaks exits with status 2 when it cannot connect to the server.
    if ((status != 2 || attempt == max_attempts)); then
      return "$status"
    fi

    echo "SMTP connection to $server failed (attempt $attempt/$max_attempts); retrying in $retry_delay seconds." >&2
    sleep "$retry_delay"
  done
}

check_pids=()
for server in mail.bekerle.com mx2.bekerle.com; do
  check_smtp "$server" &
  check_pids+=("$!")
done

status=0
for pid in "${check_pids[@]}"; do
  wait "$pid" || status=$?
done
exit "$status"
