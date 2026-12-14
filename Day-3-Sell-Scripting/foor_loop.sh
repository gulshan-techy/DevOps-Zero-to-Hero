#!/bin/bash

total=0
product=1

for i in {1..5}
do
    read -p "Enter a number: " num

    total=$((total + num))
    product=$((product * num))
done

average=$((total / 5))

echo "Sum = $total"
echo "Average = $average"
echo "Product = $product"
