# apis-postman

Postman collections used in the support-playbook, exported as `.json`
(Collection v2.1 format) for versioning in Git.

## Install Postman (this Policorp laptop)

This laptop is **Debian 13 (Policorp OEM)**, not Ubuntu, and Snap is not
installed (`snapd` inactive) — so Postman was installed via Flatpak
(Flathub, no `sudo`), which is the official desktop app and exports `.json` the same way:

```bash
flatpak install -y --user flathub com.getpostman.Postman
flatpak run com.getpostman.Postman   # or from the app menu: "Postman"
```

> The `sudo snap install postman` command only applies on Ubuntu with Snap enabled.

## First access — no account

1. Open Postman.
2. On the login screen, click **Continue without an account** /
   **Skip and go to the app** (footer) — no account needed.

## Export a collection into this folder

1. In Postman: **⋯** button next to the collection → **Export**.
2. Format: **Collection v2.1 (JSON)**.
3. Save here, e.g.: `apis-postman/my-api.collection.json`.
4. Check in Git: `git status` should show the new `.json`.

## 01-API-Status-Troubleshooting

File: [`01-api-status-collection.json`](01-api-status-collection.json) (also copied to `~/Documentos/` for GUI import)
(Collection v2.1, 4 requests — Request 2 is split into 2a/2b to cover both cases).

| Request | Method / URL | Expected |
|---|---|---|
| 1 — Baseline | `GET https://httpbin.org/get?client=enterprise_test` | 200 OK |
| 2a — No token | `GET https://httpbin.org/bearer` | 401 Unauthorized |
| 2b — Bearer `token_teste_123` | `GET https://httpbin.org/bearer` (Authorization tab → Bearer) | 200 OK |
| 3 — Rate limit | `GET https://httpbin.org/status/429` | 429 Too Many Requests |

Verified via Newman on 2026-12-15 (equivalent to Send in the GUI):

```
GET https://httpbin.org/get?client=enterprise_test [200 OK, 680ms]
GET https://httpbin.org/bearer [401 Unauthorized, 280ms]          (no token)
GET https://httpbin.org/bearer [200 OK, 203ms]                    (Bearer token_teste_123)
GET https://httpbin.org/status/429 [429 Too Many Requests, 195ms]
```

Request 1 response Headers tab: `Content-Type: application/json`,
`Date: Tue, 15 Dec 2026 11:57:00 GMT`. On 2a, `WWW-Authenticate: Bearer` signals
the auth failure.

How to use:

- **Newman (CLI, no GUI):**
  `npx -y newman run apis-postman/01-api-status-collection.json`
- **Postman (GUI):** Import → drag/select the `.json` file → Send each request.
  To reproduce the 401 on 2b, delete the token in the Authorization tab and click Send.

> 401 means authentication failure (probably a login failure).
> 2xx means the request was successful.