# Maintenance direction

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

Follow [NOTES.md](NOTES.md) for workflow and
[MACOS-PORT.md](MACOS-PORT.md) for backend validation. Advance a parent pin only
after the custom commit is available and parent integration tests pass.
