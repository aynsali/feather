"""Bouncing ball 🏀 — a first pygame-ce game loop.

Feasibility, honestly: the laptop (HD 620 graphics, 4 GB RAM) can run
this easily — pygame-ce is a light SDL2 library and one ball at 60 fps
is almost no work. The limit is the Feather sandbox, which has no
display/window access on purpose. So:
  * `python3 bouncing_ball.py --check`  runs the physics headless
    (no window) and proves the code works — safe inside the sandbox,
    if a parent has preinstalled pygame-ce.
  * `python3 bouncing_ball.py`          opens the real window and needs
    a parent-approved display session outside the sandbox fence.
pygame-ce is parent-preinstalled only (no pip inside the sandbox);
import name is still `pygame`. See ../README.md.
"""
import sys

WIDTH, HEIGHT, RADIUS = 640, 480, 24


class Ball:
    """Pure physics, no pygame — so it can be tested anywhere."""

    def __init__(self) -> None:
        self.x, self.y = WIDTH / 2, HEIGHT / 2
        self.vx, self.vy = 4.0, 3.0

    def step(self) -> None:
        self.x += self.vx
        self.y += self.vy
        if self.x < RADIUS or self.x > WIDTH - RADIUS:
            self.vx = -self.vx
            self.x = max(RADIUS, min(WIDTH - RADIUS, self.x))
        if self.y < RADIUS or self.y > HEIGHT - RADIUS:
            self.vy = -self.vy
            self.y = max(RADIUS, min(HEIGHT - RADIUS, self.y))


def check() -> None:
    ball = Ball()
    for _ in range(600):  # 10 seconds at 60 fps
        ball.step()
        assert RADIUS <= ball.x <= WIDTH - RADIUS
        assert RADIUS <= ball.y <= HEIGHT - RADIUS
    print("✅ Ball physics OK: 600 steps, always inside the walls.")
    try:
        import pygame
        print(f"✅ pygame-ce found (version {pygame.version.ver}).")
    except ImportError:
        print("ℹ️  pygame-ce is not installed yet — ask a parent (see README).")


def play() -> None:
    import pygame  # parent-preinstalled; never pip-installed in sandbox

    pygame.init()
    screen = pygame.display.set_mode((WIDTH, HEIGHT))
    pygame.display.set_caption("Bouncing Ball — Feather")
    clock = pygame.time.Clock()
    ball = Ball()
    running = True
    while running:
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False
        ball.step()
        screen.fill((18, 24, 38))
        pygame.draw.circle(screen, (255, 190, 60), (ball.x, ball.y), RADIUS)
        pygame.display.flip()
        clock.tick(60)
    pygame.quit()


if __name__ == "__main__":
    if "--check" in sys.argv:
        check()
    else:
        play()
