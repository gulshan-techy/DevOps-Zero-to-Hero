total = 0
product = 1

for i in range(5):
    num = int(input("Enter a number: "))
    
    total += num
    product *= num

average = total / 5

print("\nSum =", total)
print("Average =", average)
print("Product =", product)
