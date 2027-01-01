# Curador de Celebração · ARA 6159

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6159/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6159/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Curador de Celebração logo">

**Planeje celebrações para lembrar, sem correria.** Crystal, local-first, trilingual (EN/PT/ES). Family 61xx — Vacation, Leisure & Free Time; theme: Festas & Celebrações; role: Curador. Unique `sunrise` interface in accent #fde68a.

## O que faz

Planeje celebrações para lembrar, sem correria. The demo is offline and deterministic: same input, same output, every time.

- Pequeno e frequente vence grande e raro: bolo não precisa de desculpa.
- Escolha a data, depois o cardápio; a lista segue o tamanho da mesa.
- Uma foto e três linhas por celebração constroem um ano que vale reler.
- Notas de convidados ficam neste aparelho; exporte só o que escolher.

![Screenshot](assets/print.png)

## Como rodar

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make build    # build bin/ara6159
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:61590> — EN by default, PT/ES in the selector (preference saved). GitHub Pages serves `index.html` from `main`/root with the same trilingual page.

## Exemplo real (demo determinística)

Inputs (see `exemplo/entrada.json`):

- **Celebrações planejadas** = `18.0`
- **Celebrações já realizadas** = `5.0`
- **Celebrações por mês** = `1.0`
- **Meses restantes** = `9.0`

Outputs:

- **Celebrações restantes**: `13.0`
- **Necessário por mês**: `1.44`
- **Celebrações projetadas**: `14.0`
- **Progresso até aqui (%)**: `27.78`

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

## Privacidade

Local-first and private: no account, no cloud, no telemetry, no external requests. Your leisure notes never leave this machine.

## Limites honestos

Ferramenta educativa e local: sem contas, sem rastreamento, nada sai deste aparelho. Não substitui profissional habilitado nem serviços de emergência e não dá recomendação personalizada de saúde ou segurança. Em emergência, ligue para os serviços de emergência.
