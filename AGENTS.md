# Working on these dotfiles

Files in this checkout may be symlinked into the active home directory.
Test installation with a temporary `HOME`. Test tmux configuration on a
separate server with its own socket.

## Before committing

- For user-facing changes, update affected guides and their existing translations.
- Run relevant checks from the root README. For documentation alone, verify
  changed commands and links. Report failures and gaps in coverage.
- Review `git diff --cached` for unrelated edits, credentials, private host
  details and personal data. Run `git diff --cached --check`.
- Confirm that `git var GIT_AUTHOR_IDENT` and `git var GIT_COMMITTER_IDENT`
  both show the intended personal identity.

Group changes by purpose with their tests and documentation. Use a short
English commit subject and bullets for details when needed.
