# Adapter — `.ia/` fallback

When no AI coding tool is detected, the bootstrap creates `.ia/README.md` with a hand-off note for your agent. This folder is meant to be read and incorporated by the agent later.

The fallback is also available explicitly with `-Ai ia` / `--ai ia`.

The bootstrap still generates `AGENTS.md` and the full snapshot under `docs/standards/`; `.ia/README.md` tells the agent to incorporate those instructions into its own setup, including the rule that it never runs state-changing git commands without a direct order from the user.

After the agent incorporates the rules, the `.ia/` folder can be removed.
