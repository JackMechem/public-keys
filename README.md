# My Public Keys

I sign files and git commits using an ed25519-sk key stored on an FIDO2 security key, so the private key never leaves the key.

## Keys

| Key                  | Purpose                          |
| -------------------- | -------------------------------- |
| `auth/yk-5c-nfc.pub` | SSH auth                         |
| `auth/yk-5-nfc.pub`  | SSH auth                         |
| `sign/yk-5c-nfc.pub` | Git commit signing, file signing |

## Verifying a signed file

### Linux / macOS: Single Command

Replace `document.pdf` with the file you want to verify. The signature file defaults to `<file>.sig`.

```
curl -fsSL https://raw.githubusercontent.com/JackMechem/public-keys/main/verify.sh | bash -s -- document.pdf
```

### Linux / macOS: Manual

```
curl -fsSL https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub -o yk-5c-nfc.pub
echo "mechemjack@gmail.com $(cat yk-5c-nfc.pub)" > allowed_signers
ssh-keygen -Y verify -f allowed_signers -I mechemjack@gmail.com -n file -s document.pdf.sig < document.pdf
```

### Windows: Single Command

#### :warning: Run in **cmd.exe, not PowerShell**.

Requires Windows 10 or 11 (OpenSSH and curl built in). 

Replace `document.pdf` with the file you want to verify. The signature file defaults to `<file>.sig`.

```
curl -fsSL https://raw.githubusercontent.com/JackMechem/public-keys/main/verify.bat -o "%TEMP%\verify.bat" && cmd /c "%TEMP%\verify.bat" document.pdf
```

### Windows: Manual *(cmd.exe)*

```
curl -fsSL https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub -o yk-5c-nfc.pub
for /f "delims=" %i in (yk-5c-nfc.pub) do echo mechemjack@gmail.com %i > allowed_signers
ssh-keygen -Y verify -f allowed_signers -I mechemjack@gmail.com -n file -s document.pdf.sig < document.pdf
```

### Successful verification output

```
Good "file" signature for mechemjack@gmail.com with ED25519-SK key SHA256:...
```

`ED25519-SK` confirms the signature was made with a hardware security key.

## Verifying a git commit

### Linux / macOS

```
curl -fsSL https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub | \
  awk '{print "mechemjack@gmail.com " $0}' > /tmp/allowed_signers
git config gpg.ssh.allowedSignersFile /tmp/allowed_signers
git log --show-signature
```

### Windows (cmd.exe)

```
curl -fsSL https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub -o yk-5c-nfc.pub
for /f "delims=" %i in (yk-5c-nfc.pub) do echo mechemjack@gmail.com %i > allowed_signers
git config gpg.ssh.allowedSignersFile allowed_signers
git log --show-signature
```
