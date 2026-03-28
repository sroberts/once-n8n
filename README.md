# once-n8n

[n8n](https://n8n.io) workflow automation, packaged for [Once](https://github.com/basecamp/once).

## Once Compatibility

This image satisfies all Once requirements:

| Requirement | Implementation |
|---|---|
| HTTP on port 80 | `N8N_PORT=80` |
| Health check at `/up` | `N8N_ENDPOINT_HEALTH=/up` |
| Persistent data in `/storage` | `N8N_USER_FOLDER=/storage` + symlink |
| Pre-backup hook | SQLite online backup via `sqlite3 .backup` |
| Post-restore hook | Copies backup snapshot into place |

## Build

```sh
docker build -t once-n8n .
```

## Run Locally (without Once)

```sh
docker run -d \
  -p 80:80 \
  -v n8n_storage:/storage \
  --name once-n8n \
  once-n8n
```

## Environment Variables

n8n supports [many configuration options](https://docs.n8n.io/hosting/configuration/environment-variables/) via environment variables. Key ones for Once:

- `N8N_ENCRYPTION_KEY` — set once and never change, or credentials become unreadable
- `GENERIC_TIMEZONE` — e.g. `America/New_York`
- `N8N_HOST` — your hostname (set automatically by Once)
- `N8N_PROTOCOL` — `https` (default when Once manages SSL)

Once also provides these automatically:
- `SECRET_KEY_BASE`
- `SMTP_*` variables for email
