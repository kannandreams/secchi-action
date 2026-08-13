# Secchi Package Intelligence Action

Generate a [Secchi](https://github.com/kannandreams/secchi) Markdown package
report in GitHub Actions and publish it as a pull request comment.

Secchi helps maintainers inspect package health, adoption, release activity,
repository signals, dependencies, and security advisories from CI.

## Usage

```yaml
name: Secchi

on:
  pull_request:
    types: [opened, synchronize, reopened]

permissions:
  contents: read
  issues: write

jobs:
  secchi:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - uses: kannandreams/secchi-action@v1
        with:
          package: pypi:duckdb
```

The action writes the Markdown report to the job summary and, on pull request
events, creates or updates one PR comment. Re-runs update the existing comment
instead of creating a new one.

## Workspace project reports

If your repository has a `secchi.toml`, comment on a PR with a configured
project report:

```yaml
- uses: kannandreams/secchi-action@v1
  with:
    config: secchi.toml
    project: duckdb
```

## Inputs

| Input | Default | Description |
| --- | --- | --- |
| `package` | | Package name or `registry:name`, for example `duckdb` or `pypi:duckdb`. Required unless `project` is set. |
| `registry` | | Optional registry: `pypi`, `npm`, `crates.io`, `homebrew`, `go`, or `cran`. |
| `project` | | Project name from `secchi.toml`. When set, the action generates a project report. |
| `config` | `secchi.toml` | Path to Secchi workspace config. Used with `project`. |
| `secchi-spec` | `secchi` | Package spec passed to `uvx --from`. Use this to test a fork or unreleased branch. |
| `no-cache` | `false` | Bypass package, registry, GitHub, and advisory caches. |
| `security-no-cache` | `false` | Bypass only the OSV advisory cache. Ignored when `no-cache` is `true`. |
| `comment` | `true` | Create or update a PR comment when the workflow runs on `pull_request`. |
| `github-token` | `${{ github.token }}` | Token used to create or update the PR comment. |

## Outputs

| Output | Description |
| --- | --- |
| `report-path` | Path to the generated Markdown report. |

## Pull request comments and permissions

GitHub pull request comments use the issue comments API because every pull
request is also an issue. To let this action comment on pull requests, grant:

```yaml
permissions:
  contents: read
  issues: write
```

For pull requests from forks, GitHub may downgrade `GITHUB_TOKEN` to read-only
depending on repository settings. In that case the Secchi report still appears
in the job summary, but PR commenting may be skipped or fail. The comment step
is `continue-on-error` so token restrictions do not hide the generated report.

## Disable PR comments

```yaml
- uses: kannandreams/secchi-action@v1
  with:
    package: pypi:duckdb
    comment: "false"
```

## Test an unreleased Secchi branch

```yaml
- uses: kannandreams/secchi-action@v1
  with:
    package: pypi:duckdb
    secchi-spec: git+https://github.com/kannandreams/secchi@main
```

## Marketplace release checklist

1. Push this repository to a public GitHub repo such as
   `kannandreams/secchi-action`.
2. Create a release tag, for example `v1.0.0`.
3. Publish the GitHub release.
4. In the release UI, choose **Publish this Action to the GitHub Marketplace**.
5. Select an appropriate category and accept the Marketplace terms if prompted.
6. Move or retag the floating `v1` tag when publishing compatible updates.

## Local validation

```bash
bash -n scripts/run-secchi.sh
```

To test package mode locally from this action checkout:

```bash
INPUT_PACKAGE=pypi:duckdb \
INPUT_SECCHI_SPEC=secchi \
GITHUB_OUTPUT=/tmp/secchi-action-output \
scripts/run-secchi.sh
```

The generated report path is written to `$GITHUB_OUTPUT`.
