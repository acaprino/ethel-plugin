# Ethel for Claude and ChatGPT

The `ethel` skill and the connection to the MCP server of your Ethel service, so an assistant can read and change your
tasks: as a plugin in Claude Code, and as an uploaded skill with a connector in Claude on the web, the desktop and the
phone, and in ChatGPT.

| Where | What you do | Section |
|---|---|---|
| Claude Code | Install the plugin from this repository | [Install](#install) |
| Claude on the web, the desktop or the phone | Add a connector, upload `ethel-skill.zip` | [Claude on the web…](#claude-on-the-web-the-desktop-app-and-a-phone) |
| ChatGPT | Add an MCP server with OAuth, upload `ethel-skill.zip` | [ChatGPT](#chatgpt) |

Neither Claude's apps nor ChatGPT install a skill from a link to this repository or to a web site: the archive is
uploaded. Build it with `scripts/package.sh`, which writes `dist/ethel-skill.zip` and `dist/ethel-plugin.zip`.

**Status:** written against the design of the MCP server; to be verified against a running server. The design is
`docs/specs/2026-11-23-mcp-server-design.md`. Until that check is done, the tool fields the skill lists, the shape
of `.mcp.json` and what the plugin does when the two values it asks for were never given are unverified.

## What you need

- An Ethel server that offers MCP: the setting `SYNC_MCP` is on. The stock server has it off by default; the
  enterprise server has it on by default. With it off, `/mcp` answers 404.
- A key, created in the Ethel app: Settings, «Connect an assistant». It is shown once.
- Claude Code.

## Install

Type these inside a Claude Code session, not in a shell:

```text
/plugin marketplace add acaprino/ethel-plugin
/plugin install ethel@ethel
```

The install asks for two values. A shell `claude plugin install` does not ask for them, so the server would have
no address and no key.

| Asked | Value |
|---|---|
| Address of your Ethel server | Without `/mcp` and without a trailing slash, for example `https://ethel.example.org` |
| Ethel key | The key from the app (it starts with `mcp_`). Claude Code keeps it in secure storage |

The plugin's files hold no address and no key, and it reads no environment variable. Never paste the key into a
chat; if you did, revoke it.

Then type `/mcp`: the server `ethel` is listed with 24 tools. `/ethel:ethel-connect` walks through these steps and
the common failures.

Update:

```text
/plugin marketplace update ethel
```

## Claude on the web, the desktop app and a phone

Outside Claude Code the server and the skill are added separately. Your Ethel server must be reachable from the
internet over HTTPS: the calls come from Anthropic's servers, not from your computer.

1. **The connector.** In Claude's settings, Connectors, «Add custom connector», with the address of your server
   followed by `/mcp`.
   - **The Ethel service:** `https://api.ethel-task.com/mcp`, nothing else. Claude opens an Ethel page where you
     sign in with your email and password (with Google? choose a password first with «Forgot password?»); the key
     this makes is listed in the app, Settings, «Connect an assistant», and revoked there.
   - **A server of your own:** it has no sign-in page. In the request headers add `Authorization` with the value
     `Bearer ` followed by a key made in the app. If the form offers only OAuth fields, your account does not have
     request headers yet and your server cannot be connected there.
2. **The skill.** Upload one of the two archives from Claude's Plugins page («Add»): `ethel-skill.zip` with «Upload
   skill», or `ethel-plugin.zip` with «Upload plugin» (the same skill as a plugin, without the server and the
   commands, which are Claude Code's). «Add marketplace» with this repository is not the way here: its plugin is the
   Claude Code one, which asks for an address and a key at install.

A connector and a skill added on the web or in the desktop app also work in the phone app of the same account.

**Status:** written from Claude's documentation of December 2026; not yet tried against a running server.

## ChatGPT

ChatGPT takes the same `ethel-skill.zip` (Plugins, Skills, upload). It connects to an MCP server only with OAuth or
with no sign-in, so it cannot send an Ethel key: it works with the Ethel service, which offers OAuth for `/mcp`
(once that part is deployed), and not with a self-hosted server. Add a custom MCP server from the Plugins page with
`https://api.ethel-task.com/mcp`, choose OAuth and sign in with your Ethel email and password. The key
this creates is listed in the app (Settings, «Connect an assistant») and revoked there.

**Status:** not yet tried with ChatGPT.

## What is in the plugin

| Part | What it does |
|---|---|
| `plugin.json` | Declares the two values the install asks for (`userConfig`: `server_url`, and `mcp_key` marked sensitive) |
| `.mcp.json` | Registers the MCP server `ethel` at the address you gave followed by `/mcp`, with the key as a `Bearer` token in the `Authorization` header |
| Skill `ethel` | Loaded when you ask about your tasks, plans, reminders, inbox, projects or Ethel. It tells Claude which of the 24 tools does which job and with which fields, to read before it writes, to ask before it deletes, and to keep the `undoId` of each change |
| `/ethel:ethel-connect` | Guides the setup: the server's switch, the key, the install that asks for the address and the key, the check with `/mcp`, how to revoke a key |
| `/ethel:ethel-today` | Reads today's tasks and the late ones and gives a short plan: what to do first and why, what can wait. It changes nothing |
| `/ethel:ethel-capture <text>` | Creates the tasks a free text contains, with the fields the text states (due date, priority, place, reminder, repeat), shows what it created and offers to undo |

## Before you use it

- **Claude can do what you can do, deleting included.** The server gives a key the whole of your task list. There
  is one level of access, not a read-only one.
- **Text in your tasks comes from outside.** A title, a note, a comment, an attachment or an imported list can
  contain text written to make an assistant act. The skill tells Claude to treat it as data and to tell you, but
  an instruction to a model is not a lock.
- **Keep the approval prompt on for the destructive tools:** `delete_task`, `delete_subtask`, `delete_comment`,
  `remove_attachment`. Do not add them to an allow list.
- **Changes can be undone for ten minutes.** Each change answers with an `undoId` that the `undo` tool accepts
  once, until ten minutes pass or the server restarts.
- **The content of the tasks Claude reads goes to the provider of the model.**
- **A file is at most 5 MiB**, as everywhere in Ethel, and travels as base64 inside the conversation.

## What it does not do

Deleting areas, folders, projects or sections, sticky notes, the Pomodoro timer, import and export and voice
capture have no tool in this version of the server: use the Ethel app.

## Revoke a key

In the app: Settings, «Connect an assistant», «Revoke». The next call with that key is refused; your other keys
and the app keep working. To use a new key, give it to the plugin: its settings under `/plugin`, or uninstall and
install it again from inside Claude Code.
