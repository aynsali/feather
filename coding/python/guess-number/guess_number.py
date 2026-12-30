"""Guess the number 🎲 — the computer picks 1..20, you guess.

Run:  python3 guess_number.py
Try:  change MAX_NUMBER, or add "very close!" when within 2.
"""
import random

MAX_NUMBER = 20


def play() -> None:
    secret = random.randint(1, MAX_NUMBER)
    tries = 0
    print(f"I picked a number between 1 and {MAX_NUMBER}. Can you guess it?")
    while True:
        try:
            guess = int(input("Your guess: "))
        except ValueError:
            print("That is not a number — try again.")
            continue
        except EOFError:
            print(f"\nThe number was {secret}. Bye!")
            return
        tries += 1
        if guess < secret:
            print("Too small! ⬆️")
        elif guess > secret:
            print("Too big! ⬇️")
        else:
            print(f"🎉 Correct! You needed {tries} tries.")
            return


if __name__ == "__main__":
    play()
