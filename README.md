# Gopass for Omarchy

A minimal bar widget for [gopass](https://github.com/gopasspw/gopass): click the padlock to copy, generate, or add a password.

- **Copy**: type an entry path (matching entries are suggested), press Enter or *Copy*. The password goes to the clipboard and is cleared by gopass after its usual timeout.
- **Generate**: type a new path, click *Generate*. A 24-character password is created and copied.
- **Add**: type a new path and the password in the second field, click *Add* or press Enter.

*Generate* and *Add* refuse a path that already exists, so a secret is never overwritten. A notification confirms each action.

## Requirements

- Omarchy (Quattro shell)
- `gopass`, already initialised with a working GPG / age setup and a graphical pinentry

## Install

```bash
omarchy plugin add https://github.com/SonOfMaaJo/omarchy-gopass --enable
```

## Remove

```bash
omarchy plugin remove sonofmaajo.gopass
```

## Notes

The secret to add is passed to `gopass insert` through standard input via an environment variable, never on the command line. Entry names starting with `-` are rejected.

## License

MIT
