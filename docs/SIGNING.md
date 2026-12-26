# Sora Release Signing Guide

Sora uses a permanent Android release signing identity so future updates (`v0.1.x` and beyond) install cleanly over previous releases without requiring uninstallation.

## GitHub Actions Secrets

Configure the following encrypted secrets under **Repository Settings → Secrets and variables → Actions**:

| Secret | Description |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded `.jks` or `.keystore` file (`base64 -w0 sora-release.jks`) |
| `ANDROID_KEYSTORE_PASSWORD` | Password for the keystore |
| `ANDROID_KEY_ALIAS` | Key alias inside the keystore (e.g. `sora`) |
| `ANDROID_KEY_PASSWORD` | Password for the key alias |

## Generating a Permanent Keystore Locally

```bash
keytool -genkeypair -v \
  -keystore sora-release.jks \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -alias sora \
  -dname "CN=Sora, O=Sora, L=Unknown, ST=Unknown, C=US"
```

Verify the SHA-256 certificate fingerprint and record it safely:

```bash
keytool -list -v -keystore sora-release.jks -alias sora
```

Encode for GitHub Secrets (never commit `sora-release.jks` to Git):

```bash
base64 -w0 sora-release.jks
```

## Key Backup & Rotation

- Keep an offline encrypted backup of `sora-release.jks` and its passwords.
- Never regenerate a new release key per build — Android rejects updates signed with a different certificate.
- If a key is ever compromised, a new signing key requires a coordinated migration notice to users.
