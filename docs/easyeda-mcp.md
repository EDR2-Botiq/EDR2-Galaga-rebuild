# EasyEDA Pro + MCP setup (carrier board toolchain)

What the team uses to design the carrier board (`docs/adapter-pcb.md`), and
how AI agents (OpenCode etc.) drive it. Set up on Terence Ang's machine
2026-12-07.

## The tool: EasyEDA Pro **desktop client** — nothing else

| Rule | Why |
|---|---|
| Use **EasyEDA Pro** (not Std, not the web editor) | The CLI, bridge service, and MCP server only exist in the Pro desktop client |
| Version **4.1.70 or newer** | Older clients have no `easyeda-pro` CLI. We run **4.1.126** |
| The **editor must be running and logged in** while an agent works | The CLI drives a live editor window through a local bridge; with the editor closed there is nothing to drive |

Download: <https://easyeda.com/page/download> →
`easyeda-pro-windows-x64-<version>.exe` (Linux zip / Mac zip also available).
The installer adds itself to `PATH` as `easyeda-pro`; on this machine it
lives at `C:\Program Files\EasyEDA-Pro\easyeda-pro.exe`.

## Verify your install

```powershell
easyeda-pro doctor
```

Expect `"ok":true` with a `bridgeVersion` that matches the client version
and `"connected":true` (editor running). If `connected` is false, start the
EasyEDA Pro editor and log in, then run doctor again.

## The MCP server (official, built in)

The same `easyeda-pro` executable **is** the MCP server — no npm packages,
no third-party bridges:

```
easyeda-pro --mcp stdio      # what our OpenCode config uses
easyeda-pro --mcp http --port 3030 --token <token>   # network mode; always set a token
```

### OpenCode config (already applied on Terence's machine)

`%USERPROFILE%\.config\opencode\opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "easyeda": {
      "type": "local",
      "command": ["C:\\Program Files\\EasyEDA-Pro\\easyeda-pro.exe", "--mcp", "stdio"],
      "enabled": true
    }
  }
}
```

Restart OpenCode after changing this; the `easyeda` MCP tools then appear in
the session.

## Using it from an agent

1. Start the EasyEDA Pro editor and log in.
2. In OpenCode, ask for the carrier-board work; the agent drives the editor
   through the MCP tools.
3. Agents should follow the official CLI-for-AI guide —
   <https://prodocs.easyeda.com/docs/cli-for-ai.md> — and look up APIs with
   `easyeda-pro doc api` instead of guessing.
4. Every response has a top-level `ok`; agents must check it and inspect
   `value` before continuing.
5. Typical carrier workflow: create project → draw schematic (block diagram
   in `docs/adapter-pcb.md`) → layout → DRC → export Gerbers/BOM → JLCPCB
   order.

## What the agent gets access to

The extension API surface: project/document management, schematic
primitives and netlists, PCB placement/routing/pours, DRC and DFM checks,
and manufacturing-file export (`PCB_ManufactureData`,
`PCB_Dfm`, `SCH_Drc`, … — see the API reference at
<https://prodocs.easyeda.com/en/api/reference/pro-api.html>).

## Ground rules for the carrier design

- Keep the power path (LM2596 → SS34 → 5 V rail) and the ribbon protection
  (330R series + ESD arrays per line) **human-reviewed** — treat any
  agent-driven autorouting as a suggestion layer only.
- Route per the pin allocation in `docs/pin-sheet.md` /
  `fpga/tn9k/boards/tn9k/galaga.cst` — new FPGA pins are unverified until a
  Gowin build passes, so expect pin swaps; keep the EasyEDA schematic in
  sync with the CST when that happens.
- Never send the 1.8 V bank (S1/S2/LEDs) anywhere near the ribbon.
- HTTP MCP mode (`--mcp http`) must always carry `--token`; never expose the
  editor port without one.

## Third-party alternatives (not used by the team)

Community bridges exist (EasyEDA-MCP by SrijanCherupally, jlc-mcp, etc.)
with extras like live JLCPCB stock checks. We standardize on the **official
built-in MCP** so every contributor runs the same supported toolchain. If a
stock-check workflow is ever needed, revisit then.
