# run locally

```
nix build .#nixosConfigurations.test.config.system.build.vm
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
