# Maintainer notes

## Register representation

`struct kvm_regs` stores general registers in KVM ABI field order:

```text
AX BX CX DX SI DI SP BP
```

x86 instruction encodings use:

```text
AX CX DX BX SP BP SI DI
```

Never index KVM fields with an instruction register number. The software CPU's
XTulator register array uses encoding order, so entry and exit synchronization
must use the explicit mapping. Flags likewise require conversion between
XTulator's individual bytes and packed `rflags`.

## Interrupt dispatch

The interrupt vector table points at HLT stubs in `INT_HLT_PARA`. Both KVM and
the software CPU execute normal INT microcode, reach the HLT, and return to the
common userspace interrupt handler. The software backend must push FLAGS, CS,
and IP and load the vector exactly as real-mode hardware does.

## Software CPU integration

`cpu8086.c` adapts the XTulator CPU core. Memory and port callbacks operate on
kvikdos state and return the same exit reasons used by KVM. The execution loop
must stop cleanly for HLT, port I/O, MMIO, test aborts, and fatal CPU errors.

The text-mode VGA window is memory mapped through the same callbacks. BIOS data
area geometry, video base, visible cells, and port behavior must agree with the
selected color or monochrome mode.

## Process spawning

INT 21h AH=4Bh AL=00 keeps the parent resident, allocates child environment and
program MCBs, loads the child at its allocated PSP, and restores parent process
state after termination. The child PSP identifies its parent, and child-owned
MCBs are released without discarding parent memory.

The spawn stack stores register and per-process state, not a snapshot that can
erase parent-visible bytes. Nested children, inherited handles, command tails,
environment ownership, allocation strategy, and the parent's DOS pathname must
remain isolated between frames. The in-place spawn fixtures protect the
resident-stub behavior used by Volkov Commander and other overlay loaders.

## Host-backed filesystems

DOS lookup is case insensitive while supported hosts may be case sensitive.
Directory enumeration and exact lookup must resolve existing spelling without
creating duplicate aliases. Keep OS-specific xattr names isolated behind host
conditionals, and preserve DOS attribute semantics when the host supports them.

Host directories are shared external state. Parallel callers need separate
working directories or parent-side serialization; emulator processes must not
assume a globally private current directory.

## Memory arena invariants

An MCB chain ends in a Z block. When resize or allocation splits that final
block, the new tail remains Z and there is no next MCB whose back-pointer can be
updated. Reused allocations must preserve bytes outside the range DOS requires
to initialize. Validate ownership, bounds, and chain continuity after every
mutation in strict mode.

## Validation

Run `make test` for every change. Backend-sensitive changes require comparison
between KVM and software execution on Linux when KVM is available, plus the
software path used on macOS. A parent project must update its submodule pin only
after the custom commit is pushed and its own tests pass.
