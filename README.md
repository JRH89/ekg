# ekg

[![Release](https://img.shields.io/badge/release-v1.0.0-e11d48?style=flat-square)](https://github.com/JRH89/ekg/releases/tag/v1.0.0)
[![Pure Blood](https://img.shields.io/badge/language-pure%20Blood%20(std)-9f1239?style=flat-square)](https://blood.so/)
[![Binary Size](https://img.shields.io/badge/binary-595%20KB-22d3ee?style=flat-square)](https://github.com/JRH89/ekg)
[![Dependencies](https://img.shields.io/badge/dependencies-0-10b981?style=flat-square)](https://github.com/JRH89/ekg)
[![License: MIT](https://img.shields.io/badge/license-MIT-a1a1aa?style=flat-square)](LICENSE)

**Pure-Blood SVG & Terminal Charting Library + CLI + MCP Server.**

Generate publication-grade vector SVGs (Line, Area, Bar, Scatter, Heatmap, Candlestick, Donut) and ANSI terminal sparklines & bars with zero external dependencies — compiled to a single **595 KB** native binary.

**[Live Interactive Gallery & Docs → https://jrh89.github.io/ekg/](https://jrh89.github.io/ekg/)**

<p align="center">
  <a href="https://jrh89.github.io/ekg/#demo-video">
    <img src="docs/assets/ekg-preview.gif" alt="ekg Demo" width="720" />
  </a>
</p>

<p align="center">
  <a href="docs/assets/ekg-demo.mp4">Watch 1080p Demo Video (MP4)</a> ·
  <a href="https://jrh89.github.io/ekg/">Interactive 28-SVG Gallery</a>
</p>

---

## Real `ekg`-Generated SVG Samples

Every chart below was rendered directly by `ekg` with zero external libraries:

| Layered Area (`crimson`) | OHLC Candlestick (`crimson`) |
| :---: | :---: |
| ![Area Chart](docs/charts/crimson/area.svg) | ![Candlestick Chart](docs/charts/crimson/candlestick.svg) |

| CI Latency Heatmap (`crimson`) | KPI Donut (`crimson`) |
| :---: | :---: |
| ![Heatmap Chart](docs/charts/crimson/heatmap.svg) | ![Donut Chart](docs/charts/crimson/donut.svg) |

> Browse all **7 chart types × 4 built-in themes** (`crimson`, `obsidian`, `paper`, `neon` — 28 real SVGs) on the [live interactive landing page](https://jrh89.github.io/ekg/#gallery).

---

## Install

### Via `bloodbank` (recommended)

```sh
bloodbank install ekg
```

### As a Blood library dependency

```sh
blood pkg add github:JRH89/ekg@v1.0.0
```

### Standalone shell installer (Linux x86-64 / arm64, macOS arm64)

```sh
curl -fsSL https://raw.githubusercontent.com/JRH89/ekg/main/install.sh | sh
```

---

## Blood Library Usage

```blood
import ekg

pub fn build_report_charts() -> str {
    let cfg = ekg.ChartConfig {
        title: "Mutation Score Convergence"
        subtitle: "Lancet cone-cached mutation testing score across commits (%)"
        theme: .Crimson
        smooth: true
        show_points: true
    }

    let labels: Vec<str> = ["c1", "c2", "c3", "c4", "c5", "c6", "c7", "c8"]
    let series: Vec<ekg.Series> = [
        ekg.Series { name: "Killed %", values: [48.0, 62.0, 71.5, 79.0, 86.6, 92.0, 96.5, 100.0] }
        ekg.Series { name: "Cache Hit %", values: [0.0, 34.0, 58.0, 72.0, 84.0, 91.0, 95.0, 98.5] }
    ]

    ekg.render_area(cfg, labels.view_of(), series.view_of())
}
```

### Public Rendering API

| Function | Output | Description |
| :--- | :--- | :--- |
| `ekg.render_line(cfg, labels, series, fill_area)` | `str` (SVG) | Smooth or sharp multi-series line chart |
| `ekg.render_area(cfg, labels, series)` | `str` (SVG) | Layered gradient-filled area chart |
| `ekg.render_bar(cfg, labels, series)` | `str` (SVG) | Grouped vertical bar chart with rounded caps |
| `ekg.render_scatter(cfg, series_names, points)` | `str` (SVG) | Multi-series scatter / bubble plot |
| `ekg.render_heatmap(cfg, data)` | `str` (SVG) | 2D color-interpolated heatmap matrix |
| `ekg.render_candlestick(cfg, candles)` | `str` (SVG) | OHLC candlestick chart with up/down wicks |
| `ekg.render_donut(cfg, slices)` | `str` (SVG) | Donut chart with KPI center label & legend |
| `ekg.render_sparkline(values, color)` | `str` (ANSI) | 8-level Unicode block sparkline (`▁▂▃▄▅▆▇█`) |
| `ekg.render_term_bars(labels, values, width, color)` | `str` (ANSI) | Aligned horizontal ANSI terminal bar chart |
| `ekg.generate_showcase(out_dir, theme)` | `Vec<str>` | Writes all 7 themed showcase SVGs to `out_dir` |

---

## CLI Reference

```text
ekg line      <CSV_VALUES> [OPTIONS]   Render a smooth SVG line chart
ekg area      <CSV_VALUES> [OPTIONS]   Render a gradient SVG area chart
ekg bar       <CSV_VALUES> [OPTIONS]   Render a rounded SVG bar chart
ekg donut     <CSV_VALUES> [OPTIONS]   Render an SVG donut chart with KPI center
ekg spark     <CSV_VALUES>             Render a Unicode ANSI terminal sparkline
ekg term-bar  <CSV_VALUES> [OPTIONS]   Render a horizontal ANSI terminal bar chart
ekg showcase  -o <DIR>     [OPTIONS]   Generate all 7 showcase SVG charts
ekg mcp                                Start the JSON-RPC 2.0 MCP stdio server
```

### Options

| Flag | Description |
| :--- | :--- |
| `--labels <CSV>` | Comma-separated X-axis / category labels |
| `--title <TEXT>` | Chart title |
| `--subtitle <TEXT>` | Chart subtitle |
| `--theme <NAME>` | Built-in theme: `crimson` (default), `obsidian`, `paper`, `neon` |
| `--width <PX>` | SVG width in pixels (default: `880`) |
| `--height <PX>` | SVG height in pixels (default: `440`) |
| `--sharp` | Use straight line segments instead of smooth cubic curves |
| `--values` | Render numeric value labels on points/bars |
| `-o, --out <PATH>` | Output SVG file path (or directory for `showcase`) |
| `--no-color` | Disable ANSI colors (also respects `NO_COLOR`) |

### Examples

```sh
# Terminal sparkline
ekg spark 12,18,15,29,44,38,62,85,79,98

# Terminal horizontal bar chart
ekg term-bar 595,867,940 --labels ekg,bloodbank,serum

# Gradient SVG area chart
ekg area 48,62,71.5,79,86.6,92,96.5,100 \
  --labels c1,c2,c3,c4,c5,c6,c7,c8 \
  --title "Mutation Score Convergence" \
  --theme neon -o area.svg

# Generate all 7 showcase charts in a theme
ekg showcase -o docs/charts/crimson --theme crimson
```

---

## MCP Server (`ekg mcp`)

`ekg` ships with a built-in **JSON-RPC 2.0 stdio MCP server** so AI coding agents (Claude Code, Cursor, Antigravity) can render SVG charts and terminal sparklines directly.

```json
{
  "mcpServers": {
    "ekg": {
      "command": "ekg",
      "args": ["mcp"]
    }
  }
}
```

### Exposed Tools

- `ekg_line` — Render a pure-SVG line or area chart (`values`, optional `labels`, `title`, `area`, `theme`, `output_path`).
- `ekg_bar` — Render a pure-SVG vertical bar chart (`values`, optional `labels`, `title`, `theme`, `output_path`).
- `ekg_spark` — Render a Unicode sparkline from CSV numbers (`values`).
- `ekg_showcase` — Generate all 7 showcase SVGs into `out_dir` with a chosen `theme`.

---

## Architecture

| File | Responsibility |
| :--- | :--- |
| `types.blood` | Core chart structs (`ChartConfig`, `Series`, `Candle`, `DonutSlice`, `HeatmapData`), 4 theme palettes, CSV/XML/math helpers |
| `svg.blood` | Pure-Blood SVG renderer for all 7 chart types (cubic smoothing, axes, grids, gradients, legends, arcs) |
| `terminal.blood` | Unicode block sparkline (`render_sparkline`) & horizontal ANSI bar chart (`render_term_bars`) |
| `showcase.blood` | Generates the 7 showcase SVGs for any built-in theme |
| `mcp.blood` | JSON-RPC 2.0 stdio MCP server (`ekg_line`, `ekg_bar`, `ekg_spark`, `ekg_showcase`) |
| `main.blood` | CLI parser, subcommand dispatch, and `std.sys.Host` entrypoint |
| `ekg_tests.blood` | Unit test suite (6/6 passing, 0 lint findings) |

---

## Blood DevTools Suite

Eight pure-Blood surgical tools built to work together:

| Tool | Role | Live Site | Repository |
| :--- | :--- | :--- | :--- |
| **plasma** | UI Component Kit & Design System (`shadcn/ui` for Blood) | [jrh89.github.io/plasma](https://jrh89.github.io/plasma/) | [JRH89/plasma](https://github.com/JRH89/plasma) |
| **coagulate** | Zod-Style Schema Validator & JSON Schema 2020-12 | [jrh89.github.io/coagulate](https://jrh89.github.io/coagulate/) | [JRH89/coagulate](https://github.com/JRH89/coagulate) |
| **aorta** | HTTP Router, Middleware & Auto OpenAPI 3.1 + Docs UI | [jrh89.github.io/aorta](https://jrh89.github.io/aorta/) | [JRH89/aorta](https://github.com/JRH89/aorta) |
| **ekg** | SVG & Terminal Charting Library + CLI + MCP | [jrh89.github.io/ekg](https://jrh89.github.io/ekg/) | [JRH89/ekg](https://github.com/JRH89/ekg) |
| **bloodbank** | Zero-Recipe CLI Tool Installer (`cargo install` for Blood) | [jrh89.github.io/bloodbank](https://jrh89.github.io/bloodbank/) | [JRH89/bloodbank](https://github.com/JRH89/bloodbank) |
| **lancet** | Incremental Mutation Testing & Interactive TUI | [jrh89.github.io/lancet](https://jrh89.github.io/lancet/) | [JRH89/lancet](https://github.com/JRH89/lancet) |
| **vein** | Semantic Git Diff & Typed Effect/Capability Auditor | [jrh89.github.io/vein](https://jrh89.github.io/vein/) | [JRH89/vein](https://github.com/JRH89/vein) |
| **serum** | Effect-Aware API Docs Generator & `llms.txt` Exporter | [jrh89.github.io/serum](https://jrh89.github.io/serum/) | [JRH89/serum](https://github.com/JRH89/serum) |

---

## License

MIT © [JRH89](https://github.com/JRH89)
