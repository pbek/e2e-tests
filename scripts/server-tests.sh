#!/bin/bash

# test mail server
# https://github.com/jetmore/swaks/blob/v20201014.0/doc/base.pod
max_attempts=3
for ((attempt = 1; attempt <= max_attempts; attempt++)); do
    status=0
    swaks --server=mail.bekerle.com --helo bekerle.com --quit-after EHLO || status=$?

    # Swaks exits with status 2 when it cannot connect to the server.
    if ((status != 2 || attempt == max_attempts)); then
        exit "$status"
    fi

    echo "SMTP connection failed (attempt $attempt/$max_attempts); retrying in 10 seconds." >&2
    sleep 10
done
