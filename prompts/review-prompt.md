# Pre-Push Semantic Privacy Review Prompt

Run the following prompt against your staged diff (`git diff --cached` or `git diff origin/main...HEAD`) before pushing any public branch or PR:

```markdown
You are performing a strict pre-push semantic privacy audit for a public GitHub repository.
Inspect every added or modified line in the diff below (`git diff origin/main...HEAD`) and answer:

1. Are there any real human chat messages, customer quotes, personal stories, or real bug-report transcripts copied verbatim into tests, fixtures, mocks, or comments?
2. Are there any non-placeholder URLs (especially social profile links, shorteners, internal dashboards, cloud docs, webhook URLs, or personal domains) that are not `localhost` / `127.0.0.1` / `example.com` / official public docs?
3. Are there any device serial numbers, MAC addresses, DIDs, LAN/WAN IP addresses, personal usernames, or real employee/collaborator names?
4. Do any screenshots or assets expose browser tabs, account avatars/emails, system paths, or EXIF metadata?

Output every suspect `file:line` with exact reasoning and a sanitized placeholder replacement. Do NOT approve push until all items are resolved or explicitly justified.
```
