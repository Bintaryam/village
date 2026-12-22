# Where the Tide Rests

A top-down pixel-art exploration prototype set in a fictional traditional Emirati coastal village. Walk the shoreline, follow narrow sikkas, and explore walled courtyards and furnished rooms.

## Play

- **Phone** · Open the private Codex preview when available, or open the GitHub Pages link from a published Actions run. Hold and drag the on-screen control to walk. Landscape gives the roomiest view.
- **Desktop** · Walk with WASD or the arrow keys.
- Walk through an open wooden threshold to change places. Walk back through it to return.

## GitHub Pages setup

The workflow builds pull requests, pushes to `main`, and manual runs. It stores the Web build in the run's **Artifacts** section. After approval to publish, use GitHub in your phone browser to enable Pages:

1. Open the repository and go to **Settings → Pages**. If the browser hides Settings, use its **Desktop site** menu option.
2. Under **Build and deployment → Source**, select **GitHub Actions**.
3. Go to **Settings → Secrets and variables → Actions → Variables → New repository variable**. Set `PUBLISH_PAGES` to `true`.
4. Once the approved code is on `main`, go to **Actions → Validate and build → Run workflow** and select `main`. Open the **github-pages** deployment link after the run succeeds.

Publishing depends on GitHub Pages availability for the repository and current plan. Keep the repository's existing visibility.

## Development

Open `project.godot` with **Godot 4.5.1-stable**. Run the main scene from the editor or run `godot --path .`. Install the matching official export templates and run `tools/export_web.sh` to build into `build/web/`. Serve the output over HTTP. The export uses Compatibility and a single thread and can be hosted under a repository subdirectory.

The workflow runs `tests/validate_content.py`, the Godot smoke suite in `tests/smoke.gd`, and `tests/browser_smoke.cjs` against the exported files. See [PROGRESS.md](PROGRESS.md) for the milestone's playtest results.

| File | Use |
| --- | --- |
| [GAME_DESIGN.md](GAME_DESIGN.md) | Milestone and exploration design |
| [ART_DIRECTION.md](ART_DIRECTION.md) | Materials, scale, and architectural standard |
| [Architecture](docs/architecture.md) | Zone data, art anchors, and doorway contracts |
| [ASSET_PROVENANCE.md](ASSET_PROVENANCE.md) | Artwork origins and regeneration |
| [PROGRESS.md](PROGRESS.md) | Verified behavior and remaining playtest conditions |

Built with Godot Engine, distributed under the MIT license. [Godot license and third-party notices](https://godotengine.org/license/)
