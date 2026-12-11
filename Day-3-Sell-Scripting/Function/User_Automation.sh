#!/bin/bash

create_user() {
    read -p "Enter username: " username

    if getent passwd "$username" > /dev/null; then
        echo "❌ User '$username' already exists."
        exit 1
    fi

    sudo useradd -m "$username"

    if [ $? -eq 0 ]; then
        echo "✅ User '$username' created successfully."
    else
        echo "❌ Failed to create user."
        exit 1
    fi
}

set_password() {
    echo "Set password for $username"
    sudo passwd "$username"
}

verify_user() {
    echo
    echo "===== USER VERIFICATION ====="

    if getent passwd "$username" > /dev/null; then
        echo "✅ User verified successfully."
        getent passwd "$username"
        id "$username"
    else
        echo "❌ User verification failed."
    fi
}

# Call the Functions
create_user
set_password
verify_user
