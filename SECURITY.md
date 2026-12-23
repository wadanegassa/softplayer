# Security Policy

SoftPlayer is an offline-first media player: it has no accounts, no backend and
no analytics, and it keeps your library data on your device. We still take
security seriously, and we appreciate responsible reports.

## Supported versions

Security fixes are made on the `main` branch and shipped in the next release of
the app on [Google Play](https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer).

| Version | Supported |
| --- | --- |
| Latest Play Store release / `main` | ✅ |
| Older releases | ❌ Please update to the latest version |

## Reporting a vulnerability

**Please do not open a public issue for security vulnerabilities.**

Instead, report it privately through GitHub:

1. Go to the repository's **[Security tab](https://github.com/wadanegassa/softplayer/security)**.
2. Click **Report a vulnerability** to open a private security advisory.

If private reporting is not available, contact the maintainer
[@wadanegassa](https://github.com/wadanegassa) privately on GitHub and ask for a
secure way to share the details.

Please include:

- a description of the issue and its impact,
- the app version and device / OS version you tested on,
- step-by-step instructions to reproduce it, or a proof of concept,
- any suggested fix, if you have one.

## What to expect

- We aim to acknowledge your report within **7 days**.
- We will keep you updated while we investigate and work on a fix.
- Once a fix is released, we are happy to credit you in the release notes,
  unless you prefer to stay anonymous.

## Scope

Examples of issues we are interested in:

- the app reading, sending or exposing data it should not,
- unsafe handling of files opened through "Open with" or shared to the app,
- crashes or code execution triggered by a crafted media, subtitle or lyrics file,
- problems with how local data (Hive storage, caches) is stored.

Out of scope: issues in third-party packages that are already publicly known
(please report those upstream), and problems that require a rooted or already
compromised device.
