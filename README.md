<img width="1680" height="1050" alt="satellite_live" src="https://github.com/user-attachments/assets/4d87a4b7-389b-4a11-b43b-4f4d5f943f3f" />



# HACK-CAMERA X — C2 Operator Console

**v3.0 · successor of HACK-CAMERA 2.1**

HACK-CAMERA X turns the original single-file bash camera-phishing script into a full
operator console: an armed payload server, a live **C2-style GUI**, a **Google Maps**
tactical view with rich hover tooltips, per-target dossiers, event streaming, a
snapshot vault, tunnels, exports and a persistent SQLite database — all in **pure
Python 3 standard library** (no pip installs) with a vanilla-JS front end.

> Use against systems and people you are explicitly authorized to test. You are
> responsible for complying with the law where you operate.

---

## 1. Quick start

Requirements: **Python 3.10+** (Windows, Linux or macOS), any modern browser.
No third-party packages are required.

| How | Command |
|-----|---------|
| Windows (live) | double-click **`run.bat`** |
| Windows (demo)| double-click **`run_demo.bat`** |
| Linux / macOS | `chmod +x start.sh && ./start.sh` |
| Manual | `python hackcamx.py [--demo] [--autostart] [--no-browser] [--console-port 8443] [--port 7777] [--reset]` |

The console opens automatically at **http://127.0.0.1:8443/** (localhost only).
Press **▶ DEPLOY** in the console to arm the payload server (or start with
`--autostart`). The lure link appears in **GENERATED LINK**:

```
LAN     http://<your-lan-ip>:7777/
TUNNEL  https://<random>.trycloudflare.com/     (after a tunnel is started)
```

`run_demo.bat` / `--demo` seeds a synthetic dataset (6 sessions across India and
Europe with GPS locks and snapshots) flagged **DEMO** so every screen can be
exercised without touching any real target. Demo data lives in its own database and
is never mixed with live sessions.

---

## 2. What changed vs. the original HACK-CAMERA 2.1

| Area | Original `hack_camera.sh` | HACK-CAMERA X |
|------|---------------------------|---------------|
| Interface | ANSI TUI, one-time run | Full C2 web GUI (dark tactical theme) |
| Server | `php -S` + PHP templates | Pure Python threaded payload server (no PHP) |
| Geolocation | once per hit, stored in `ips.txt` | Provider chain **ipwho.is → ipinfo.io → ip-api.com**, on-disk cache, automatic retry, live “… ago” status |
| Map | — | **Google Maps** tiles (road / satellite / hybrid / terrain) with an automatic dark-tile treatment for road/terrain (toggleable `DARK` button), optional Google Maps JS API, OSM fallback, animated markers |
| Tooltips | — | **Hover tooltip on every marker**: code, state, location, geo source (IP/GPS), coordinates, IP, ISP, device, screen, last-seen, beacon/snapshot counts |
| Precision | IP city-level only | Optional **device GPS** (`REQUEST DEVICE GPS`) with accuracy in metres, plotted ahead of the IP fix |
| Clients | 1 lure at a time | 4 lure templates, switchable live from the GUI |
| Capture | single snapshot | **Burst capture** (1–40 frames, custom interval), preview overlay, permission-aware |
| Telemetry | — | Beacons, camera granted/denied, page exit, battery, GPU, cores, memory, connection type, client timezone, languages |
| Persistence | `ips.txt` | **SQLite** + snapshot vault on disk |
| Operators | file edits | Engineered operator notes/callsigns, search & filters, event stream, exports, purge |
| Tunnels | manual ngrok | Managed **cloudflared / ngrok** launcher with URL auto-detection, or manual URL override |

---

## 3. The console

```
┌───────────────────────────────┬──────────────────────────────┬────────────────────────┐
│ [01] PAYLOAD CONTROL          │ [04] TACTICAL MAP            │ [06] ACTIVE SESSIONS   │
│      template/port/burst/gps  │      Google Maps + markers   │      search + hover    │
│      tunnel + deploy/teardown │      + hover intel tooltips  │      intel cards       │
├───────────────────────────────┤                              ├────────────────────────┤
│ [02] GENERATED LINK           ├──────────────────────────────┤ [07] EVENT STREAM      │
│      copy / QR / shorten      │ [05] TARGET DOSSIER          │      HITS / CAM filters│
├───────────────────────────────┤      full intel + notes      │                        │
│ [03] OPERATOR (exports)       │      + snapshot vault        │                        │
└───────────────────────────────┴──────────────────────────────┴────────────────────────┘
```

