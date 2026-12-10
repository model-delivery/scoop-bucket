# Scoop bucket for Model Delivery

Installs [`modelctl`](https://github.com/model-delivery/registry), a
self-hosted registry and Hugging Face mirror for AI models and datasets,
on Windows with [Scoop](https://scoop.sh).

```powershell
scoop bucket add model-delivery https://github.com/model-delivery/scoop-bucket
scoop install modelctl
```

Then start the registry; it prints an admin token on first start:

```powershell
modelctl serve
```

The [registry's README](https://github.com/model-delivery/registry#quick-start)
takes it from there. Problems with the registry itself belong in
[its issues](https://github.com/model-delivery/registry/issues); problems
with installing through Scoop belong here.

## What the manifest installs

The binary from the registry's
[release archives](https://github.com/model-delivery/registry/releases),
for 64-bit Intel/AMD and ARM, checked against the SHA-256 in that release's
`checksums.txt`. Nothing else is installed.

## How it stays current

A scheduled workflow asks GitHub for the registry's latest release. When
the manifest is behind, it writes the manifest for that version, installs
it with Scoop on Windows and runs it, and only then commits it. The
manifest is written by `scripts/update.sh`; do not edit it by hand.

## Working here

```bash
task check             # the script's test; no network, no Scoop
task update -- 0.5.0   # write the manifest for a released version
task scoop             # install it with Scoop and run it (Windows)
```

## Licence

Apache License 2.0. Copyright 2026 Spectrum Labs LLC.
