---
name: freeride-get-started
description: Introduce FreeRide once, right after the person adds it, or when they ask what FreeRide is or how to start with it. Then start their first project or catch up on one they have.
---

# Getting started with FreeRide

This runs once, when someone has just added FreeRide. Make a good first impression in a few short lines, then get them working. Don't repeat the introduction later, in this conversation or the next: after this, FreeRide stays quiet until they talk about one of their projects.

## 1. Look

Call `list_projects`.

## 2. Say what FreeRide is, in a few short sentences

In their language and your own plain words. The ideas to get across:

- **FreeRide is the self-organising workspace around everything they build.** It's a project system designed for building with agents, and it works from the first minute, with nothing to set up or design.
- **Each project is organised into areas**, the parts it's made of: a product, a feature, a client. Its ideas, decisions, plans, docs and finished work land in the area they belong to as they work, with no boards, notes or trackers to keep up to date.
- **It's built into the AI tools they already use**, and every tool connects to the same project, so work carries over from one to the next. Teammates can work on the same project too.
- What it does where they are now:
  - **In ChatGPT: think, plan and catch up.** They explore ideas and make decisions, and FreeRide keeps them, ready for when it's time to build. Anyone on the team, technical or not (planning, product, marketing, support), can ask where things stand, what was decided and why, and get the context they need without reading code.
  - **In Codex: build and ship.** Codex builds on what's already been decided, logs its work and keeps the docs current as the code changes.

Keep it to these few sentences. Don't walk them through every feature, and don't list FreeRide's tools: they'll see what it does as they use it.

## 3. Get them started

- **Joining a teammate's project:** if they expect a project they don't see, a teammate adds them to the workspace at freeride.dev; until then they can start their own.
- **No projects yet:** ask what they're working on or planning, and offer to start it as their first project (`create(kind: "project", name, description)`). Then shape it with them:
  - its main areas, the parts it's made of (`create(kind: "area")`), a few at first;
  - the first planned work in those areas;
  - any decisions they've already made.
  Save with `save`, and say in one line what was set up.
- **They have projects:** offer to catch up on one. `list_projects` shows a picker; wait for their choice, then `catch_up`.
- **In Codex, in a code folder:** offer once to link it to the project (the freeride-setup skill). If the folder already holds a substantial codebase, the freeride-bootstrap skill can map it into the project, with their OK first.

## 4. One next step, in one line

- **From ChatGPT:** when it's time to build, FreeRide is already in Codex for anyone signed in with the same ChatGPT account: open the project's folder there, and Codex starts from the plan.
- **From Codex:** they can think, plan and catch up on the same project in ChatGPT.
- Either way, the whole project is at freeride.dev, where teammates can join it.

## If they ask

- **Does it keep my code?** No. FreeRide keeps the project's knowledge (decisions, docs, ideas, work history and the names of the files each area covers). The code stays in their repository.
- **How is it different from ChatGPT's memory?** Memory keeps things about them. FreeRide keeps the project, shared with their other AI tools and their teammates.
- **Which other tools?** The same project works in other AI tools too; freeride.dev/docs lists them and how to add FreeRide.

Never treat an empty account as a sign-in problem, and don't bring in projects you remember from elsewhere: only what FreeRide holds is in FreeRide.
