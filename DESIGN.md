# DAMS design

How the screens look and why. The values live at the top of [dams.css](frontend/public/css/dams.css); change them there. Users and goals are in [PRODUCT.md](PRODUCT.md).

## Idea

Ink on paper, with the deep blue of carbon paper. DAMS replaces a receipt book and a logbook, so it is calm, exact and quick to scan. The rooms page draws each building as it stands: the top floor first and a ground line below.

## Color

| Name | Value | Use |
|---|---|---|
| `--ink`, `--muted` | `#171d33`, `#525b75` | Text and secondary text |
| `--canvas`, `--surface` | `#eef0f5`, `#ffffff` | Page and blocks |
| `--accent` | `#2a3b9c` | Links, the main button, the open form, focus |
| `--nav` | `#1b2560` | Navigation |
| `--good`, `--warn`, `--bad`, `--off` | green, amber, red, grey | Status only, always together with a word |

There is one theme, light, because the screens are used beside paper.

## Type

Archivo, stored in the project. Wide and bold for titles and room numbers, normal for everything else. Numbers have equal widths, so amounts line up.

## Parts

- **Page:** a title that names the record, what it is, the actions, then blocks. One main button at most.
- **Form:** opens at the top of the same page inside a blue outline, so the record stays visible. Errors appear beside the field and what was typed is kept. Only final decisions ask again in a dialog.
- **Table:** on a phone each row becomes a card with the column names beside the values. Dates, amounts and record numbers never break over two lines.
- **Status:** a badge with a word. Color is never the only sign.
- **Blocked action:** says why, and who can solve it.
- **Tenant portal:** made for a phone, with five tabs at the bottom. The first thing on it is what the tenant owes.
- **Papers:** half a page for a receipt and a slip, a full page for a contract. Black on white, with lines for signatures.

## Rules

- WCAG 2.1 AA. Every button and field shows a 3-pixel outline when it is reached with the keyboard.
- No scripts or styles inside the HTML, because the security headers block them.
- Text is written for people who are not technical: short sentences, the same words as in docs/.
- A long text is shortened in lists and shown in full on its own page.
