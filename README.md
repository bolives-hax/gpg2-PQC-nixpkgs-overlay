

# binary compilation: 

there are also releases, since everything there is statically build they should work on nearly every
linux system including android(i.e Termux[tested] or other terminal emulators).

## Native compiliation

> [!Note]
> Everything was compiled on an aarch64 host running Nix (not NixOS) (with sandboxing disabled)

### to just build gnupg for your current architecture (dynamically linked)
```sh
nix build .#
```
> [!Note]
> as for now this can't statically compile gpg with Tpm2Tss support, thus all static builds
> will have that disabled

### to just build gnupg for your current architecture (statically linked)
```sh
nix build .#gpg-static-no-tpm
```

## Cross compilation

This allows you to compile this package with the assumption in mind that it
will run on an architecture different from what you are currently on when
executing nix build. Such as building an aarch64 binary to run it on certain arm
machines while you are on x86 or the other way around. Nix hax extensive cross compiliation
support and can very likely target many many more (even somewhat niche) architectures. Feel
free to give it a try by adding them to `flake.nix`

> [!Note]
> Cross compilation may take a long time, so far only aarch64 to [ x86_64, s390x , riscv64 ] were tested and confirmed to build. But riscv64 hasn't been actually run yet to confirm

### cross compile gpg for x86_64 (dynamically linked) 
```sh
nix build .#cross-gpg-x86_64
```

### cross compile gpg for x86_64 (statically linked)
```sh
nix build .#cross-gpg-x86_64-static
```
### cross compile gpg for aarch64 (statically linked)
```sh
nix build .#cross-gpg-aarch64-static
```

### cross compile gpg for riscv64 (statically linked)
```sh
nix build .#cross-gpg-riscv64-static
```

### cross compile gpg for s390 (statically linked)

(cross compiliation on nix is awesome!)
```sh
nix build .#cross-gpg-s390x-minimal-static
```
