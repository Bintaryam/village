"""Validate authored zones and the walkable path between doorway landings."""

from collections import deque
from functools import lru_cache
from pathlib import Path
import json
import re
import struct

ROOT = Path(__file__).resolve().parents[1]
ID_PATTERN = re.compile(r"[a-z][a-z0-9_]*")
# The 6 × 5 player collider is anchored at the centre of its bottom edge.
FEET_HALF_WIDTH = 3
FEET_HEIGHT = 5
ZONE_KINDS = {"village", "courtyard", "room"}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def point(value, label):
    require(
        isinstance(value, list) and len(value) == 2 and all(type(n) is int for n in value),
        f"{label} must be an integer point",
    )
    return value


def rect(value, label):
    require(
        isinstance(value, list) and len(value) == 4 and all(type(n) is int for n in value),
        f"{label} must be an integer rectangle",
    )
    require(value[2] > 0 and value[3] > 0, f"{label} must have positive extent")
    return value


@lru_cache(maxsize=None)
def png_size(resource):
    require(resource.startswith("res://assets/"), f"Invalid texture path: {resource}")
    path = ROOT / resource.removeprefix("res://")
    with path.open("rb") as stream:
        header = stream.read(24)
    require(header[:16] == b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR", f"{resource} must be PNG")
    return struct.unpack(">II", header[16:24])


def feet_overlap(rectangle):
    """Integer anchor locations whose feet overlap a rectangle with positive area."""
    x, y, width, height = rectangle
    return (
        x - (FEET_HALF_WIDTH - 1),
        y + 1,
        x + width + FEET_HALF_WIDTH,
        y + height + FEET_HEIGHT,
    )


def paint(mask, width, height, bounds, value):
    left, top, right, bottom = bounds
    left = max(left, 0)
    right = min(right, width)
    if left >= right:
        return
    fill = bytes((value,)) * (right - left)
    for row in range(max(top, 0), min(bottom, height)):
        origin = row * width
        mask[origin + left : origin + right] = fill


def validate_walkability(zone):
    zone_id = zone["id"]
    width, height = zone["size"]
    mask = bytearray(width * height)
    # Block outside the region where the player's entire footprint fits.
    paint(mask, width, height, (0, 0, FEET_HALF_WIDTH, height), 255)
    paint(mask, width, height, (width - FEET_HALF_WIDTH + 1, 0, width, height), 255)
    paint(mask, width, height, (0, 0, width, FEET_HEIGHT), 255)
    for solid in zone["solids"]:
        paint(mask, width, height, feet_overlap(rect(solid, f"{zone_id}.solid")), 255)

    doors = zone["doors"]
    require(len(doors) < 254, f"{zone_id} has too many doors for the walkability check")
    for index, door in enumerate(doors, start=1):
        bounds = feet_overlap(door["rect"])
        left, top, right, bottom = bounds
        row_starts = range(max(top, 0), min(bottom, height))
        for row in row_starts:
            origin = row * width
            for x in range(max(left, 0), min(right, width)):
                location = origin + x
                existing = mask[location]
                require(existing in (0, 255), f"{zone_id} has overlapping doorway triggers")
                if existing == 0:
                    mask[location] = index

    positions = dict(zone["markers"])
    positions.update({f"door {door['id']} landing": door["arrival"] for door in doors})
    require(positions, f"{zone_id} needs an entry point")

    anchors = {}
    for label, entry in positions.items():
        x, y = point(entry, f"{zone_id}.{label}")
        require(0 <= x < width and 0 <= y < height, f"{zone_id}.{label} is outside the map")
        index = y * width + x
        require(mask[index] == 0, f"{zone_id}.{label} at {entry} overlaps a wall or doorway")
        anchors[label] = index

    start = next(iter(anchors.values()))
    frontier = deque([start])
    mask[start] = 254
    reachable_doors = set()
    while frontier:
        index = frontier.popleft()
        # Side boundaries are solid, so these indices never wrap into an adjacent row.
        for neighbour in (index - 1, index + 1, index - width, index + width):
            if not 0 <= neighbour < len(mask):
                continue
            status = mask[neighbour]
            if status == 0:
                mask[neighbour] = 254
                frontier.append(neighbour)
            elif 0 < status < 254:
                # An automatic doorway is a terminal step, not a pass-through tile.
                reachable_doors.add(status)
    for label, index in anchors.items():
        require(mask[index] == 254, f"{zone_id}.{label} is isolated from another entry")
    for index, door in enumerate(doors, start=1):
        require(index in reachable_doors, f"{zone_id}.{door['id']} cannot be reached on foot")


def load_zones():
    zones = {}
    door_lookup = {}
    for file in sorted((ROOT / "data/zones").glob("*.json")):
        zone = json.loads(file.read_text(encoding="utf-8"))
        zone_id = zone["id"]
        require(zone_id == file.stem and ID_PATTERN.fullmatch(zone_id), f"Invalid zone ID in {file}")
        require(zone["kind"] in ZONE_KINDS, f"{zone_id} has an unknown kind")
        width, height = point(zone["size"], f"{zone_id}.size")
        require((width, height) == png_size(zone["ground"]), f"{zone_id} ground does not match zone size")
        if "camera_bounds" in zone:
            rect(zone["camera_bounds"], f"{zone_id}.camera_bounds")
        for prop in zone["props"]:
            point(prop["at"], f"{zone_id}.prop.at")
            if "offset" in prop:
                point(prop["offset"], f"{zone_id}.prop.offset")
            size = png_size(prop["texture"])
            frames = prop.get("frames", [])
            if frames:
                require(prop.get("fps", 2) > 0, f"{zone_id} has an invalid animation speed")
            for frame in frames:
                require(png_size(frame) == size, f"{zone_id} frame {frame} differs in size from its base")
        for door in zone["doors"]:
            door_id = door["id"]
            key = (zone_id, door_id)
            require(ID_PATTERN.fullmatch(door_id), f"{zone_id} has invalid door ID {door_id}")
            require(key not in door_lookup, f"Duplicate door {zone_id}.{door_id}")
            rect(door["rect"], f"{zone_id}.{door_id}.rect")
            point(door["arrival"], f"{zone_id}.{door_id}.arrival")
            door_lookup[key] = (door["target"], door["target_door"])
        zones[zone_id] = zone
    return zones, door_lookup


def validate_story():
    """Every speaker, note and picture the chapters name must exist."""
    story = ROOT / "data/story"
    people = json.loads((story / "people.json").read_text(encoding="utf-8"))
    notes = json.loads((story / "journal.json").read_text(encoding="utf-8"))
    talk = json.loads((story / "small_talk.json").read_text(encoding="utf-8"))
    for person, info in people.items():
        require((ROOT / f"assets/npc/{info['art']}.png").exists(), f"{person} has no walking sprite")
        face = info.get("face") or person
        require(face == "none" or (ROOT / f"assets/portraits/{face}.png").exists(), f"{person} has no portrait")
    scripts = "\n".join(p.read_text(encoding="utf-8") for p in sorted((ROOT / "scripts/story/chapters").glob("*.gd")))
    spoken = set(re.findall(r'"([a-z_]+)(?::[a-z]+)?\|', scripts)) | set(re.findall(r'say\("([a-z_]+)', scripts))
    talked = set()
    for phase in talk.values():
        for entries in phase.values():
            spoken |= {line.split("|")[0].split(":")[0] for lines in entries for line in lines if not line.startswith("@")}
            overheard = {line[1:] for lines in entries for line in lines if line.startswith("@")}
            require(overheard <= set(notes), f"Unknown notes in small talk: {sorted(overheard)}")
            talked |= overheard
    spoken.discard("")
    require(spoken <= set(people), f"Unknown speakers: {sorted(spoken - set(people))}")
    for mood in set(re.findall(r'"([a-z_]+:[a-z]+)["|]', scripts)):
        if mood.split(':')[0] in people:
            require((ROOT / f"assets/portraits/{mood.replace(':', '_')}.png").exists(), f"No portrait for {mood}")
    used = set(re.findall(r'note\("([a-z_]+)"\)', scripts))
    require(used <= set(notes), f"Unknown notes: {sorted(used - set(notes))}")
    links = json.loads((story / "links.json").read_text(encoding="utf-8"))
    for link in links:
        pages = set(link.get("any", []) + link.get("a", []) + link.get("b", [])) | {link["id"]}
        require(pages <= set(notes), f"The link {link['id']} names unknown notes: {sorted(pages - set(notes))}")
    talked |= {link["id"] for link in links}
    require(set(notes) <= used | talked | set(re.findall(r'"([a-z_]+)"', scripts)), "A notebook entry can never be written")
    # Obaid was called something else once. The old name lives on only as an id in saves.
    shown = scripts + "".join((story / f).read_text(encoding="utf-8") for f in ("people.json", "journal.json", "small_talk.json", "links.json"))
    require("Bilal" not in shown, "A retired name is still shown to the player")
    print(f"Validated {len(spoken)} speakers and {len(notes)} notebook entries, {len(links)} of them worked out by the player.")


def main():
    zones, doors = load_zones()
    require(
        "village" in zones and "arrival" in zones["village"]["markers"],
        "Village needs its initial arrival marker",
    )
    require(png_size("res://assets/sprites/player.png") == (64, 96), "Player atlas must be 64 × 96")
    for source, target in doors.items():
        require(doors.get(target) == source, f"Unpaired door {source} → {target}")
    kinds = {kind: sum(zone["kind"] == kind for zone in zones.values()) for kind in ZONE_KINDS}
    require(kinds["courtyard"] >= 6, "The village needs at least six accessible compounds")
    for zone_id, zone in zones.items():
        if zone["kind"] == "courtyard":
            room_count = sum(zones[door["target"]]["kind"] == "room" for door in zone["doors"])
            require(room_count >= 2, f"Compound {zone_id} needs multiple accessible rooms")
        validate_walkability(zone)

    reached = {"village"}
    frontier = deque(reached)
    while frontier:
        for door in zones[frontier.popleft()]["doors"]:
            destination = door["target"]
            if destination not in reached:
                reached.add(destination)
                frontier.append(destination)
    validate_story()
    require(reached == set(zones), f"Unreachable zones: {', '.join(sorted(set(zones) - reached))}")
    print(
        f"Validated {len(zones)} connected zones, {kinds['courtyard']} courtyards, "
        f"{kinds['room']} rooms, and {len(doors)} aligned doorway endpoints."
    )


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError, TypeError, struct.error) as error:
        raise SystemExit(f"Content validation failed: {error}") from error