Top bar: **PAYLOAD** armed/offline + port, **TUNNEL** state, **SESSIONS**, **ACTIVE**
(live < 90 s), **SNAPSHOTS**, operator clock, settings.

### 3.1 Tactical map (`[04]`)

* **Google Maps** road / satellite / hybrid / terrain — selected by the `ROAD SAT
  HYBRID TERRAIN` segment control (top-right of the map panel).
* **`DARK`** (default on) applies a dark-tile filter to the light road and terrain
  basemaps so the map matches the console theme; satellite and hybrid imagery stay
  natural. The preference is remembered in the browser.
* Session codes are `VX-###` (base-36 sequence, e.g. `VX-001`, `VX-00A`).
* **Markers** are colour-coded by session state and origin:
  `LIVE` green pulse · `RECENT` cyan · `STALE` grey · `DEMO` dashed violet.
  A crosshair icon means the position came from **device GPS**; a solid dot means
  it came from the **IP geolocation**.
* **Hover a marker** → an intel tooltip card opens directly above it:

  ```
  ┌──────────────────────────────────────────┐
  │ VX-00A  [DEMO]             ● LIVE        │
  ├──────────────────────────────────────────┤
  │ 🇮🇳 Mumbai, Maharashtra [IN]              │
  │ IP      49.36.83.12  Reliance Jio …      │
  │ GEO     19.0760, 72.8777  IP             │
  │ DEVICE  Android 13 · Chrome 121          │
  │ SCREEN  412x915@2.625   Mobile           │
  │ LAST    8s ago · 3 SNAPS · 7 BEACONS     │
  ├──────────────────────────────────────────┤
  │ CLICK TO PIN DOSSIER ▸                   │
  └──────────────────────────────────────────┘
  ```

* **Click a marker** (or a session row) → pins that target in the **TARGET
  DOSSIER** (`[05]`) and highlights it.
* **FIT ALL** zooms to every geolocated session; the map auto-fits on first data.
* Map engines (Settings ⚙):
  * `Google Maps tiles — keyless` (default): Google tile servers rendered through
    Leaflet, no API key, works offline-tolerant with automatic OSM fallback if
    Google is unreachable.
  * `Google Maps JavaScript API`: the official `maps.googleapis.com` engine; paste an
    API key. If the key is missing or rejected the console falls back automatically.
  * `OpenStreetMap`: pure OSM tiles.

### 3.2 Target dossier (`[05]`)

Pinned target, sections: **Network intelligence** (IP, ISP, org, ASN, domain, IP
source), **Geolocation** (coordinates + source, city/region/postal/country/continent,
timezone, live local clock, currency, calling code, geo source + age, device GPS with
± accuracy), **Device fingerprint** (OS, browser, device type, screen, platform, CPU
cores, memory, GPU, battery, touch, connection, language(s), client timezone, UTC
offset), **Session telemetry** (first/last seen, beacons, snapshots, last event, SID,
referer, accept-language), **User agent**, **Operator notes** (callsign + note,
saved to the DB), **Snapshot vault** (thumbnails → lightbox with download).

Dossier buttons: **◎ LOCATE** (fly the map to the target and open its tooltip),
**COPY** (plain-text dossier to clipboard), **PURGE** (two-click confirm; deletes
the session, its events and snapshot files).

### 3.3 Active sessions (`[06]`)

Live-sorted list with state rail, code, DEMO/SELF tag, callsign, LOCATION, device
summary, IP and snapshot count. Filter box searches code, callsign, IP, city, region,
country, ISP, org, ASN, OS, browser, device, note. **Hover a row** → the same intel
tooltip card appears beside the list.

### 3.4 Event stream (`[07]`)

