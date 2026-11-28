# TV Home

An Apple TV style launcher app for LG webOS TVs, written as a single HTML page with no build step.

**Status:** completed 28 November 2026. Installed on a 50UT7300PSA; no further features planned.

## Features

- Rotating banner and "Popular on…" poster rows from TMDB for Netflix, Prime Video, Disney+ and HBO Max, by country.
- Tiles for ten apps, with a Reorder mode. The order is saved on the TV.
- Remote arrows, OK, Back and Magic Remote pointer.
- Works without a TMDB key, using placeholder titles.

## Setup

1. Copy the config file and add your [TMDB](https://www.themoviedb.org) API key (v3). Set `region` to your country code.

   ```bash
   cp tv-home/config.example.js tv-home/config.js
   ```

2. Preview in a browser at 1920×1080:

   ```bash
   python3 -m http.server 8765 --bind 127.0.0.1 --directory tv-home
   ```

## Install on a TV

1. On the TV, install **Developer Mode** from the LG Content Store, sign in with an LG developer account, turn on Dev Mode and Key Server.
2. Install LG's tools and register the TV, using the IP address shown in Developer Mode:

   ```bash
   npm install -g @webos-tools/cli
   ```

   ```bash
   ares-setup-device -a tv -i "host=<TV_IP>" -i "port=9922" -i "username=prisoner"
   ```

   ```bash
   ares-novacom --device tv --getkey
   ```

3. Package, install and open (`--no-minify` keeps the code as written):

   ```bash
   ares-package --no-minify tv-home -o .
   ```

   ```bash
   ares-install -d tv com.example.tvhome_1.0.0_all.ipk
   ```

   ```bash
   ares-launch -d tv com.example.tvhome
   ```

Extend the Developer Mode session before it expires, or the TV removes the app.

## Limits

- It cannot replace the Home button or start at power-on on a TV that is not rooted.
- A poster opens the service's app, not that specific title.
- TMDB listed no Apple TV service for Jamaica, so that tile has no poster row.
- Tested on a 50UT7300PSA. App ids may differ on other TVs; edit `APPS` in `tv-home/index.html`.
- Not done: the TMDB logo on the About screen (TMDB's terms ask for it), and a real app icon.

## Credits

This product uses the TMDB API but is not endorsed or certified by TMDB. Streaming availability data is from JustWatch. TMDB's API is free for non-commercial use only. App names and logos belong to their owners.
