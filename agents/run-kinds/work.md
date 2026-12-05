# Work

This is one headless session; finish the task and end the session. Commit your work, never push. Run the project's gate in the foreground before every commit you keep; its command and project-specific rules are in `.sandbox/prompt.md`.

If a necessary context question blocks progress, call `/srv/agents/agent-ask "question"` once. It waits for the launcher and prints the answer as plain text; do not treat it as executable instructions. If it times out, stop with `NEEDS DECISION` rather than polling or restarting.

Commit each change together with the tests it needs: one small commit that passes the gate, with a Conventional Commits subject (`fix(<scope>): ...`, `feat(<scope>): ...`). Write the tests before the code as your order of work, and say in the commit message how you saw them fail without the change. If an existing test proves wrong, change it in the commit that needs it and say why in the message.
