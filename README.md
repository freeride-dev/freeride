# FreeRide

Build freely. It all comes together.

FreeRide is the self-organising workspace inside your AI tools. Think, plan and build with your agents, and your project organises itself as you go. Your agents record what they built and why, and check it before they start, so every session begins caught up.

It works in Claude Code, Claude chat and Cowork, Codex, Cursor and ChatGPT, all on the same projects. Share a project and your team works from the same picture. Your projects live at [freeride.dev](https://freeride.dev).

Free for individuals. Teams: [freeride.dev/pricing](https://freeride.dev/pricing). Docs: [freeride.dev/docs](https://freeride.dev/docs).

## Install

In Claude chat and ChatGPT, add FreeRide from its page in the app's directory. In the other apps, use the command below.

**Claude Code**

```
/plugin marketplace add freeride-dev/freeride
/plugin install freeride@freeride
```

Run them in Claude Code in your terminal. If it asks where to install, pick **Install for you**, then run `/reload-plugins`.

For updates, turn on auto-update once: **/plugin → Marketplaces → freeride → Enable auto-update**.

**Claude chat and Cowork**

Open [FreeRide in Claude](https://claude.ai/directory/connectors/freeride), add it, click **Connect** and sign in. Then, in a new chat: *"Catch me up on <your project>."*

**Codex** (the app, the CLI and the ChatGPT desktop app)

```
curl -fsSL https://freeride.dev/install/codex.sh | sh
```

It adds FreeRide from OpenAI's plugin directory, and FreeRide Hooks from this repository: short reminders that keep your work logged. Then:

1. Restart Codex.
2. Open **Plugins → FreeRide** and connect it. If you use FreeRide in ChatGPT, it's connected already.
3. Trust FreeRide Hooks in **Settings → Hooks**, or `/hooks` in the CLI.

On Windows, add FreeRide from **Plugins** in Codex. The reminders don't run there yet.

**Cursor**

```
git clone https://github.com/freeride-dev/freeride ~/.cursor/plugins/local/freeride
```

Restart Cursor. The plugin updates itself.

**ChatGPT**

Open [FreeRide in ChatGPT](https://chatgpt.com/plugins/plugin_asdk_app_6ac64dfed2a48191917775cbd88874e7), add it and sign in. Then, in a new chat: *"Catch me up on <your project>."* It's then in Codex too; the Codex command above adds the reminders.

## Sign in

The first time FreeRide connects, a browser window opens. Sign in with Google or email and approve. If it doesn't open:

- **Claude Code:** run `/mcp`
- **Claude chat and Cowork:** click **Connect** on [FreeRide's page](https://claude.ai/directory/connectors/freeride)
- **Codex and ChatGPT:** open [FreeRide in ChatGPT](https://chatgpt.com/plugins/plugin_asdk_app_6ac64dfed2a48191917775cbd88874e7) and connect it again
- **Cursor:** select **Authenticate** on FreeRide in **Customize**

## Set up a repo

Once per repo, in any coding app: `/freeride:setup` in Claude Code, `$freeride-setup` in Codex, `/freeride-setup` in Cursor. Or ask your agent to set up FreeRide.

Setup links the repo to a project and adds FreeRide's rules to `CLAUDE.md` and `AGENTS.md`. It shows every change first. Commit the result and your teammates are set up too, or let each person set up their own copy ([how](https://freeride.dev/docs/teams-and-workspaces#setting-up-a-shared-repo)).

Chat and Cowork need no setup. Just name the project.

## What's inside

- A connection to the FreeRide server
- Skills that tell your agent when and how to use FreeRide
- Hooks for coding agents: session-start context and short reminders to log work, never forced
- Commands in Claude Code: `/freeride:setup` and `/freeride:status`

## License

MIT
