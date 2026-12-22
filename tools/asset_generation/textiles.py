"""Hand-patterned floor textiles drawn at the world's native pixel scale."""

from pixels import box, line, polygon

PALETTES = {
    "majlis": ("#975d4c", "#a36752", "#633f36", "#d0a173", "#edca95"),
    "reed": ("#b39b6c", "#c1a578", "#8a7250", "#cfb58a", "#d8bc91"),
    "sleep": ("#9c9271", "#a79c79", "#6d654d", "#c7b48a", "#dfc49b"),
}


def mat(draw, x, y, width, height, style="reed"):
    """Place a flat rectangular textile, including a one-pixel cast edge."""
    base, grain, dark, border, thread = PALETTES[style]
    right = x + width - 1
    bottom = y + height - 1
    box(draw, (x + 1, y + 1, width, height), "#ad8b67")
    box(draw, (x, y, width, height), base)
    line(draw, [(x, y), (right - 1, y)], border)
    line(draw, [(x + 1, bottom), (right, bottom)], dark)
    line(draw, [(right, y + 1), (right, bottom)], dark)

    for row in range(y + 2, bottom, 2):
        for col in range(x + 2 + (row - y) % 3, right - 1, 5):
            line(draw, [(col, row), (col + 1, row)], grain)

    if width < 13 or height < 9:
        return

    for inner_x in (x + 2, right - 2):
        line(draw, [(inner_x, y + 1), (inner_x, bottom - 1)], dark)

    if style == "majlis":
        _majlis_pattern(draw, x, y, right, bottom, dark, border, thread)
    else:
        _woven_band(draw, x + 4, y + 2, right - 4, dark, border)
        _woven_band(draw, x + 4, bottom - 3, right - 4, dark, border)

    for col in range(x + 2, right, 3):
        draw.point((col, y - 1), fill=border)
        draw.point((col, bottom + 1), fill=border)


def _woven_band(draw, left, row, right, dark, border):
    line(draw, [(left, row), (right, row)], border)
    for col in range(left, right, 2):
        draw.point((col, row + 1), fill=dark)


def _majlis_pattern(draw, x, y, right, bottom, dark, border, thread):
    _woven_band(draw, x + 4, y + 2, right - 4, dark, thread)
    _woven_band(draw, x + 4, bottom - 3, right - 4, dark, thread)
    if bottom - y < 15 or right - x < 20:
        return

    center_y = (y + bottom) // 2
    count = max(1, (right - x - 4) // 15)
    first_x = (x + right - (count - 1) * 12) // 2
    for index in range(count):
        center_x = first_x + index * 12
        polygon(draw, [
            (center_x, center_y - 4),
            (center_x + 5, center_y),
            (center_x, center_y + 4),
            (center_x - 5, center_y),
        ], dark)
        polygon(draw, [
            (center_x, center_y - 3),
            (center_x + 3, center_y),
            (center_x, center_y + 3),
            (center_x - 3, center_y),
        ], border)
        draw.point((center_x, center_y), fill=thread)
