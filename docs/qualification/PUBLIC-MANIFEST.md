# Public source manifest

This public tree is a sanitized representation of FORGE. Original private
history was not copied.

| Item | Identifier |
|---|---|
| Original qualified source revision | `25f8f2637fc817ff8c5a96bbc068edd5a54e896b` |
| Original signed tag | `v1.0.0` |
| Original tag object | `59b7acb9107a2398fa4bb5df27cfbdff2e6c9411` |
| Original tag target | `aa76c7c6dbebfdedbd545bcad7e7e15be6d66528` |
| Corrected private maintenance revision | `dc43c7447deee316c203a25b70c327978a961290` |
| Initial sanitized public source revision | `dd850e6511d3cd941fcd6f6137c8c9a6979abe8c` |
| Public qualification revision | `ad1d7ac58334978cb3e02c6dfac9739024744cd8` |
| Public record revision | `975d6cfb65cf5a801a85d3723afb6cc090b3d481` |

## Material differences

From original qualified source to corrected maintenance revision:

- RPM artifact selection uses package metadata instead of pathname filtering
- Regression coverage for checkout paths containing `src`, `source`, spaces,
  and nested directories
- Makefile quoting for space-containing checkouts
- CI runs the RPM artifact-selection regression
- Release workflow dispatch input is passed through the environment

From corrected maintenance revision to public qualification revision:

- Private paths, hostnames, usernames, SSH aliases, and capacity inventories
  generalized
- Public README, governance, licensing proposal, and qualification documents
- Newly generated public Git history with a GitHub noreply address
- Executable modes restored after export
- Local repository `file://` URLs encoded for spaced checkout paths
- DNF qualification public key copied to an unspaced path before repo checks
- Checkout credentials persistence disabled in GitHub Actions

The original signed `v1.0.0` tag remains unmoved in the private repository.
