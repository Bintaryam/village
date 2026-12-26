# The Red Island

A short story game set in a fictional Emirati pearling village. Fourteen men went out. One came back. At night somebody calls from the water, and everyone on this coast knows you must never answer.

Four days, four endings, and probably an hour to an hour and a half for a first route (an estimate from the word count, not timed with players). English only for now.

![The title](docs/screenshots/title.png)

![Our village, a long way under the dock](docs/screenshots/dream.png)

![The whole village on one net](docs/screenshots/net.png)

![Two pages held against each other](docs/screenshots/notebook.png)

![Diving on a rope, one breath long](docs/screenshots/dive.png)

## Play

| | Phone | Desktop |
| --- | --- | --- |
| Walk, swim | Pad, lower left | WASD or arrows |
| Talk, use, tug | Round button, lower right | E or Space |
| Continue, choose | Tap | E or Space, arrows |
| Notebook | Notebook | J |
| Hold two pages together | Touch one, then the other | Arrows, E or Space |
| Menu | Menu | Escape |

Landscape and headphones are best. The game saves by itself between scenes. On the Web the save lives in the browser, so private windows and cleared site data lose it. Text speed, four sound levels and guidance are in Settings.

The village and events are invented. Umm Al Duwais, Bu Darya and the noon donkey belong to the people of this coast. What they do in this story is made up.

## Build

Use **Godot 4.5.1-stable** with its export templates.

```bash
godot --path .
```

```bash
tools/export_web.sh
```

The second writes a single-threaded build to `build/web/` that runs from any folder of a web server. Development builds offer test chapters at an address ending in `?test`. `RED_ISLAND_PRODUCTION=1 tools/export_web.sh` removes them. Presets for Linux and Windows are included and always leave them out.

## Publish

Pull requests build and test. The game is published to GitHub Pages only from `main`, and only when the repository variable `PUBLISH_PAGES` is `true` and **Settings → Pages → Source** is **GitHub Actions**. Every run also keeps the playable build under **Artifacts**.

## Documents

Start with the [project index](docs/PROJECT_INDEX.md). [The story](docs/STORY.md) spoils everything.

Built with Godot Engine under the MIT license ([notices](https://godotengine.org/license/)). Typeface made from Handjet, SIL Open Font License.