Newest first: `HIT`, `GEO`, `GEOFAIL`, `GPS`, `BEACON`, `SNAP`, `CAM_OK`,
`CAM_DENY`, `CAM_ERR`, `GPS_DENY`, `PAGE`, `SYS`. Filters: **ALL / HITS / CAM**.
New hits, snapshots and geo locks raise toasts; hits play an audio alert (toggle in
settings).

### 3.5 Payload control (`[01]`) and link (`[02]`)

`LURE TEMPLATE` (Online Meeting · Jio Recharge · Live Stream · Festival Wish;
the last two expose `FESTIVAL NAME` / `STREAM TITLE` inputs), `PORT`, `BURST`
(1–40 frames), `INTERVAL s`, `REQUEST DEVICE GPS`, `TUNNEL` (None / Cloudflared /
ngrok) and `PUBLIC URL OVERRIDE`. **▶ DEPLOY** applies config and arms the server;
**■ TEARDOWN** stops server + tunnel; **◎ SELF-TEST** creates a session from the
operator workstation's own public IP so the whole pipeline can be verified.

Link panel: link box, **COPY**, **QR** (QR code modal, scannable from a phone),
**SHORTEN** (is.gd / TinyURL, selectable in settings), **OPEN ↗** (opens the lure in
a new tab — logs a local hit), and the **LAN** / **TUNNEL** URLs. The badge shows the
active source: `TUNNEL`, `MANUAL`, `LAN`, `LOCAL` or `OFFLINE`.

---

## 4. How a session is captured

1. **Target opens the lure** — the payload server serves the selected template with
   the capture engine injected (`window.HCX_CFG = {template, burst, interval, gps}`).
2. **Beacon** — the page immediately `POST`s `/api/beacon` with the screen, language,
   timezone, platform, CPU cores, memory, touch, GPU (best effort via WebGL debug
   renderer), battery (where exposed) and the user agent. Server records a session
   code (`VX-###`, base-36), the peer IP and queues the IP for geolocation.
3. **Geolocation** — background resolver calls ipwho.is → ipinfo.io → ip-api.com
   (rate-paced, cached 24 h). When a real public IP resolves, the victim row is
   updated and a `GEO` event is emitted.
4. **Optional GPS** — if `REQUEST DEVICE GPS` is on, the page calls
   `navigator.geolocation.getCurrentPosition` (high accuracy). A grant stores
   `gps_lat/gps_lon/gps_acc`; the map then shows the GPS point (crosshair marker) and
   the dossier keeps both fixes.
5. **Camera** — `getUserMedia({video:true})`; on grant the engine bursts snapshots
   every `INTERVAL` seconds up to `BURST` frames, each resized and `POST`ed to
   `/api/upload`; served pages record `CAM_OK`/`CAM_DENY`.
6. **Continuous beacons** — while the page stays open the engine re-beacons, keeping
   the session **LIVE** (< 90 s) and refreshing last-seen.

If camera permission is denied or unsupported, the session and its IP/geo intel still
stand — the tooltip and dossier remain fully populated.

---

## 5. Lure templates

| id | name | notes |
|----|------|-------|
| `meeting` | Online Meeting | fake video-conference join screen; camera prompt fits the scene |
| `jio` | Jio Recharge | telecom recharge / scratch card flow (Indian market) |
| `live` | Live Stream | “exclusive live event” player with custom `STREAM TITLE` |
| `festival` | Festival Wish | greeting card with custom `FESTIVAL` name |

All templates share the same engine (`templates/_engine.js`) and differ only in
presentation. Change template live from the GUI — no restart needed.

---

## 6. Tunnels

Set `TUNNEL` to `cloudflared` or `ngrok` and press DEPLOY. The tool looks for the
binary on `PATH`, in the folder set in Settings, then in `tools/` (see
`tools/README.txt` for download links). The public URL is parsed from the process
output and shown as `TUNNEL` in GENERATED LINK.

No binary? Start your own tunnel (`ssh -R`, VPS + reverse proxy, localtunnel, …) and
paste the public URL into **PUBLIC URL OVERRIDE** before DEPLOY — the badge shows
`MANUAL`.

---

## 7. API reference

