## Browser and desktop control
- Web pages, logged-in sites, scraping, screenshots, UI testing: use Ardia (`ardia browse`, and `ardia browse script --close` for multi-step work). Read the `ardia` skill first.
- Raw DevTools Protocol, performance traces, accessibility audits: `ardia browse cdp`, `ardia browse perf`, `ardia browse a11y`.
- Native Mac apps: `ardia computer`.
- `chrome-cdp`: only when I explicitly ask for my real Chrome session.
- Headless or CI runs with no Ardia available: the `agent-browser` CLI.
- If Ardia is unreachable, say so. Don't silently switch to another browser tool.
