# gtm-tool-finder-action

A GitHub Action that searches the public [OneGTMLab GTM tool directory](https://www.onegtmlab.dev/tool-directory)
through the free [GTM Tool Finder API](https://gtm-tool-finder-api.jaizendra.workers.dev): API reviews of sales and
marketing tools, head-to-head comparisons and glossary terms. No API key, no secrets. Runs on any runner that has `bash`,
`curl` and `jq` (all GitHub-hosted runners do).

## Use

```yaml
steps:
  - id: finder
    uses: jaizendra-netizen/gtm-tool-finder-action@main
    with:
      query: enrichment      # words that must all appear in name or description
      kind: tool             # tool | category | comparison | glossary (empty = all)
      category: ""           # category slug, for example crm
      limit: "5"             # 1 to 100
  - run: echo "${{ steps.finder.outputs.first-url }} (${{ steps.finder.outputs.total }} matches)"
```

## Outputs

| Output | Meaning |
|---|---|
| `total` | matching entries in the directory |
| `count` | entries returned by this call |
| `results` | JSON array of the entries (`id`, `name`, `kind`, `category`, `url`, `description`) |
| `first-url` | URL of the first entry on onegtmlab.dev, empty if none |

The matching entries are also printed to the step log.

## Test

`.github/workflows/test.yml` runs the action against the live API on every push. Locally:

```bash
IN_QUERY=attio IN_KIND=tool IN_LIMIT=3 ./search.sh
```

Built by [OneGTMLab](https://www.onegtmlab.dev), a GTM engineering agency. MIT licensed.
