# My Public Keys

I sign files and git commits using an ed25519-sk key stored on a FIDO2 security key, so the private key never leaves the key.

## Keys

| Key                  | Purpose                          |
| -------------------- | -------------------------------- |
| `auth/yk-5c-nfc.pub` | SSH auth                         |
| `auth/yk-5-nfc.pub`  | SSH auth                         |
| `sign/yk-5c-nfc.pub` | Git commit signing, file signing |

## Verifying a signed file

_Instructions for UNIX based systems. Commands should be relatively the same on MacOS and Windows but **may differ slightly**, especially on Windows._

#### The first two commands download my public key from this repo using curl and create temporary "allowed_signers". Or you can copy my key from [this file](https://github.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub) which is stored on this repo in the directory `sign/yk-5c-nfc.pub` and paste the key into a file yourself.

```
curl -sO https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub
echo "mechemjack@gmail.com $(cat yk-5c-nfc.pub)" > allowed_signers
ssh-keygen -Y verify -f allowed_signers -I mechemjack@gmail.com -n file -s document.pdf.sig < document.pdf
```

Successful verification:

```
Good "file" signature for mechemjack@gmail.com with ED25519-SK key SHA256:...
```

ED25519-SK confirms the signature was made with a hardware security key.

## Verifying a git commit

```
curl -s https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub | \
  awk '{print "mechemjack@gmail.com " $0}' > /tmp/allowed_signers
git config gpg.ssh.allowedSignersFile /tmp/allowed_signers
git log --show-signature
```
