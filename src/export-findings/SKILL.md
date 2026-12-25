---
name: export-findings
description: Use when exporting findings from a code review or interactive coding session as a Markdown report with permanent links to the inspected code.
---

# Export Findings

Export findings in a Markdown file that readers can use after the checkout moves on to later commits. Link each code reference to the inspected commit, file, and line range.

## 1. Identify the inspected revision

- Use the repository root and the commit that contains the code being described.
- Get the full commit hash with `git rev-parse HEAD` when the inspected code matches `HEAD`.
- Check whether the relevant file has uncommitted changes with `git status --short -- <path>`. A link to `HEAD` does not represent uncommitted content. If the finding depends on such content, state that it is uncommitted and do not claim a permanent link identifies it.
- Use repository-relative file paths and the smallest line range that supports the finding. Confirm the lines exist at the selected commit.

## 2. Build permanent links

- Read the fetch URL for `origin` with `git remote get-url origin`. Use the remote repository URL as the basis for links; do not use a local filesystem path.
- Convert SSH remotes such as `git@github.com:owner/repo.git` and HTTPS remotes to the corresponding HTTPS web URL. Remove a trailing `.git`.
- For GitHub, format links as `https://github.com/<owner>/<repo>/blob/<full-commit>/<path>#L<start>-L<end>`.
- For GitLab, format links as `https://<host>/<owner>/<repo>/-/blob/<full-commit>/<path>#L<start>-<end>`.
- Preserve nested group paths for GitLab. URL-encode path characters when required by the host.
- If `origin` is absent or the host format is unknown, do not guess a web URL. Include the full commit, repository-relative path, and line range as plain text and note that a permalink could not be generated.

## 3. Write the report

- Create the `.md` report in `~/Downloads` unless the user specifies another destination.
- Make the filename from the conversation topic: use lowercase ASCII letters and digits, separate words with hyphens, remove punctuation, and use `.md`. Keep it short and descriptive. If the topic is unclear, use `findings.md`.
- Start with a title and a table of contents linking to each finding heading. Keep the report readable when there is only one finding.
- Give each finding a concise heading, a short description of the observed behavior and impact, and a permanent link to the relevant code. Include a short excerpt only when it helps explain the finding.
- Keep observations distinct from inferred causes. Do not invent severity, behavior, commit identity, or line references that were not established in the session or repository.
- Add a brief revision note with the commit hash used for the links.

## 4. Review the export

- Check that the Markdown structure and table-of-contents anchors match.
- Check that every linked path and line range corresponds to the selected commit.
- Check that the report filename contains only ASCII characters and no spaces.
- After saving the report, tell the user its full file path.
