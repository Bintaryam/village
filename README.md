# The Red Island

You wake on an empty island. At night you sleep.

No words, no map, no one to tell you anything.

![The title](docs/screenshots/title.png)

![A village, a long way under](docs/screenshots/sea.png)

![A white place](docs/screenshots/white.png)

![Noon](docs/screenshots/noon.png)

![A boat, and somebody asking](docs/screenshots/dhow.png)

## Play

| | Phone | Keyboard | Controller |
| --- | --- | --- | --- |
| Walk | Pad, lower left | WASD or arrows | Left stick |
| Use, or sit down | Round button, lower right | E or Space | A |
| Change what you carry | The square, upper left | J | Y |
| Menu by day, wake in a dream | Upper right | Escape | Start |

Landscape and headphones are best. It saves by itself.

## Build

Use **Godot 4.5.1-stable** with its export templates.

```bash
godot --path .
```

```bash
tools/export_web.sh
```

The second writes `build/web/`. Development builds have a test menu (F1; on the Web at an address ending in `?test`). `RED_ISLAND_PRODUCTION=1 tools/export_web.sh` removes it. `tools/export_stores.sh` builds desktop, Android and an Xcode project: see the [release checklist](store/RELEASE_CHECKLIST.md).

## Publish

Pull requests build and test. The game is published to GitHub Pages only from `main`, and only when the repository variable `PUBLISH_PAGES` is `true`.

## Documents

Start with the [project index](docs/PROJECT_INDEX.md). [The design](docs/DESIGN.md) spoils everything.

Built with Godot Engine under the MIT license ([notices](https://godotengine.org/license/)). Typeface made from Handjet, SIL Open Font License.
