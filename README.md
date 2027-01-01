# Celebration Curator · ARA 6159

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6159/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6159/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Celebration Curator logo">

**Plan celebrations worth remembering, without the rush.** Crystal, local-first, trilingual (EN/PT/ES). Family 61xx — Vacation, Leisure & Free Time; theme: Festivals & Celebrations; role: Curator. Unique `sunrise` interface in accent #fde68a.

## What it does

Plan celebrations worth remembering, without the rush. The demo is offline and deterministic: same input, same output, every time.

- Small and often beats big and rare: cake does not need an excuse.
- Pick the date, then the menu; the guest list follows the table size.
- One photo and three lines per celebration build a year worth rereading.
- Guest notes stay on this device; export only what you choose.

![Screenshot](assets/print.png)

## Run it

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make build    # build bin/ara6159
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:61590> — EN by default, PT/ES in the selector (preference saved). GitHub Pages serves `index.html` from `main`/root with the same trilingual page.

## Real example (deterministic demo)

Inputs (see `exemplo/entrada.json`):

- **Celebrations planned** = `18.0`
- **Celebrations already held** = `5.0`
- **Celebrations per month** = `1.0`
- **Months left** = `9.0`

Outputs:

- **Celebrations left**: `13.0`
- **Needed per month**: `1.44`
- **Projected celebrations**: `14.0`
- **Progress so far (%)**: `27.78`

```console
$ ./bin/ara6159 demo
Celebration Curator
{"agent":"ara6159","name":"Celebration Curator","inputs":[18.0, 5.0, 1.0, 9.0],"result":[13.0, 1.44, 14.0, 27.78]}
$ ./bin/ara6159 calculate 18.0 5.0 1.0 9.0 1
```

![Headline figure by pace](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara6159","port":61590}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Architecture

Single Crystal program: pure calculation core, CLI, and a stdlib `HTTP::Server` bound to `127.0.0.1` only. The trilingual page (EN default, PT, ES, preference saved in `localStorage`) is embedded in the binary; the same formula runs in the browser, the CLI and `POST /api/calculate`, and specs pin all three to the same numbers. Export/import are local JSON files you control.

## Privacy

Local-first and private: no account, no cloud, no telemetry, no external requests. Your leisure notes never leave this machine.

## Honest limits

Educational, local-first tool: no accounts, no tracking, nothing leaves this device. It does not replace a qualified professional or emergency services and gives no personalized health or safety recommendation. In an emergency, call the emergency services.
