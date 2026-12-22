# Red Island

An atmospheric Emirati coastal mystery in a fictional traditional village. This milestone contains the empty-village opening, a shoreline gathering and its immediate aftermath.

## Play

- **Phone** · Open the private Codex preview when available, or open the GitHub Pages link from a published Actions run. Hold and drag the on-screen control to walk. Landscape gives the roomiest view.
- **Desktop** · Walk with WASD or the arrow keys. Inspect nearby objects with E or Space.
- **Interaction** · A small diamond appears near meaningful objects. On phones, tap the diamond button at the lower right while using the movement pad.
- **Dialogue** · Tap the dialogue box or press E/Space to continue. Movement pauses until the conversation ends.
- **Notebook** · Tap Notebook or press J. Swipe or use the mouse wheel to read observations in discovery order; tap Close or press J/Escape to return.
- **Menu / Escape** · Resume, Settings and confirmed Restart Game. The game resumes one autosave. M toggles sound. Existing manual files stay on the device.
- **Version** · `v0.0.4` remains at the bottom of the game; development Web builds also show a short commit identifier.
- **Testing builds** · Tap the version stamp five times within three seconds, use F8, or open Menu → Developer tools. Enter a separate test session, choose coherent story checkpoints, change time, travel or reset test state. Choose **Exit testing** to restore your normal session. The TEST stamp identifies the isolated session.
- **Persistence** · Browser site storage holds saves. Private browsing, clearing site data or changing deployment origin can lose access. Earlier journals are imported without deleting the original; historical in-game times remain unrecorded rather than invented.
- Walk through an open wooden threshold to change places. Walk back through it to return.

You begin at home on Day 0 at 07:00. The clock advances while exploring and pauses in menus and dialogue. Sleep at your own mat at night; your mandoos starts empty. Home visits do not count toward the shoreline event. A woven threshold identifies the house. Explore the houses and shoreline; distant voices also have a short visual cue. Landscape and headphones are recommended. The village is fictional; its events do not describe any real heritage site.

## GitHub Pages setup

The workflow builds pull requests, pushes to `main`, and manual runs. It stores the Web build in the run's **Artifacts** section. After approval to publish, use GitHub in your phone browser to enable Pages:

1. Open the repository and go to **Settings → Pages**. If the browser hides Settings, use its **Desktop site** menu option.
2. Under **Build and deployment → Source**, select **GitHub Actions**.
3. Go to **Settings → Secrets and variables → Actions → Variables → New repository variable**. Set `PUBLISH_PAGES` to `true`.
4. Once the approved code is on `main`, go to **Actions → Validate and build → Run workflow** and select `main`. Open the **github-pages** deployment link after the run succeeds.

Publishing depends on GitHub Pages availability for the repository and current plan. Keep the repository's existing visibility.

## Development

Open `project.godot` with **Godot 4.5.1-stable**. Run the main scene from the editor or run `godot --path .`. Install the matching official export templates and run `tools/export_web.sh` to build into `build/web/`. Serve the output over HTTP. The export uses Compatibility and a single thread and can be hosted under a repository subdirectory.

The workflow runs content validation, the movement/door smoke suite, `tests/story.gd`, and desktop/mobile browser checks. `tools/export_story_qa.sh` produces an isolated test-only export for `tests/story_browser.cjs`; only `build/web` is published. See [PROGRESS.md](PROGRESS.md) for the milestone's playtest results.

| File | Use |
| --- | --- |
| [GAME_DESIGN.md](GAME_DESIGN.md) | Milestone and exploration design |
| [ART_DIRECTION.md](ART_DIRECTION.md) | Materials, scale, and architectural standard |
| [Architecture](docs/architecture.md) | Zone data, art anchors, and doorway contracts |
| [ASSET_PROVENANCE.md](ASSET_PROVENANCE.md) | Artwork origins and regeneration |
| [PROGRESS.md](PROGRESS.md) | Verified behavior and remaining playtest conditions |

Built with Godot Engine, distributed under the MIT license. [Godot license and third-party notices](https://godotengine.org/license/)

Production exports can disable every developer entry point with `RED_ISLAND_PRODUCTION=1 tools/export_web.sh`, or turn off the central development setting. The current phone-testing build enables tools. The autosave retains compatibility with the existing save schema. The developer save and audio settings use separate files.

After the gathering, villagers return to the courtyard houses and public spaces. Several optional investigations can be explored independently. See [PROGRESSION.md](PROGRESSION.md) for the developer-facing progression network.
