# Deploy and Host Calibre-Web on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/new/template/calibre-web-ebooks?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=calibre-web)

[Calibre-Web](https://github.com/janeczku/calibre-web) is a web app for browsing, reading and downloading the ebooks in a Calibre library: search and filter by author, series, tag or language, read EPUB, PDF and comics in the browser, upload new books and edit their metadata and covers, keep shelves and reading status per user, and serve the library to ereader apps over OPDS or straight to a Kobo with its built-in sync. This template runs Calibre-Web 0.6.28 (the linuxserver.io image) on Railway with an empty library and your settings on a persistent volume, and an admin account set from your variables instead of upstream's default login.

## About Hosting Calibre-Web

Deploy, wait for the green check, and open the Railway domain. Sign in as `admin` with the generated `CALIBRE_ADMIN_PASSWORD`, which is on the service's Variables tab. The library is empty: click **Upload** in the top bar to add books (EPUB, PDF, MOBI, AZW3, CBZ and more), or copy an existing Calibre library onto the volume (see below).

**The default login is gone.** Upstream Calibre-Web starts with `admin` / `admin123`; this template sets the admin's name and password from `CALIBRE_ADMIN_USERNAME` and `CALIBRE_ADMIN_PASSWORD` before Calibre-Web first starts, and again on every start. To change the admin password, change the variable and redeploy; that is also the password reset.

**Your library and settings live on the volume at `/config`:** the Calibre library (books, covers and `metadata.db`) is `/config/books`, and Calibre-Web's users, shelves and settings are `/config/app.db`. Redeploys, restarts and upgrades keep them. Grow the volume in the service's settings as the library grows, and back it up with Railway's volume backups.

**An existing Calibre library:** stop using it in desktop Calibre, then replace the contents of `/config/books` with your library folder (the one holding `metadata.db`) using the Railway CLI, and restart the service. Calibre-Web reads it as it is.

**More users:** add them in Admin > Add New User, with the rights you want (download, upload, edit, delete). Sign-up from the login page and anonymous browsing are off; both can be turned on in Admin > Edit Basic Configuration > Feature Configuration.

**OPDS:** point your reader app (KOReader, Moon+ Reader, Librera, Panels, Chunky…) at `https://your-app.up.railway.app/opds` and sign in with a Calibre-Web user.

**Kobo sync:** turn it on in Admin > Edit Basic Configuration > Feature Configuration, then create a token in your user profile and follow Calibre-Web's Kobo instructions.

## Common Use Cases

- A private ebook library you can browse and read from any browser
- Serving your Calibre collection to phone and ereader apps over OPDS
- Syncing books and reading progress to a Kobo without a cable
- A shared library for a family, book club or classroom, with per-user shelves and rights
- Keeping comics and PDFs in one searchable place with covers and metadata

## Dependencies for Calibre-Web Hosting

- None. One service with one volume; Calibre-Web and the Calibre library both use SQLite on the volume.

### Deployment Dependencies

- [Calibre-Web on GitHub](https://github.com/janeczku/calibre-web)
- [Calibre-Web wiki](https://github.com/janeczku/calibre-web/wiki)
- [linuxserver.io Calibre-Web image](https://github.com/linuxserver/docker-calibre-web)
- [Template source](https://github.com/two-workspaces/calibre-web)

### Implementation Details

- **Admin:** `CALIBRE_ADMIN_USERNAME` (default `admin`) and `CALIBRE_ADMIN_PASSWORD` (generated) are applied to the admin account on every start. The username may use letters, digits and `. _ @ -`.
- **Login protection:** Calibre-Web allows 3 failed logins a minute and 40 a day per username. Because the admin username is known by default, a stranger guessing at it can lock the admin out for the day; choose your own `CALIBRE_ADMIN_USERNAME` to avoid that.
- **First boot:** the template seeds an empty Calibre library (Calibre-Web's own empty `metadata.db`, with a fresh library id) and turns uploads on. Session protection is set to "basic", because Railway's edge reaches the service from changing addresses and "strong" would sign users out; you can change it in the basic configuration.
- **Not included:** ebook conversion (Calibre's `ebook-convert`) is not in the image, so "Convert" is unavailable; uploading, reading and downloading in each book's own format all work. Sending books to an ereader by email needs an SMTP server, and Railway only allows outbound SMTP on the Pro plan; use an email API provider's SMTP relay on Pro, or download/OPDS instead.
- **Never crash-looping:** if a variable is wrong (an empty or short password, a bad username) or Calibre-Web stops within a minute of starting, the service shows a "Calibre-Web is not running" page and the deploy logs say what to fix.
- **Memory:** Calibre-Web idles around 100–150 MB. Linux keeps uploaded and read books in its page cache, which Railway counts as the service's memory, so the template drops that cache every 15 minutes.
- **Healthcheck:** `/login`.
- **Image:** `linuxserver/calibre-web:0.6.28-ls414`, pinned, plus a small first-boot script. Runs as linuxserver's `abc` user (uid 911) like upstream.

## Why Deploy Calibre-Web on Railway?

Railway is a singular platform to deploy your infrastructure stack. Railway will host your infrastructure so you don't have to deal with configuration, while allowing you to vertically and horizontally scale it.

By deploying Calibre-Web on Railway, you are one step closer to supporting a complete full-stack application with minimal burden. Host your servers, databases, AI agents, and more on Railway.
