# presentation: Hugo Source

This folder is the Hugo source of the documentation and portfolio site. In a finished submission, copy the
**contents** of this folder into the **root** of your `yourusername.github.io` repository (so `hugo.toml` and
`.github/workflows/hugo.yml` are at that repository's root), and keep the same files here in your Canvas ZIP **without leading dots** (`github/`, `gitignore`). Rename them to `.github/` and `.gitignore` only in that repository. The pages here illustrate the **format**: they describe the
`students` / `courses` example domain, which you must not use.

## What to Take from the Module 3 Examples (and Cite)

| Need | Take it from | Put it here |
|---|---|---|
| Page templates | `2_Hugo/my-portfolio/layouts/` | `layouts/` |
| Styles and archetype | `2_Hugo/my-portfolio/static/css/`, `archetypes/` | `static/css/`, `archetypes/` |
| Workflow | `3_Github_io/3_Github_io_Hugo_Deployment/workflows/hugo.yml` | `github/workflows/hugo.yml` |
| Ignore file | `3_Github_io/3_Github_io_Hugo_Deployment/gitignore` | `gitignore` |

These files are not included in this example. Screenshots go in `static/images/`.

## Converting Project 1 Marp Slides to Hugo Pages

| In the Project 1 Marp file | In the Hugo page |
|---|---|
| `marp: true`, `theme`, `paginate` front matter | Hugo front matter: `title`, `date`, `description`, `draft: false` |
| `---` between slides | A `##` heading for each slide topic |
| Slide title (`## ...`) | Keep it as a section heading |
| `![](nginx_screenshot.png)` | `![Description](/images/...)` with the file in `static/images/` |
| `localhost:8080`, `/students` | `localhost:8000`, `/api/students` |
| Fixed token `secret-token-123` | Log in with `POST /api/login`, then use the returned token |
| NGINX with PHP-FPM on your computer | Three containers started by `bash setup.sh` |

Use `draft: false` (or omit `draft`) and use a date that is today or earlier. Hugo normally excludes draft and future-dated pages from `hugo --minify`.

Check every command and URL against your running Laravel project. Do not publish a command that you have not run.

## Build and Preview (from this folder)

```bash
hugo server -D     # preview, including drafts
hugo --minify      # build exactly what is published (no drafts)
```
