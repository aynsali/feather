"""Your first Python program 🌱

Run it from the Code terminal with:
    python3 hello.py

Then change the words, run it again, and make it yours.
"""

print("Hello, coder!")
print("This computer will do exactly what you tell it to.")
print()

try:
    name = input("What is your name? ")
except EOFError:
    name = "friend"

if name.strip() == "":
    name = "friend"

print(f"Nice to meet you, {name}!")
print()
print("Things to try:")
print("  1. Change the greeting above to your own words.")
print("  2. Add a new print() line that tells a joke.")
print("  3. Ask for a favourite colour and print it back.")

# --- A tiny bit of maths (computers are very good at this) ---
print()
print("Counting with a loop:")
for number in range(1, 6):
    print(f"  {number} squared is {number * number}")
