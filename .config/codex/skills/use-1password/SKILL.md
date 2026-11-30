---
name: use-1password
description: Use the 1Password op CLI for authentication, secret references, runtime injection, templates, and credential-backed command execution without exposing secret values. Trigger when Codex needs a password, token, API key, SSH material, or other secret stored in 1Password, or needs to diagnose op CLI readiness.
---

# Use 1Password CLI

Use `op` as a secret broker. Keep secret values out of chat, command arguments, logs, files, source code, and tool output. Prefer passing `op://` references to `op run` or `op inject` rather than reading values into the agent context.

## Establish readiness

1. Run `op --version`.
2. Determine the configured authentication mode without printing tokens:
   - Service account when `OP_SERVICE_ACCOUNT_TOKEN` is set.
   - Desktop integration when the 1Password app is running, unlocked, and CLI integration is enabled.
   - Standalone sign-in otherwise.
3. Run `op whoami` directly. It may trigger a local 1Password approval prompt.
4. If several accounts are configured, resolve the intended account and use `--account` or `OP_ACCOUNT`.
5. Never ask the user to paste a password, secret key, session token, or one-time code into chat.

On macOS with desktop integration, run `op` directly rather than through tmux. If the CLI cannot connect, ask the user to open and unlock 1Password and enable **Settings > Developer > Integrate with 1Password CLI**.

## Inject secrets without exposing them

Prefer an environment file containing only secret references:

```dotenv
API_TOKEN=op://Vault/Item/token
DATABASE_URL=op://Vault/Database/connection-string
```

Then execute the consumer directly:

```bash
op run --env-file=./secrets.env -- command arg1 arg2
```

For configuration templates, keep only references in the template and inject at runtime where possible:

```text
token: {{ op://Vault/Item/token }}
```

```bash
op inject --in-file config.tpl
```

Avoid `op read` when the value would appear in command output. Use it only when the user explicitly requests a secret value and disclosure is necessary, then minimize exposure and never repeat the value in the response.

## Guardrails

- Do not export refresh tokens, service-account tokens, session tokens, or vault contents.
- Do not run commands with verbose tracing, shell `set -x`, or debug logging while secrets are injected.
- Do not pass secret values as command-line arguments because process listings and shell history may expose them.
- Do not write resolved secrets to `.env`, config files, temporary files, clipboard, or source control.
- Do not use `op run --no-masking`.
- Keep least privilege: resolve the narrowest vault, item, and field required for the task.
- Treat item titles and fields as private metadata; do not list whole vaults when a known reference is sufficient.
- Pause for user approval when 1Password requests local authorization. Do not retry repeatedly or change auth modes without direction.
- After the command, report only success, failure, and non-secret diagnostics. Redact any accidental secret-bearing output.

Use `op <command> --help` as the authoritative reference for the installed CLI version.
