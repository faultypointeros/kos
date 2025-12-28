#!/bin/bash

set -xeu

QEMU=qemu-system-riscv32

OBJCOPY=llvm-objcopy
CC=clang 
CFLAGS="-std=c11 -O2 -g3 -Wall -Wextra --target=riscv32-unknown-elf -fuse-ld=lld -fno-stack-protector -ffreestanding -nostdlib"

$CC $CFLAGS -Wl,-Tuser.ld -Wl,-Map=shell.map -o shell.elf shell.c user.c common.c
$OBJCOPY --set-section-flags .bss=alloc,contents -O binary shell.elf shell.bin
$OBJCOPY -Ibinary -Oelf32-littleriscv shell.bin shell.bin.o

$CC $CFLAGS -Wl,-Tkernel.ld -Wl,-Map=kernel.map -o kernel.elf \
    kernel.c common.c shell.bin.o

(cd disk && tar cf ../disk.tar --format=ustar *.txt)

# -machine virt: start the virt machine. virt is a generic riscv emulator
# - bios default: use default firmware(OpenSBI)
# -nographic: start qemu with no graphical window
# - serial mon:stdio: connect qemu's stdio to virt machine's serial port. 'mon' allows switching to qemu monitor by pressing C-A then C. 
# --no-reboot: if virtual machine crashes, don't reboot.
$QEMU -machine virt \
    -bios default \
    -nographic \
    -serial mon:stdio \
    --no-reboot \
    -d unimp,guest_errors,int,cpu_reset \
    -D qemu.log \
    -drive id=drive0,file=disk.tar,format=raw,if=none \
    -device virtio-blk-device,drive=drive0,bus=virtio-mmio-bus.0 \
    -kernel kernel.elf
