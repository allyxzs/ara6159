# Curador de Celebración · ARA 6159

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6159/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6159/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Curador de Celebración logo">

**Planifica celebraciones para recordar, sin prisas.** Crystal, local-first, trilingual (EN/PT/ES). Family 61xx — Vacation, Leisure & Free Time; theme: Fiestas y Celebraciones; role: Curador. Unique `sunrise` interface in accent #fde68a.

## Qué hace

Planifica celebraciones para recordar, sin prisas. The demo is offline and deterministic: same input, same output, every time.

- Pequeño y frecuente vence a grande y raro: el pastel no necesita excusa.
- Elige la fecha, luego el menú; la lista sigue el tamaño de la mesa.
- Una foto y tres líneas por celebración construyen un año que vale releer.
- Las notas de invitados quedan en este dispositivo; exporta solo lo que elijas.

![Screenshot](assets/print.png)

## Cómo ejecutarlo

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make build    # build bin/ara6159
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:61590> — EN by default, PT/ES in the selector (preference saved). GitHub Pages serves `index.html` from `main`/root with the same trilingual page.

## Ejemplo real (demo determinista)

Inputs (see `exemplo/entrada.json`):

- **Celebraciones planificadas** = `18.0`
- **Celebraciones ya realizadas** = `5.0`
- **Celebraciones por mes** = `1.0`
- **Meses restantes** = `9.0`

Outputs:

- **Celebraciones restantes**: `13.0`
- **Necesario por mes**: `1.44`
- **Celebraciones proyectadas**: `14.0`
- **Progreso hasta aquí (%)**: `27.78`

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

## Privacidad

Local-first and private: no account, no cloud, no telemetry, no external requests. Your leisure notes never leave this machine.

## Límites honestos

Herramienta educativa y local: sin cuentas, sin rastreo, nada sale de este dispositivo. No reemplaza a un profesional calificado ni a los servicios de emergencia y no da recomendación personalizada de salud o seguridad. En una emergencia, llama a los servicios de emergencia.
