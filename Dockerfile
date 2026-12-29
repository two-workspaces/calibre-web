# linuxserver.io's Calibre-Web image, pinned. The wrapper only adds Railway glue:
# an empty Calibre library to seed the volume with, a first-boot setup that replaces the
# upstream default login (admin/admin123), a notice page instead of a crash loop, and a
# page-cache trimmer. Everything else is stock linuxserver.io behaviour (s6, PUID/PGID).
FROM linuxserver/calibre-web:0.6.28-ls416

# Calibre-Web's own empty library (schema only, no books) from the same release.
ADD --chmod=0644 https://raw.githubusercontent.com/janeczku/calibre-web/0.6.28/library/metadata.db /defaults/railway/metadata.db

COPY root/ /
RUN chmod 0755 /custom-cont-init.d/50-railway-setup /railway/* \
      /etc/s6-overlay/s6-rc.d/svc-calibre-web/run /etc/s6-overlay/s6-rc.d/svc-railway-trim/run

EXPOSE 8083
