balance = 10000

while True:
    print("\n1. Check Balance")
    print("2. Deposit Money")
    print("3. Withdraw Money")
    print("4. Exit")

    choice = int(input("Enter your choice: "))

    if choice == 1:
        print("Current Balance =", balance)

    elif choice == 2:
        amount = int(input("Enter deposit amount: "))
        balance += amount
        print("Deposit Successful!")

    elif choice == 3:
        amount = int(input("Enter withdrawal amount: "))
        
        if amount <= balance:
            balance -= amount
            print("Withdrawal Successful!")
        else:
            print("Insufficient Balance!")

    elif choice == 4:
        print("Thank you for using ATM")
        break

    else:
        print("Invalid Choice!")