Console (localhost only):

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/api/state` | Full snapshot: status, config, link, stats, victims, events, captures |
| GET | `/api/config` | Current config |
| POST | `/api/config` | Patch + validate config (template, port, burst, interval, gps, tunnel, public_url, map_engine, google_api_key, poll_ms, sound, shortener, tunnel paths) |
| POST | `/api/payload/start` | Arm the payload server |
| POST | `/api/payload/stop` | Disarm payload server + tunnel |
| POST | `/api/tunnel/start` `{type}` | Start cloudflared / ngrok |
| POST | `/api/tunnel/stop` | Stop tunnel |
| POST | `/api/link/shorten` `{url}` | Shorten the active link |
| POST | `/api/selftest` | Create a self-test session from this workstation |
| POST | `/api/victim/note` `{id, callsign, note}` | Save operator notes |
| POST | `/api/purge` `{id}` or `{all:true}` | Delete session(s) + snapshot files |
| GET | `/api/export?fmt=csv|json|ips` | Export sessions (`ips` is the legacy `ips.txt` layout) |
| GET | `/qa/capture-test` | Local browser harness that exercises the real capture engine |

Payload (public, served on the payload port):

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/` | Rendered lure page |
| GET | `/assets/app.js` | Capture engine |
| GET | `/ip.php` | 1×1 transparent pixel hit logger (legacy-compatible) |
| POST | `/api/beacon` | Session beacon |
| POST | `/api/upload` | Snapshot upload (JPEG, ≤ 12 MB) |
| POST | `/api/event` | Client event (`cam_granted`, `cam_denied`, `cam_timeout`, `cam_unsupported`, `gps_denied`, `page_close`) |

---

## 8. Data layout

```
data/
  hackcamera.db        live SQLite database      (demo.db when --demo)
  captures/v<id>/      snapshot JPEGs                 (demo_captures/ when --demo)
  config.json          operator config (applied immediately)
```

Delete via the console (PURGE / PURGE ALL DATA in Settings) or remove `data/`.
`--reset` wipes stored sessions at startup.

---

## 9. Project layout

```
hackcamx.py            main: servers, ingest, geo callbacks, tunnel manager, CLI, demo seeding
hcx_core.py            config, SQLite store, UA parser, geolocation providers, helpers
templates/             _engine.js + meeting / jio / live / festival lure pages
static/                index.html, css/console.css, js/console.js, vendor/leaflet/
tools/                 drop cloudflared / ngrok binaries here (see tools/README.txt)
run.bat  run_demo.bat  start.sh   launchers
```

---

## 10. Security notes

* The console refuses any request whose `Host` header is not `127.0.0.1:<port>` /
  `localhost:<port>` — it cannot be driven from another machine by accident.
* All user-controlled strings are HTML-escaped before reaching the DOM; snapshot
  filenames are generated server-side (`v<id>/<ts>_<n>.jpg`); media type is sniffed
  from magic bytes before saving.
* Requests to `/api/beacon`, `/api/upload` and `/api/event` from the operator origin
  are CORS-enabled; anything else gets no CORS headers.
* The only external requests the GUI makes are map tiles (Google / OSM) and, when you
  click QR, the QR image (api.qrserver.com). Leaflet is vendored locally.

---

## 11. Troubleshooting

| Symptom | Fix |
|---------|-----|
| `console port 8443 already in use` | `python hackcamx.py --console-port 8444` |
| `port 7777 is already in use` | change PORT in `[01]` and DEPLOY again |
| Tile badge shows `OSM · FALLBACK` | Google tiles unreachable from your network — switch engine in Settings |
| `TUNNEL ERROR` pill | binary missing or wrong path (see `tools/README.txt`); or use PUBLIC URL OVERRIDE |
| Camera prompt never appears | site must be **https://** or **localhost**; tunnel links are https, LAN links are http (camera needs a secure context) |
| Location shows `LOCATION PENDING…` | resolver still working, or IP is private (LAN) — self-test resolves your public egress IP |
| No tooltip on hover | make sure the session has a geolocation fix; IPs that are private/CGNAT never produce one |

---

## 12. Legal

This is a security-testing tool for authorized red-team / lab / research use.
Capturing a webcam, location, or device fingerprint of anyone without their informed
consent can be a criminal offence in most jurisdictions. The authors accept no
liability for misuse.
