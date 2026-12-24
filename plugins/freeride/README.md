# FreeRide

Build freely. It all comes together.

FreeRide is the self-organising workspace inside your AI tools. Think, plan and build with your agents, and your project organises itself as you go. Your agents record what they built and why, and check it before they start, so every session begins caught up.

This plugin works in Claude Code, Claude chat and Cowork, all on the same projects. Share a project and your team works from the same picture. Your projects live at [freeride.dev](https://freeride.dev).

Free for individuals. Teams: [freeride.dev/pricing](https://freeride.dev/pricing). Docs: [freeride.dev/docs](https://freeride.dev/docs).

## Sign in

The first time FreeRide connects, a browser window opens. Sign in with Google or email and approve. If it doesn't open:

- **Claude Code:** run `/mcp`
- **Claude chat and Cowork:** open **FreeRide**'s **Connectors** tab in your plugins and click **Connect**

## Set up a repo

Once per repo, run `/freeride:setup` in Claude Code. It links the repo to a project and adds FreeRide's rules to `CLAUDE.md` and `AGENTS.md`. It shows every change first. Commit the result and your teammates are set up too.

Chat and Cowork need no setup. Just name the project.

## Try it

- "Turn my idea or spec into a FreeRide project: its areas, a first plan and the decisions so far."
- "Catch me up on my FreeRide project: where things stand, what was decided and why, and what's planned next."
- In Claude Code: "Link this repo to FreeRide and organise what's already built into areas, docs and decisions."

## What's inside

- A connection to the FreeRide server, `https://mcp.freeride.dev/mcp`
- Skills that tell Claude when and how to use FreeRide
- Commands: `/freeride:setup`, `/freeride:status` and `/freeride:bootstrap`

It runs no code of its own on your computer: no hooks and no scripts.

## What the plugin sends

What Claude reads and saves in FreeRide goes through FreeRide's tools, which Claude calls in the conversation. The plugin sends nothing by itself. Sign-in is handled by your Claude app. Privacy policy: [freeride.dev/privacy](https://freeride.dev/privacy).

## License

MIT
