# AGENTS.md

## Cursor Cloud specific instructions

### What this is
`Mvibe — Poyga` is a single-product, real-time multiplayer racing game written in **pure PHP + SQLite** (UI/text is in Uzbek). There is **no package manager, no Composer, no Node.js, and no build step**. See `README.md` for the gameplay/architecture overview.

### Runtime
- Requires **PHP CLI with the `pdo_sqlite` extension** (the update script installs `php-cli` + `php-sqlite3`). PHP is the only runtime dependency.
- The SQLite database is auto-created at `data/poyga.sqlite` (WAL mode) on the first request by `lib/db.php`. The `data/` dir is gitignored and must be writable by the web process — no migrations or seeding needed.

### Run the dev server
From the repo root: `php -S 0.0.0.0:8080 -t .` then open `http://localhost:8080`. The lobby is `index.php`, the race UI is `game.php`, and the JSON API is `api.php` (actions: `create`, `join`, `state`, `ready`, `move`, `restart`, `leave`).

### Lint / test / build
- **Lint:** `php -l <file>` (e.g. `php -l api.php`). There is no linter config beyond the PHP parser.
- **Tests:** there is **no automated test suite** in this repo.
- **Build:** none — it is interpreted PHP served directly.

### Non-obvious gotchas
- **Real-time is HTTP short-polling, NOT WebSockets.** `assets/game.js` polls `api.php?action=state` ~every 700ms; moves POST immediately. There is no `ws`/socket layer — do not look for one.
- **Solo testing is allowed:** `MIN_PLAYERS_TO_START = 1` in `api.php`, so one player can ready up and finish a race alone.
- **Movement requires ALTERNATING keys:** the server only advances a player when the `move` key differs from the previous one (`L` then `R` then `L` ...); repeating the same key is a no-op. Reaching the finish needs `TRACK_LENGTH = 100` advances (200 alternating presses).
- **`game.php` needs a session in `localStorage`** (`poyga_token`, `poyga_player_id`, `poyga_room`) or it redirects to `index.php`. You can bootstrap a session directly via `game.php?room=CODE&t=TOKEN&pid=ID` (params from a `create`/`join` API response).
- **Driving/observing the game via the browser in the Cloud VNC is flaky:** the desktop frame only refreshes on interaction and background-tab JS timers throttle, so the smooth countdown/race animation is hard to capture on video. Prefer **driving and verifying game flow through the `api.php` endpoints with `curl`** (create → join → ready → wait out the 3s countdown → repeated alternating `move` calls → `state`), and inspect `data/poyga.sqlite` directly with `sqlite3` if needed.
