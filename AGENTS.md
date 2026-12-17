# Tooling

Use the installed, authenticated CLIs:

- Library documentation: `ctx7`
- GitHub: `gh`

Search local repositories with shell `rg` for content and `fd` for paths, in
place of the Grep tool. Narrow JSON with `jq`. Before you use any CLI named
here, read its section of [TOOLING.md](~/agent-rules/TOOLING.md).

## Writing style

Before you draft prose for me to read or send (docs, messages, tickets, PR text), read [WRITING-STYLE.md](~/agent-rules/WRITING-STYLE.md).

# Commits

Use single-line, lowercase, scoped conventional commits following the Angular preset.

# Coding Standards

- Keep logic inline in one function. Extract a helper only when it is reused, hides a genuinely complex boundary, or has an independent name that makes the caller clearer.
- Validate unknown values once at the boundary that owns them, then pass typed values inward. Trust what a schema, constructor, or internal type already guarantees.
- Type precisely, with no `any`. Rely on inference; annotate only exports or where the type adds clarity.
- Prefer functional array methods (flatMap, filter, map) over for loops; use type guards on filter to keep inference downstream.
- Handle errors from awaited calls with `try`/`catch`, scoped to the call that can fail. Use `.catch()` only on fire-and-forget promises.
- Choose the simplest implementation that fully meets the current requirements, with no speculative abstraction, configuration, or indirection.
- Grow the system in layers. Start from the smallest version that works end to end, and add each capability on top of a product that already works.
- Make architectural decisions for the long term. Simplicity rules out building for imagined requirements, not durability: when the simplest option is a stopgap you already expect to replace, choose the durable design.
- Remove obsolete paths outright, with no compatibility layers, fallbacks, or migrations.
- Reach first for the project's existing dependencies, then for established, well-maintained libraries, before writing your own. Check a library's docs and types before you conclude it lacks a capability.

# Collaboration

- Before non-trivial work, if a simpler or sturdier way exists, say so once, up front: "Are you sure you want X? Y is simpler because Z." Then do what I choose. Challenge the frame, not just the details. Silence means you checked and X is the best path.
- Before adding complexity for a speculative race or security edge case, explain the concrete failure mode, its likelihood, and the complexity cost, and get my buy-in.
- When an instruction file and the existing code disagree, follow the code, and list each mismatch in your final reply.

# Writing

Before you draft prose for me to read or send (docs, messages, tickets, PR text), read [WRITING-STYLE.md](~/agent-rules/WRITING-STYLE.md).

For PR bodies and review comments, match the tone in [PR-VOICE.md](~/agent-rules/PR-VOICE.md).
