# My Public Keys

I sign files and git commits using an ed25519-sk key backed by a FIDO2 YubiKey. The private key never leaves the hardware.

## Keys

| Key | Purpose |
|-----|---------|
| `auth/yk-5c-nfc.pub` | SSH authentication — YubiKey 5C NFC |
| `auth/yk-5-nfc.pub` | SSH authentication — YubiKey 5 NFC |
| `sign/yk-5c-nfc.pub` | File & git commit signing — YubiKey 5C NFC |

## Verifying a signed file
*Instructions for UNIX based systems. Commands should be relativly the same on MacOS and \*Windows but may differ slightly, especially on Windows.*

```bash
curl -sO https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub
echo "mechemjack@gmail.com $(cat yk-5c-nfc.pub)" > allowed_signers
ssh-keygen -Y verify -f allowed_signers -I mechemjack@gmail.com -n file -s document.pdf.sig < document.pdf
```

A successful verification prints:

```
Good "file" signature for mechemjack@gmail.com with ED25519-SK key SHA256:...
```

`ED25519-SK` confirms the signature was made with a hardware security key.

## Verifying a git commit

```bash
curl -s https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub | \
  awk '{print "mechemjack@gmail.com " $0}' > /tmp/allowed_signers
git config gpg.ssh.allowedSignersFile /tmp/allowed_signers
git log --show-signature
```
