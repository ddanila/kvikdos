# Maintenance direction

The custom branch already provides the software CPU backend, text-mode video
state, deterministic test harness, instruction coverage, and in-place child
process execution needed by its current consumers. Completed implementation
history is available from Git rather than retained as task diaries.

Future work should focus on:

- correctness fixes backed by minimal DOS fixtures and host-side assertions;
- parity between KVM and software backends;
- deterministic, thread-safe harness APIs for consumers that need screen,
  keyboard, process, or coverage observation;
- DOS filesystem and process semantics required by real programs, without
  weakening strict mode globally;
- performance improvements that preserve instruction and interrupt behavior.

Compatibility additions should model a documented DOS contract, not a single
application byte patch unless no general behavior exists. Keep the normal
emulator small: hardware-heavy or full-system scenarios belong in QEMU.

Every completed change must pass kvikdos `make test`, be pushed to
`ddanila/kvikdos:custom`, and be validated again by each parent repository
before its submodule pin advances.
