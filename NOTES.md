# Development guidelines

These rules apply to the `ddanila/kvikdos` fork.

## Workflow

- Custom work belongs on `custom` and is pushed to `origin/custom`.
- `master` is reserved for synchronization with the upstream repository.
- Do not send issues, branches, or pull requests upstream without explicit
  owner permission.
- Parent repositories pin an exact custom commit as a submodule.

## Backends

Backend selection uses `USE_KVM`, not the host operating-system macro. Linux
normally builds the KVM backend; macOS and the deterministic test harness use
the software CPU. Use `__linux__` only for genuinely OS-specific APIs such as
extended attributes or `madvise` behavior.

Behavior implemented in both backends must remain equivalent. In particular,
synthetic high-memory DOS structures are served by the KVM MMIO path in
`kvikdos.c` and directly by `cpu8086.c`. The software CPU can complete a
multi-byte instruction in one execution call, so it must return actual bytes
rather than merely queueing an MMIO exit.

## Compatibility modes

Default mode is strict: MCB structure and filename rules are enforced.
`--azzy` exists for programs that deliberately manage unusual MCB layouts or
filenames. Do not hide an emulator-created inconsistency behind `--azzy`; fix
such defects for both modes.

## Test harness

`test_harness.c` includes `kvikdos.c` with `KVIKDOS_TEST` and always uses the
software CPU. It exposes text-mode cells, keyboard injection, process state,
and instruction coverage for deterministic in-process tests. Consumer projects
link and test the harness separately; `make test` runs CLI fixtures in strict
and permissive modes. See [MACOS-PORT.md](MACOS-PORT.md) for backend coverage.

Build products such as `kvikdos`, `kvikdos-soft`, object files, and generated
COM fixtures are ignored and must not be committed.
