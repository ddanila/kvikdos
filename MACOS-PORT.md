# Portable software CPU backend

kvikdos supports hosts without KVM through an embedded software 8086/80186 CPU
derived from XTulator. Linux can use hardware virtualization through KVM;
macOS and the in-process test harness use the software backend. DOS emulation,
loaders, filesystems, interrupt services, and process state are shared.

## Architecture

```text
DOS program
    |
    +-- KVM backend (`USE_KVM`)
    |       hardware real-mode execution and KVM exits
    |
    +-- software backend
            XTulator instruction core through `cpu8086.c`
            equivalent HLT, I/O, MMIO, and interrupt exits
    |
common kvikdos DOS services in `kvikdos.c`
```

The portable `mini_kvm.h` structures are the common state interface. On Linux
they match the KVM ABI; on other hosts they are ordinary C structures. This
keeps the large DOS-service layer independent of the execution backend.

## CPU core boundary

`cpu8086_run()` imports KVM-style register and segment state, executes until an
exit condition, and exports the resulting state. Its callbacks provide flat
guest memory, synthetic high-memory records, VGA text memory, and port I/O.
INT instructions use the guest IVT and reach HLT dispatch stubs just as they do
under KVM.

The XTulator core is GPLv2-compatible with kvikdos. Local adaptation removes
peripheral dependencies, maps register order explicitly, converts packed flags,
and makes the execution loop return on emulator exit conditions.

## Portability boundary

Use `USE_KVM` for backend behavior. Use host macros only around real operating
system differences such as mmap flags, xattr APIs, and KVM headers/ioctls.
`MAP_NORESERVE` is optional on macOS; anonymous mapping and `madvise` behavior
must be selected portably.

The software backend is not merely a fallback binary launcher. It supports the
video buffer, BIOS data area, timer behavior, DOS interrupt flow, nested process
execution, and instruction coverage used by the test harness.

## Validation

`make test` exercises the software CPU on every host. On Linux, backend changes
should additionally compare representative programs under KVM and software
execution. Parent-project integration verifies the exact DOS command behavior
for which kvikdos is used; hardware and full-system behavior remains QEMU's
responsibility.
