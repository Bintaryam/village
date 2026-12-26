# The Red Island

A short story game set in a fictional Emirati pearling village. Fourteen men went out. One came back. At night somebody calls from the water, and everyone on this coast knows you must never answer.

Four days, four endings, and a village under the water to walk in while you sleep. Probably an hour and a half for a first route and two to three hours for everything (an estimate, not timed with players). English only for now.

![The title](docs/screenshots/title.png)

![Our village, a long way under the dock](docs/screenshots/dream.png)

![The whole village on one net](docs/screenshots/net.png)

![Two pages held against each other](docs/screenshots/notebook.png)

![Diving on a rope, one breath long](docs/screenshots/dive.png)

## Play

| | Phone | Keyboard | Controller |
| --- | --- | --- | --- |
| Walk, swim | Pad, lower left | WASD or arrows | Left stick |
| Talk, use, tug | Round button, lower right | E or Space | A |
| Continue, choose | Tap | E or Space, arrows | A, D-pad |
| Notebook, or change shape in a dream | Notebook | J | Y |
| Hold two pages together | Touch one, then the other | Arrows, E or Space | D-pad, A |
| Menu, or wake from a dream | Menu | Escape | Start |

Landscape and headphones are best. The game saves by itself between scenes. On the Web the save lives in the browser, so private windows and cleared site data lose it. Large print, text speed, four sound levels and guidance are in Settings, with window size on a computer.

The village and events are invented. Umm Al Duwais, Bu Darya and the noon donkey belong to the people of this coast. What they do in this story is made up.

## Build

Use **Godot 4.5.1-stable** with its export templates.

```bash
godot --path .
```

```bash
tools/export_web.sh
```

The second writes a single-threaded build to `build/web/` that runs from any folder of a web server. Development builds offer test chapters at an address ending in `?test`. `RED_ISLAND_PRODUCTION=1 tools/export_web.sh` removes them. `tools/export_stores.sh` builds Windows, Linux, macOS, a demo and an Xcode project, which always leave them out. See the [release checklist](store/RELEASE_CHECKLIST.md).

## Publish

Pull requests build and test. The game is published to GitHub Pages only from `main`, and only when the repository variable `PUBLISH_PAGES` is `true` and **Settings → Pages → Source** is **GitHub Actions**. Every run also keeps the playable build under **Artifacts**.

## Documents

Start with the [project index](docs/PROJECT_INDEX.md). [The story](docs/STORY.md) spoils everything.

Built with Godot Engine under the MIT license ([notices](https://godotengine.org/license/)). Typefaces made from Handjet and Jersey 20, SIL Open Font License.
