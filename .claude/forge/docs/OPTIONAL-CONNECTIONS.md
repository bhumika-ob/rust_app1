# Optional connections (not bundled, add if you want them)

saas-forge works without these. They give the agents more senses.

## Live browser for agents (Playwright MCP)
Lets `ux-evaluator`, `qa-evaluator` and `frontend-engineer` click through
the running app interactively instead of only via scripts and screenshots.

    claude mcp add playwright -- npx @playwright/mcp@latest

Not bundled because it starts a browser server in every session.

## GitHub
For `/forge-pr`, issues and CI logs: install the GitHub CLI (`gh auth
login`) or add the GitHub MCP server.

## Code intelligence
Install the official code-intelligence plugin for your language from
`/plugin` (Discover tab) so agents get go-to-definition and live type errors.

## Dynamic workflows
`/forge-review-verify` needs dynamic workflows (paid plans; on Pro turn
them on in `/config`). Without them, review falls back to parallel subagents.
