# Portable software CPU backend

kvikdos supports hosts without KVM through an embedded software 8086/80186 CPU
derived from XTulator. Linux can use hardware virtualization through KVM;
macOS and the in-process test harness use the software backend. DOS emulation,
loaders, filesystems, interrupt services, and process state are shared.

The portable `mini_kvm.h` structures provide the shared register/segment state
interface. Register order and interrupt-boundary constraints are documented in
[KEYNOTES.md](KEYNOTES.md); backend maintenance rules are in
[NOTES.md](NOTES.md).

## CPU core boundary

`cpu8086_run()` imports KVM-style register and segment state, executes until an
exit condition, and exports the resulting state. Its callbacks provide flat
guest memory, synthetic high-memory records, VGA text memory, and port I/O.
INT instructions use the guest IVT and reach HLT dispatch stubs just as they do
under KVM.

The XTulator core is GPLv2-compatible with kvikdos. Local adaptation removes
peripheral dependencies, maps register order explicitly, converts packed flags,
and makes the execution loop return on emulator exit conditions.

## Validation

`make test` runs the default `kvikdos` binary: KVM on Linux, software execution
on macOS. It does not automatically compare both backends or run consumer
harness suites. Backend changes need representative KVM/software comparisons
on Linux and the tests of each affected harness consumer.

The parent msdos build has its own Linux software-build rule to work around
portable KVM type conflicts. Use that rule for parent integration tests.
Hardware and full-system behavior belongs in a full-machine emulator.
