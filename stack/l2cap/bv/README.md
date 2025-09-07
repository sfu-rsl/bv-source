# Code Structure & Compile Process

## Code Structure

This is the structure of the code now:

* `stack/l2cap/bv` is the root of the source.
* Under it, `src` contains the code in Dafny.
* `dafny_entries` contains C++ files that bridge C++ & Dafny. It contains C++ wrappers that invoke
  Dafny entry points. This should be all manually written.
* `generated` contains C++ files that are translated from Dafny files. This is done by running
  `make`.

## Compile Process

For now, we assume that we translate Dafny to C++ by running `make`, and then compile the whole
`libbluetooth.so` by running `mm`. This is because the workflow is likely to be working on the Dafny
code most of the time to develop & verify, and then later compile the whole `libbluetooth.so`. If
this turns out to be a wrong assumption, we'll change the build process. `Android.bp` contains
commented-out version that translates Dafny and compiles `libbluetooth.so` together by just running
`mm`. The downside of this version is that it runs Dafny twice, once to generate `.h` files and once
more to generate `.cpp` files, due to the limitation of (or the lack of our understanding of) the
Blueprint capability.

## Deployment instructions

There are two compile output files we need to deploy,
`out/target/product/oriole/system/lib/libbluetooth.so` and
`out/target/product/oriole/system/lib64/libbluetooth.so`.

In order to deploy these files, first connect your device via USB, then use `adb` to push the files.
However, if you haven't pushed any files to your device before, you might have to remount the
filesystem for read/write access.

```bash
$ adb devices       # Make sure you see the device.
$ adb root
$ adb remount
```

You can then push the files.

```bash
$ adb push out/target/product/oriole/system/lib/libbluetooth.so /system/lib/
$ adb push out/target/product/oriole/system/lib64/libbluetooth.so /system/lib64/
```

`adb logcat` monitors the logs from the connected device, which is useful for debugging. Read [the
logcat document](https://developer.android.com/tools/logcat) to learn how to use it.
