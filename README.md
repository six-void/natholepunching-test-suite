# run locally

```
nix build .#nixosConfigurations.router1.config.system.build.vm
nix build //this also works
```

# create vm

```
export QEMU_NET_OPTS="hostfwd=tcp::2221-:22"
result/bin/run-nixos-vm
```

# ssh into it

```
ssh -oUserKnownHostsFile=/dev/null -oStrictHostKeyChecking=no admin@localhost -p 2221
```

# References

* <https://gist.github.com/FlakM/0535b8aa7efec56906c5ab5e32580adf>
