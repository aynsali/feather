"""Turtle drawing 🐢 — draw a flower with loops.

⚠️ Display note (honest): turtle opens a window, and the Feather Code
sandbox deliberately has NO window/display access (that is what protects
the app allowlist). So inside the sandbox this prints a friendly message
instead of drawing. A parent can run it in a supervised display session,
or just read the code and predict the picture — that is real learning too.
The drawing maths itself is plain Python and runs anywhere.

Run:  python3 turtle_drawing.py
Try:  change PETALS, or the colours list.
"""

PETALS = 12
COLOURS = ["red", "orange", "gold", "green", "blue", "purple"]


def petal_plan(petals: int = PETALS) -> list[tuple[str, int]]:
    """The plan, without drawing: (colour, turn-degrees) for each petal."""
    return [(COLOURS[i % len(COLOURS)], 360 // petals) for i in range(petals)]


def draw() -> None:
    import turtle  # only imported when we really draw

    pen = turtle.Turtle()
    pen.speed(0)
    for colour, turn in petal_plan():
        pen.color(colour)
        for _ in range(2):          # one petal = two arcs
            pen.circle(60, 60)
            pen.left(120)
        pen.left(turn)
    turtle.done()


if __name__ == "__main__":
    try:
        draw()
    except Exception as error:  # no display inside the sandbox, etc.
        print("🐢 The turtle needs a window, and the Code sandbox has none")
        print("   (that is the safety fence, not a bug).")
        print(f"   Details: {error}")
        print("   The plan it would draw:")
        for colour, turn in petal_plan():
            print(f"     - {colour} petal, then turn {turn} degrees")
