# Colima Performance Optimizations

This document explains the performance optimizations applied to Colima for optimal Docker performance on macOS.

## Key Optimizations

### 1. VirtioFS Mount Type
- **Setting**: `mountType: virtiofs`
- **Benefit**: Significantly faster file I/O compared to 9p or sshfs
- **Requirement**: macOS 13+ with Apple Silicon or Intel with virtualization support

### 2. Virtualization Framework (vz)
- **Setting**: `vmType: vz`
- **Benefit**: Native macOS virtualization, better performance than QEMU
- **Requirement**: macOS 13+

### 3. Inotify Support
- **Setting**: `mountInotify: true`
- **Benefit**: Better file watching for hot-reload in development
- **Note**: Experimental but stable for most use cases

### 4. Docker Daemon Optimizations
The `docker:` section is written to the VM's `/etc/docker/daemon.json` as it
stands, so its keys sit directly under `docker:`, not under a nested `config:`
(which dockerd ignores).
- **Concurrent Operations**: Increased concurrent downloads/uploads to 10
- **Ulimits**: Containers may open 1,048,576 files; Docker's own default is 1024,
  which databases and file watchers run into. The entry needs `Name: nofile`
- **Logs**: `json-file`, rotated at 10 MB, three files kept
- **Storage**: left to Docker 29's default, the containerd image store

### 5. Network Optimizations
- **Host Addresses**: Enabled for better port forwarding
- **Address Assignment**: VM gets a reachable IP address

### 6. Resource Allocation
- **CPU**: 8 cores
- **Memory**: 16 GiB
- **Disk**: 200 GiB (Colima can grow a disk, never shrink it)

Sized for an 18-core, 48 GiB M5 Max: a database, its app servers and browser
tests in the VM at once, with most of the machine left to macOS. A 2 GiB VM had
Postgres killed for memory under a parallel end-to-end suite.

### 7. SSH Agent Forwarding
- **Setting**: `forwardAgent: true`
- **Benefit**: Seamless git operations with SSH keys

### 8. Rosetta Support
- **Setting**: `rosetta: true`
- **Benefit**: Better x86_64 emulation on Apple Silicon
- **Requirement**: Rosetta 2, which `install.sh` installs on Apple Silicon

## Applying Configuration

`install.sh` links `~/.colima/default/colima.yaml` to `configs/colima/colima.yaml`,
so this repository is the configuration. Colima writes the file back on every
start, through the link, in its own layout; the file here is kept in that
layout, so a start changes nothing. A setting changed with `colima start --cpu 6`
or similar lands in this repository, where `git diff` shows it.

A running VM keeps its settings until it restarts:
```bash
colima restart
```

## Verifying Optimizations

Check that optimizations are applied:
```bash
# Check status
colima status

# Verify VirtioFS
colima status | grep "mountType: virtiofs"

# Check Docker info
docker info
```

## Troubleshooting

### If VirtioFS is not available
- Ensure you're on macOS 13+
- For Intel Macs, virtualization must be enabled
- Fall back to 9p if needed: `mountType: 9p`

### Performance issues
- Adjust CPU/memory allocation based on your system
- Check Docker logs: `colima ssh -- sudo journalctl -u docker`
- Consider reducing concurrent operations if system is constrained

### File watching not working
- Disable mountInotify if causing issues
- Use polling-based watchers in your development tools

### `docker compose` or `docker buildx` not found
- Homebrew installs both as CLI plugins outside Docker's default search path
- `install.sh` adds `$(brew --prefix)/lib/docker/cli-plugins` to `cliPluginsExtraDirs` in `~/.docker/config.json`; add it by hand if that file was replaced since

## Additional Tips

1. **Registry Mirrors**: Add registry mirrors for faster image pulls
2. **Custom Mounts**: Mount only necessary directories to reduce overhead
3. **Provision Scripts**: Add commonly needed tools to the VM
4. **Environment Variables**: Set Docker-specific env vars for optimization

## References
- [Colima Documentation](https://github.com/abiosoft/colima)
- [Docker Performance Best Practices](https://docs.docker.com/config/containers/resource_constraints/)
- [macOS Virtualization Framework](https://developer.apple.com/documentation/virtualization)