#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
qemu-system-x86_64 \
  -machine q35,smm=on \
  -global driver=cfi.pflash01,property=secure,value=on \
  -drive if=pflash,format=raw,readonly=on,file="$DIR/OVMF_CODE.fd" \
  -drive if=pflash,format=raw,file="$DIR/OVMF_VARS.fd" \
  -drive format=raw,file=fat:rw:"$DIR/esp" \
  -drive file="$DIR/disk_data.img",format=raw,if=virtio \
  -netdev user,id=net0,hostfwd=tcp::8080-:80 \
  -device virtio-net-pci,netdev=net0 \
  -smp 2 \
  -m 512M \
  -nographic
