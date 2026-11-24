# screenshots/ (raw, never committed)

Everything in this folder except this README is gitignored (ADR-033). Raw portal and console screenshots can show
subscription IDs, public IPs and email addresses, and the leak check can't read text inside images.

## Naming
One folder per session, with the same name as its journal entry in `docs/journal/`
(`YYYY-MM-DD-NN-phaseN-<topic>`, NN = session number). Files are named
`NN-<topic>-<what>.png`: `NN` is the time order within the session, the words say what the screenshot shows.
`-error` / `-warning` mark failures and portal warnings.

```
screenshots/2026-11-23-05-phase1-gw01-build/28-gw01-nic-edit-ip-static.png
screenshots/2026-11-23-05-phase1-gw01-build/03-tailnet-policy-save-error.png
```

- File names are public-safe words only: no IDs, emails, company, tailnet or people's names (they appear in chat and
  guide drafts).
- **New screenshots:** just paste them into the chat. At `/session-end` Claude saves them unchanged into the session's
  folder ([`scripts/extract-session-screenshots.sh`](../scripts/extract-session-screenshots.sh)) and renames them.
- Screenshots taken but not pasted: copy them in from Windows (`Pictures\Screenshots`) by hand.

## Using one in a guide
1. Pick only the screenshots the guide needs.
2. Crop or blur subscription IDs, tenant names, public IPs, emails and tailnet names.
3. Copy the result to `docs/images/<guide>/` and check it by eye.
4. The leak check lists every staged image in `docs/images/` as a reminder; it blocks images anywhere else.
