# void linux (musl) setup

personal setup script & dotfiles maintaining repositry for void linux (musl).

meant to be used on a fresh installation, with my own preferences, packages, dotfiles and system configuration.

### what it does
- installs packages i use
- downloads & maintains my configs and dotfiles
- sets up my graphical environment(s)
- enables selected services
- downloads packages

### usage

run as a regular user with sudo access:

```sh
chmod +x install.sh
./install.sh
```

there are some overwrites and assumptions.

this is my personal setup, not meant for general usage.

### encrypt & dencrypt data

encrypt - `gpg --symmetric myfile.txt`
decrypt - `gpg --output myfile.txt --decrypt myfile.txt.gpg`
