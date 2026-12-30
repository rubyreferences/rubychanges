# Ruby Changes agent instructions

- For changelog work, read [the changelog guide](.agents/CHANGELOG-WORKFLOW.md) and follow the workflow that matches the request.
- Edit chapter sources in `_src/`. Rake generates the root chapter pages and `_data/book.yml`. See [Contributing.md](Contributing.md) for the build entry points.
- Treat the locally configured upstream checkout, its generated RDoc, and installed Ruby versions as read-only. You may inspect the checkout and run its corresponding installed Ruby. Ask the maintainer to refresh the checkout, rebuild Ruby, or regenerate RDoc when needed. Ask before installing gems for examples.
- Use upstream evidence to draft clear user-visible changes. Bring borderline inclusion and omission decisions to the maintainer, who owns the final editorial judgment.
