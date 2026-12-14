#!/bin/bash

balance=10000

while true
do
    echo
    echo "1. Check Balance"
    echo "2. Deposit Money"
    echo "3. Withdraw Money"
    echo "4. Exit"

    read -p "Enter your choice: " choice

    if [ "$choice" -eq 1 ]; then
        echo "Current Balance = $balance"

    elif [ "$choice" -eq 2 ]; then
        read -p "Enter deposit amount: " amount
        balance=$((balance + amount))
        echo "Deposit Successful!"

    elif [ "$choice" -eq 3 ]; then
        read -p "Enter withdrawal amount: " amount

        if [ "$amount" -le "$balance" ]; then
            balance=$((balance - amount))
            echo "Withdrawal Successful!"
        else
            echo "Insufficient Balance!"
        fi

    elif [ "$choice" -eq 4 ]; then
        echo "Thank you for using ATM"
        break

    else
        echo "Invalid Choice!"
    fi
done
