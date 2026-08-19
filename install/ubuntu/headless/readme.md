# Headless-only install scripts

Scripts here run only when the generated config has `headless: true`. Proxy them
from `.chezmoiscripts/ubuntu/` guarded with
`{{- if and (eq .os_distro "linux-ubuntu") .headless -}}`, mirroring how the
desktop-only proxies guard on `(not .headless)`.
