<!-- Generated from data/ by tad. Do not edit by hand. -->

# Program Needs

<a id="act-on-state"></a>
### Act on state

Pos
: 1

Icon
: ♾️

Meaning
: The floor: a program is state and the action that changes it; every need below serves one of these

Named by
: turing, syscalls

Provided here
: the CPU and the Linux kernel 7.3.8-1-cachyos

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="compute"></a>
### Compute

Parent
: act-on-state

Pos
: 1

Icon
: 🧮

Meaning
: Run instructions, hold working state, keep time and draw chance

Named by
: syscalls, wasi, posix

Provided here
: the kernel's process, memory and clock syscalls

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="run-instructions"></a>
### Run instructions

Parent
: compute

Pos
: 1

Icon
: ⚙️

Meaning
: Be given a CPU: a process or thread, scheduled

Named by
: syscalls, systemd, fidl

Provided here
: kernel scheduler; systemd slices

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="hold-memory"></a>
### Hold working memory

Parent
: compute

Pos
: 2

Icon
: 🧠

Meaning
: Have memory to keep state while running, and share it

Named by
: syscalls, systemd, wasi

Provided here
: mmap, brk, memfd in the kernel; MemoryMax= in systemd

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="run-concurrently"></a>
### Run concurrently

Parent
: compute

Pos
: 3

Icon
: 🧵

Meaning
: Do several things at once and wait on each other

Named by
: syscalls, posix, wasi

Provided here
: clone, futex, epoll, io_uring in the kernel

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know-time"></a>
### Know the time

Parent
: compute

Pos
: 4

Icon
: ⏱️

Meaning
: Read the clock, wait, wake at a moment, keep the clock right

Named by
: syscalls, wasi, w3c, systemd

Provided here
: clock_gettime, timerfd; systemd-timesyncd

Providers
: 1

Duplicates
: chronyd and ntpd not active

Observed on
: 2026-12-07

Observed from
: systemctl is-active systemd-timesyncd chronyd ntpd

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="draw-chance"></a>
### Draw chance

Parent
: compute

Pos
: 5

Icon
: 🎲

Meaning
: Get random numbers good enough for secrets

Named by
: syscalls, wasi, w3c

Provided here
: getrandom(2)

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="persist"></a>
### Keep state

Parent
: act-on-state

Pos
: 2

Icon
: 💾

Meaning
: Keep state past the program's own life

Named by
: syscalls, wasi, portal, android

Provided here
: the kernel's VFS and its filesystems

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="files"></a>
### Files

Parent
: persist

Pos
: 1

Icon
: 📁

Meaning
: Named bytes in a tree

Named by
: syscalls, posix, wasi, w3c

Provided here
: open, read, write, rename in the kernel

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="structured-store"></a>
### A structured store

Parent
: persist

Pos
: 2

Icon
: 🗃️

Meaning
: Records kept with keys and queries, safe across crashes

Named by
: w3c, android, wasi

Provided here
: sqlite

Providers
: 8

Duplicates
: sqlite, lmdb, rocksdb, gdbm, db5.3, tdb, valkey, postgresql-libs; libsqlite3.so found 24 times on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -xE (db libs); find /usr /opt ~ -name 'libsqlite3.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="mounted-storage"></a>
### Removable and remote storage

Parent
: persist

Pos
: 3

Icon
: 💽

Meaning
: Reach disks, sticks and remote shares as files

Named by
: fidl, android, portal

Provided here
: udisks2

Providers
: 3

Duplicates
: udisks2, gvfs, kio - two desktop file layers over one

Observed on
: 2026-12-07

Observed from
: pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="move-bytes"></a>
### Send and read

Parent
: act-on-state

Pos
: 3

Icon
: 🔀

Meaning
: Send something to something, read something from something

Named by
: syscalls, wasi, fidl

Provided here
: read, write, sockets, pipes in the kernel

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="to-a-program"></a>
### To another program here

Parent
: move-bytes

Pos
: 1

Icon
: 🔗

Meaning
: Call or message a program on the same machine

Named by
: syscalls, fidl, android, systemd

Provided here
: unix sockets; dbus-broker (4 buses running); systemd's varlink sockets

Providers
: 3

Duplicates
: D-Bus, varlink, the Wayland protocol - three message systems with three type languages

Observed on
: 2026-12-07

Observed from
: pgrep -a dbus-broker; ls /run/systemd/io.systemd*

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="to-a-machine"></a>
### To another machine

Parent
: move-bytes

Pos
: 2

Icon
: 🌐

Meaning
: Reach a host by name over a network

Named by
: syscalls, wasi, android, w3c, portal

Provided here
: kernel sockets; NetworkManager; systemd-resolved

Providers
: 1

Observed on
: 2026-12-07

Observed from
: systemctl is-active NetworkManager systemd-networkd systemd-resolved

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="speak-http"></a>
### Speak HTTP

Parent
: to-a-machine

Pos
: 1

Icon
: 📨

Meaning
: Fetch and post over the web's protocol

Named by
: wasi, w3c

Provided here
: curl

Providers
: 6

Duplicates
: curl, wget, libsoup3, neon, qt6-base (QNetwork), python-requests; libcurl.so found 24 times on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep (http clients); find -name 'libcurl.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="secure-channel"></a>
### A secure channel

Parent
: to-a-machine

Pos
: 2

Icon
: 🔒

Meaning
: Talk privately and know who is at the other end (TLS)

Named by
: w3c, wasi

Provided here
: openssl

Providers
: 6

Duplicates
: openssl, gnutls, nss, botan, wolfssl, s2n-tls; libssl.so 29, libgnutls.so 30, libnss3.so 20 copies on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep (tls); find -name 'libssl.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="to-a-device"></a>
### To a device

Parent
: move-bytes

Pos
: 3

Icon
: 🔌

Meaning
: Talk to a USB, Bluetooth or serial device, or a modem

Named by
: syscalls, portal, android, w3c, fidl

Provided here
: ioctl on /dev; bluez; ModemManager; the Usb portal

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="shape-of-bytes"></a>
### Give the bytes a shape

Parent
: move-bytes

Pos
: 4

Icon
: 📦

Meaning
: Write and read structured values, and make them smaller

Named by
: w3c, fidl

Provided here
: no one owner: each program picks a parser

Providers
: 11

Duplicates
: JSON parsers: json-c, jansson, jsoncpp, nlohmann-json, simdjson, yyjson, cjson, json-glib, qt6-base, boost-libs, jq; 12 compression libraries

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -xE (json libs)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="sense"></a>
### Sense

Parent
: act-on-state

Pos
: 4

Icon
: 👂

Meaning
: Read the person and the world: input

Named by
: syscalls, portal, android, w3c, fidl, wayland

Provided here
: evdev and ALSA in the kernel; libinput; PipeWire

Providers
: 1

Observed on
: 2026-12-07

Observed from
: ls /dev/input /dev/snd

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="keys"></a>
### Keys and text

Parent
: sense

Pos
: 1

Icon
: ⌨️

Meaning
: Read key presses and turn them into text in the person's layout

Named by
: wayland, w3c, android, fidl

Provided here
: evdev (24 nodes) -> libinput -> kwin_wayland; libxkbcommon

Providers
: 1

Duplicates
: no input method installed (ibus, fcitx5 absent)

Observed on
: 2026-12-07

Observed from
: ls /dev/input; pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="pointer-touch"></a>
### Pointer and touch

Parent
: sense

Pos
: 2

Icon
: 🖱️

Meaning
: Read where the person points, taps, drags and draws

Named by
: wayland, w3c, android, portal

Provided here
: libinput, libwacom via kwin_wayland; libei for emulated input

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="hear"></a>
### Hear

Parent
: sense

Pos
: 3

Icon
: 🎤

Meaning
: Capture sound from a microphone

Named by
: android, w3c, portal, fidl

Provided here
: ALSA capture (pcmC1D0c, pcmC2D0c) -> PipeWire

Providers
: 1

Observed on
: 2026-12-07

Observed from
: ls /dev/snd; pgrep pipewire

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="see"></a>
### See

Parent
: sense

Pos
: 4

Icon
: 📷

Meaning
: Capture images from a camera

Named by
: android, w3c, portal, fidl

Provided here
: none here: no /dev/video*

Providers
: 0

Observed on
: 2026-12-07

Observed from
: ls /dev/video*

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="capture-screen"></a>
### See the screen

Parent
: sense

Pos
: 5

Icon
: 🖼️

Meaning
: Capture what is shown, with the person's leave

Named by
: portal, w3c, wayland

Provided here
: ScreenCast and Screenshot portals (kde backend) -> PipeWire

Providers
: 1

Observed on
: 2026-12-07

Observed from
: busctl --user introspect org.freedesktop.portal.Desktop

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="place-and-motion"></a>
### Place, motion, surroundings

Parent
: sense

Pos
: 6

Icon
: 📍

Meaning
: Know where the machine is, how it moves, how warm or bright it is

Named by
: android, w3c, portal, fidl

Provided here
: geoclue; lm_sensors over hwmon; no iio sensors

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq; ls /sys/bus/iio/devices

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="express"></a>
### Express

Parent
: act-on-state

Pos
: 5

Icon
: 📣

Meaning
: Show something on something: output to a person

Named by
: wayland, w3c, android, fidl, portal

Provided here
: DRM/KMS and ALSA in the kernel; kwin_wayland; PipeWire

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pgrep -a kwin_wayland

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="on-a-screen"></a>
### On a screen

Parent
: express

Pos
: 1

Icon
: 🖥️

Meaning
: Put pixels in front of a person

Named by
: wayland, fidl, android, w3c

Provided here
: nvidia_drm (GTX 1080) -> kwin_wayland, with Xwayland beside it

Providers
: 2

Duplicates
: two display protocols live: Wayland and X11 through Xwayland

Observed on
: 2026-12-07

Observed from
: lspci -k; pgrep -a kwin_wayland Xwayland

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know-the-screen"></a>
### Know the screen

Parent
: on-a-screen

Pos
: 1

Icon
: 📐

Meaning
: Its resolution, refresh, scale and place among others

Named by
: wayland, w3c, android, fidl

Provided here
: the kernel's DRM modes (/sys/class/drm/card1-HDMI-A-2: 1920x1080) and wl_output from kwin

Providers
: 11

Duplicates
: ways to ask: /sys/class/drm/*/modes, wl_output, zxdg_output, kde_output_device_registry_v2, kscreen-doctor, wayland-info, xrandr, xdpyinfo, hwinfo, inxi, edid-decode - none of them named by apropos for "screen resolution"

Observed on
: 2026-12-07

Observed from
: head -1 /sys/class/drm/card*-*/modes; command -v for each

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="own-the-display"></a>
### Set the mode, own the display

Parent
: on-a-screen

Pos
: 2

Icon
: 🎛️

Meaning
: Choose the mode and hand frames to the scanout

Named by
: wayland, fidl, android

Provided here
: DRM/KMS through nvidia_drm; kwin_wayland holds it

Providers
: 1

Observed on
: 2026-12-07

Observed from
: lspci -k

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="windows"></a>
### A window among others

Parent
: on-a-screen

Pos
: 3

Icon
: 🪟

Meaning
: Share the screen with other programs: a surface, its place, focus

Named by
: wayland, fidl, android

Provided here
: kwin_wayland (xdg-shell), Xwayland for X11 clients

Providers
: 2

Duplicates
: Wayland and X11

Observed on
: 2026-12-07

Observed from
: pgrep -a kwin_wayland Xwayland

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="gpu-buffers"></a>
### Buffers on the GPU

Parent
: on-a-screen

Pos
: 4

Icon
: 🧱

Meaning
: Get memory the GPU draws into and the compositor shows

Named by
: wayland, fidl, android

Provided here
: libdrm, GBM and EGL through libglvnd to the nvidia driver

Providers
: 2

Duplicates
: mesa installed beside nvidia-utils; libEGL.so found 14 times on disk

Observed on
: 2026-12-07

Observed from
: pacman -Q mesa; ls /usr/share/vulkan/icd.d; find -name 'libEGL.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="draw-3d"></a>
### Draw in 3D

Parent
: on-a-screen

Pos
: 5

Icon
: 🧊

Meaning
: Have the GPU draw triangles, shade and compute

Named by
: w3c, fidl, android

Provided here
: Vulkan (nvidia_icd.json) and OpenGL through libglvnd

Providers
: 2

Duplicates
: Vulkan and OpenGL; libvulkan.so found 21 times on disk

Observed on
: 2026-12-07

Observed from
: ls /usr/share/vulkan/icd.d; find -name 'libvulkan.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="draw-2d"></a>
### Draw in 2D

Parent
: on-a-screen

Pos
: 6

Icon
: 🖌️

Meaning
: Fill paths, stroke lines, blend images: raster and vector

Named by
: w3c, fidl, android

Provided here
: cairo with pixman

Providers
: 4

Duplicates
: cairo, Qt's raster engine, Skia inside each Chromium copy, librsvg and qt6-svg for vector files; libcairo.so found 28 times on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq; find -name 'libcairo.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="show-images"></a>
### Decode images

Parent
: draw-2d

Pos
: 1

Icon
: 🏞️

Meaning
: Turn PNG, JPEG, WebP, AVIF ... into pixels

Named by
: w3c, android

Provided here
: libpng, libjpeg-turbo, libwebp ... one per format

Providers
: 17

Duplicates
: 17 image packages, and four layers over them: gdk-pixbuf2, qt6-imageformats with kimageformats, imagemagick, graphicsmagick; libpng16.so found 24 times on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -xE (image libs); find -name 'libpng16.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="show-text"></a>
### Show text

Parent
: on-a-screen

Pos
: 7

Icon
: 🔤

Meaning
: Choose a font, shape the letters, break lines, rasterize

Named by
: w3c, android, fidl

Provided here
: fontconfig (1345 fonts), HarfBuzz, FreeType, FriBidi, ICU

Providers
: 1

Duplicates
: one stack, carried many times: libfreetype.so 28, libharfbuzz.so 22, libicuuc.so 18 copies on disk

Observed on
: 2026-12-07

Observed from
: fc-list | wc -l; find -name 'libfreetype.so*' (and harfbuzz, icuuc)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="lay-out"></a>
### Lay out in 2D

Parent
: on-a-screen

Pos
: 8

Icon
: 📏

Meaning
: Place boxes, text and images in a page or a window by rules

Named by
: w3c, android, fidl

Provided here
: no one owner: each toolkit and engine lays out on its own

Providers
: 14

Duplicates
: Blink (9 copies: electron42, electron43, claude-desktop, vscodium, winboat, Steam's CEF, BeamNG's 3, plus QtWebEngine), Gecko (firefox), WebKitGTK 4.1 and 6.0, GTK 2, 3 and 4, Qt Widgets, Qt Quick layouts, Pango, groff, md4c

Observed on
: 2026-12-07

Observed from
: find -name icudtl.dat, libxul.so, libwebkit*gtk*.so, libQt6WebEngineCore.so; pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="widgets"></a>
### Controls and widgets

Parent
: on-a-screen

Pos
: 9

Icon
: 🧩

Meaning
: Buttons, lists, fields: ready parts a person acts on

Named by
: w3c, android

Provided here
: Qt 6 with Kirigami (the desktop's own)

Providers
: 9

Duplicates
: gtk2, gtk3, gtk4, libadwaita, qt5-base, qt6-base, kirigami, sdl3, glfw - and the web's own controls in every Blink copy

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -xE (toolkits)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="interactive-visuals"></a>
### Interactive visuals

Parent
: on-a-screen

Pos
: 10

Icon
: 🎮

Meaning
: Redraw as input arrives: an event loop joining sense and show

Named by
: w3c, android

Provided here
: each toolkit's event loop; SDL and GLFW for games

Providers
: 9

Duplicates
: the same nine toolkits, each with its own loop; libSDL2 found 35 times on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq; find -name 'libSDL2*.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="play-video"></a>
### Play video

Parent
: on-a-screen

Pos
: 11

Icon
: 🎞️

Meaning
: Decode moving pictures, in time with sound

Named by
: w3c, android, fidl

Provided here
: ffmpeg and GStreamer; VA-API and VDPAU

Providers
: 2

Duplicates
: ffmpeg, gstreamer; libavcodec.so 17 and libffmpeg.so 5 copies on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq; find -name 'libavcodec.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="compose-documents"></a>
### Compose a document

Parent
: on-a-screen

Pos
: 12

Icon
: 📄

Meaning
: Make pages from structured text: headings, tables, references

Named by
: w3c

Provided here
: no one owner: groff, md4c, the browsers' own PDF and HTML

Providers
: 4

Duplicates
: groff, md4c, firefox (HTML and pdf.js), each Blink copy; in the world 84 markup languages

Observed on
: 2026-12-07

Observed from
: command -v groff pandoc typst tex ...; pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="in-sound"></a>
### In sound

Parent
: express

Pos
: 2

Icon
: 🔊

Meaning
: Play sound, mixed with others, to the right device

Named by
: android, w3c, fidl, portal

Provided here
: ALSA (/dev/snd) -> PipeWire with wireplumber and pipewire-pulse

Providers
: 15

Duplicates
: one server, fifteen ways to reach it: alsa-lib, libpulse, pipewire, jack2, openal, portaudio, libao, sdl3, sdl2-compat, gstreamer, ffmpeg, libcanberra, phonon-qt6, qt6-multimedia, pipewire-pulse

Observed on
: 2026-12-07

Observed from
: pgrep -a pipewire; pacman -Qq | grep -xE (audio)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="on-paper"></a>
### On paper

Parent
: express

Pos
: 3

Icon
: 🖨️

Meaning
: Print pages

Named by
: portal, android, w3c

Provided here
: none here: no CUPS; the Print portal is there

Providers
: 0

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep cups

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="by-touch"></a>
### By touch

Parent
: express

Pos
: 4

Icon
: 📳

Meaning
: Vibrate, give feedback to the hand

Named by
: android, w3c, fidl

Provided here
: not known yet: none found on this desktop

Providers
: 0

Observed on
: 2026-12-07

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know"></a>
### Know

Parent
: act-on-state

Pos
: 6

Icon
: 🔍

Meaning
: Know the machine, oneself, the person's choices, and what is there to use

Named by
: syscalls, android, fidl, portal

Provided here
: sysfs and udev; the environment; the portals' Settings

Providers
: 1

Observed on
: 2026-12-07

Observed from
: uname -r

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know-hardware"></a>
### Know the hardware

Parent
: know

Pos
: 1

Icon
: 🧰

Meaning
: What devices there are, what they can do, their state

Named by
: syscalls, android, fidl

Provided here
: sysfs and udev (the kernel's own answer)

Providers
: 12

Duplicates
: ways to ask: lspci, lsusb, lsblk, lscpu, hwinfo, inxi, dmidecode, udevadm, fwupdmgr, fastfetch, lsmod, sensors - each prints text of its own shape

Observed on
: 2026-12-07

Observed from
: command -v for each

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know-itself"></a>
### Know its own setup

Parent
: know

Pos
: 2

Icon
: ⚙️

Meaning
: Its arguments, environment, configuration, where to keep things

Named by
: posix, wasi, systemd

Provided here
: argv and environ; XDG base directories; systemd credentials

Providers
: 1

Observed on
: 2026-12-07

Observed from
: ls /run/systemd/io.systemd*

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know-choices"></a>
### Know the person's choices

Parent
: know

Pos
: 3

Icon
: 🌍

Meaning
: Language, time zone, number format, theme, accent colour

Named by
: portal, w3c, android, fidl

Provided here
: glibc locales, tzdata; the Settings portal

Providers
: 2

Duplicates
: glibc's locale and ICU's; libicuuc.so found 18 times on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq; find -name 'libicuuc.so*'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know-power"></a>
### Know power and pressure

Parent
: know

Pos
: 4

Icon
: 🔋

Meaning
: Battery, power profile, memory pressure, being on a metered network

Named by
: portal, android, w3c, systemd

Provided here
: upower, power-profiles-daemon; MemoryMonitor, PowerProfileMonitor, NetworkMonitor portals

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq; busctl --user introspect org.freedesktop.portal.Desktop

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="know-what-is-there"></a>
### Know what is there to use

Parent
: know

Pos
: 5

Icon
: 🧭

Meaning
: Find what on this machine already meets a need

Provided here
: nothing answers it: each index is keyed by a name, a file or a type, none by a need

Providers
: 8

Duplicates
: man -k (29863 pages), pkg-config (1541 modules), ldconfig -p (4478 libraries), busctl (105 system, 168 user names), osquery (153 tables), appstreamcli, pkgfile, nix search

Observed on
: 2026-12-07

Observed from
: man -k . | wc -l; pkg-config --list-all | wc -l; ldconfig -p | wc -l; busctl list; osqueryi .tables

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="be-trusted"></a>
### Be trusted

Parent
: act-on-state

Pos
: 7

Icon
: 🛡️

Meaning
: Know who it acts for, and be allowed only what it needs

Named by
: android, portal, systemd, fidl, w3c

Provided here
: the kernel's users, capabilities and namespaces; polkit; the portals

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="identity"></a>
### Know who

Parent
: be-trusted

Pos
: 1

Icon
: 🪪

Meaning
: The user it runs for, their account and session

Named by
: syscalls, portal, systemd, w3c

Provided here
: uid; systemd-logind; accountsservice; the Account portal

Providers
: 1

Observed on
: 2026-12-07

Observed from
: ls /run/systemd/io.systemd.Login; pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="permission"></a>
### Be allowed

Parent
: be-trusted

Pos
: 2

Icon
: 🛂

Meaning
: Ask leave for what it does, and be kept from the rest

Named by
: android, portal, systemd, w3c

Provided here
: polkit, the portals, systemd's sandboxing

Providers
: 4

Duplicates
: polkit, xdg-desktop-portal, systemd exec sandboxing, bubblewrap - and docker with containerd beside them

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -xE (containers)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="keep-secrets"></a>
### Keep secrets

Parent
: be-trusted

Pos
: 3

Icon
: 🔑

Meaning
: Store passwords and keys out of reach of others

Named by
: portal, android, w3c, systemd

Provided here
: kwallet behind the Secret portal

Providers
: 3

Duplicates
: kwallet, keepassxc, libsecret clients; systemd credentials

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -xE (secrets)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="cryptography"></a>
### Sign, encrypt, hash

Parent
: be-trusted

Pos
: 4

Icon
: 🔏

Meaning
: The arithmetic of trust

Named by
: w3c, wasi, android

Provided here
: openssl

Providers
: 9

Duplicates
: openssl, gnutls, nss, botan, wolfssl, s2n-tls, libgcrypt, nettle, libsodium

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -xE (crypto libs)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="live"></a>
### Live

Parent
: act-on-state

Pos
: 8

Icon
: 🔁

Meaning
: Be installed, started, kept, told to stop, heard from

Named by
: systemd, android, fidl

Provided here
: pacman and systemd

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq | wc -l

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="be-installed"></a>
### Be installed

Parent
: live

Pos
: 1

Icon
: 📥

Meaning
: Arrive on the machine with what it needs

Named by
: systemd, android

Provided here
: pacman (1821 packages)

Providers
: 5

Duplicates
: pacman, nix, cargo, npm, go - five managers of what is on disk

Observed on
: 2026-12-07

Observed from
: pacman -Qq | wc -l; command -v pip npm cargo nix ...

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="be-started"></a>
### Be started

Parent
: live

Pos
: 2

Icon
: 🚀

Meaning
: Start on demand, at boot, at a time, or when asked

Named by
: systemd, android, portal

Provided here
: systemd units, sockets and timers; desktop entries

Providers
: 1

Observed on
: 2026-12-07

Observed from
: systemctl

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="be-stopped"></a>
### Be stopped and survive

Parent
: live

Pos
: 3

Icon
: 🛑

Meaning
: Be told to stop, be restarted when it falls, be kept from hogging

Named by
: syscalls, systemd, android

Provided here
: signals; systemd's Restart= and cgroups

Providers
: 1

Observed on
: 2026-12-07

Observed from
: systemctl

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="tell-what-happened"></a>
### Leave a log

Parent
: be-watched

Pos
: 1

Icon
: 🪵

Meaning
: Leave a record of what it did, for people and programs

Named by
: systemd, android, fidl

Provided here
: systemd-journald

Providers
: 1

Observed on
: 2026-12-07

Observed from
: systemctl is-active systemd-journald

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="with-people"></a>
### Work with people

Parent
: act-on-state

Pos
: 9

Icon
: 🤝

Meaning
: The shared gestures of a desktop: copy, notify, choose, open

Named by
: portal, w3c, android, wayland

Provided here
: kwin_wayland and the kde portal backend

Providers
: 1

Observed on
: 2026-12-07

Observed from
: ls /usr/share/xdg-desktop-portal/portals

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="clipboard"></a>
### Copy and paste

Parent
: with-people

Pos
: 1

Icon
: 📋

Meaning
: Hand data from one program to another through the person

Named by
: wayland, w3c, portal, android

Provided here
: wl_data_device through kwin_wayland

Providers
: 2

Duplicates
: the Wayland and X11 clipboards bridged by Xwayland; wl-clipboard and xclip for scripts

Observed on
: 2026-12-07

Observed from
: pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="notify"></a>
### Notify

Parent
: with-people

Pos
: 2

Icon
: 🔔

Meaning
: Tell the person something while elsewhere

Named by
: portal, w3c, android

Provided here
: org.freedesktop.Notifications from plasma; the Notification portal

Providers
: 1

Observed on
: 2026-12-07

Observed from
: ls /usr/share/xdg-desktop-portal/portals

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="choose-files"></a>
### Let the person choose

Parent
: with-people

Pos
: 3

Icon
: 🗂️

Meaning
: Have the person pick a file, a folder, an app to open with

Named by
: portal, w3c, android

Provided here
: the FileChooser and OpenURI portals

Providers
: 2

Duplicates
: gtk and kde portal backends, each with its own dialog

Observed on
: 2026-12-07

Observed from
: ls /usr/share/xdg-desktop-portal/portals

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="accessible"></a>
### Be accessible

Parent
: with-people

Pos
: 4

Icon
: ♿

Meaning
: Be read, spoken and driven by assistive technology

Named by
: w3c, android, fidl

Provided here
: at-spi2-core

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="speak-languages"></a>
### Speak the person's language

Parent
: with-people

Pos
: 5

Icon
: 🈶

Meaning
: Translated words, scripts, sorting, plural rules

Named by
: w3c, android, fidl

Provided here
: gettext and glibc; ICU

Providers
: 2

Duplicates
: glibc and ICU; ICU's data (icudtl.dat) carried 11 times

Observed on
: 2026-12-07

Observed from
: find -name icudtl.dat

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="accelerate"></a>
### Compute on an accelerator

Parent
: compute

Pos
: 6

Icon
: 🏎️

Meaning
: Run numeric work on a GPU or a neural engine

Named by
: wasi, android, fidl, w3c

Provided here
: CUDA and OpenCL on the GTX 1080; Vulkan compute

Providers
: 3

Duplicates
: cuda, opencl-nvidia through ocl-icd, Vulkan compute; onnxruntime-cuda above them

Observed on
: 2026-12-07

Observed from
: pacman -Qq | grep -E '^(cuda|opencl|ocl-icd|onnxruntime)'

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="frame-timing"></a>
### The right frame at the right time

Parent
: on-a-screen

Pos
: 13

Icon
: 🎬

Meaning
: Know when a frame was shown, pace the next, allow tearing for games

Named by
: wayland, fidl

Provided here
: wp_presentation, wp_fifo_manager_v1, wp_tearing_control_manager_v1 from kwin

Providers
: 1

Observed on
: 2026-12-07

Observed from
: wayland-info (68 globals)

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="colour"></a>
### Colour and HDR

Parent
: on-a-screen

Pos
: 14

Icon
: 🎨

Meaning
: Say what colour space the pixels are in

Named by
: wayland

Provided here
: wp_color_manager_v1, wp_color_representation_manager_v1 from kwin

Providers
: 1

Observed on
: 2026-12-07

Observed from
: wayland-info

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="drag-drop"></a>
### Drag and drop

Parent
: with-people

Pos
: 6

Icon
: 🫳

Meaning
: Carry data with the pointer from one program to another

Named by
: wayland, w3c

Provided here
: wl_data_device_manager from kwin

Providers
: 1

Observed on
: 2026-12-07

Observed from
: wayland-info

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="personal-data"></a>
### The person's records

Parent
: with-people

Pos
: 7

Icon
: 📆

Meaning
: Their contacts and calendar, with leave

Named by
: android, w3c

Provided here
: akonadi with kcontacts and kcalendarcore

Providers
: 1

Observed on
: 2026-12-07

Observed from
: pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="be-driven-remotely"></a>
### Be seen and driven from afar

Parent
: with-people

Pos
: 8

Icon
: 🛰️

Meaning
: Show the desktop to another machine and take its input

Named by
: portal

Provided here
: the RemoteDesktop and ScreenCast portals; freerdp as a client

Providers
: 1

Observed on
: 2026-12-07

Observed from
: busctl --user introspect org.freedesktop.portal.Desktop; pacman -Qq

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="phone-calls"></a>
### Calls and messages

Parent
: to-a-machine

Pos
: 3

Icon
: 📞

Meaning
: Use a cellular radio: calls, SMS, mobile data

Named by
: android

Provided here
: none here: ModemManager not running, no modem

Providers
: 0

Observed on
: 2026-12-07

Observed from
: mmcli -L

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="stay-awake"></a>
### Keep the machine awake

Parent
: live

Pos
: 4

Icon
: ☕

Meaning
: Hold off sleep or the screen saver while it works

Named by
: portal, w3c, wayland

Provided here
: systemd-logind inhibitors (6 held); the Inhibit portal; zwp_idle_inhibit_manager_v1

Providers
: 3

Duplicates
: logind inhibitors, the Inhibit portal, Wayland idle-inhibit - three ways to say one thing

Observed on
: 2026-12-07

Observed from
: systemd-inhibit --list; wayland-info

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="be-watched"></a>
### Be watched

Parent
: act-on-state

Pos
: 10

Icon
: 🔭

Meaning
: Be seen working and failing, by people and by programs

Named by
: systemd, fidl, wasi, sre

Provided here
: systemd-journald and systemd-coredump

Providers
: 1

Observed on
: 2026-12-07

Observed from
: systemctl is-active systemd-journald systemd-coredump.socket

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="trace"></a>
### Trace and measure

Parent
: be-watched

Pos
: 2

Icon
: 📈

Meaning
: Show where time and memory go, step through what it does

Named by
: fidl, wasi, w3c, android

Provided here
: gdb; the kernel's perf and BPF interfaces with no tool for them installed

Providers
: 1

Observed on
: 2026-12-07

Observed from
: command -v perf bpftrace strace gdb ...

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="report-a-crash"></a>
### Report a crash

Parent
: be-watched

Pos
: 3

Icon
: 💥

Meaning
: Keep what was there when it fell

Named by
: systemd, fidl

Provided here
: systemd-coredump

Providers
: 1

Observed on
: 2026-12-07

Observed from
: systemctl is-active systemd-coredump.socket

Sources
: strace-classes, xdg-portals-api, android-permission-groups, wasi-proposals, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer

Checked on
: 2026-12-07


<a id="share-state"></a>
### Share state with others

Parent
: act-on-state

Pos
: 11

Icon
: 🔀

Meaning
: act on state others act on too - a file, a record, a memory region - in an order all can see, and be told when it changes, by whom and why

Named by
: syscalls,posix,fidl

Provided here
: the kernel's advisory file locks, inotify, D-Bus signals, eventfd wake-ups; none says why

Providers
: 5

Duplicates
: flock (16 held), POSIX record locks (61 held), inotify (64 instances, 192 watches), D-Bus signals (dbus-broker), eventfd (306)

Observed on
: 2026-12-07

Observed from
: lslocks -n -o TYPE; find /proc/[0-9]*/fd -lname 'anon_inode:inotify'; fdinfo 'inotify wd:'; find /proc/[0-9]*/fd -lname 'anon_inode:[eventfd]' (measures-cachyos.txt of event-based-model)

Sources
: man-proc-locks,man-inotify,dbus-spec

Checked on
: 2026-12-07


<a id="compute-in-vectors"></a>
### Compute in vectors

Parent
: run-instructions

Pos
: 1

Icon
: 🧮

Meaning
: one instruction on many numbers at once (SIMD), with plain scalar code as the fallback every CPU runs

Provided here
: the CPU's SSE2 to AVX2 and FMA (Zen 2, no AVX-512): an AVX2 sum 16.8x the scalar one, 4.1x SSE2's (dispatch-run.txt)

Providers
: 1

Duplicates
: the GPU's compute (accelerate) does the same job by another road

Observed on
: 2026-12-07

Observed from
: grep ^flags /proc/cpuinfo; rustc --print cfg -C target-cpu=native

Checked on
: 2026-12-07


<a id="cipher-in-hardware"></a>
### Hash, cipher and draw chance in hardware

Parent
: run-instructions

Pos
: 2

Icon
: 🔐

Meaning
: AES rounds, SHA steps, carry-less multiply and a hardware random source as instructions, with table-driven code as the fallback

Provided here
: the CPU's aes, sha_ni, pclmulqdq, rdrand, rdseed

Providers
: 1

Observed on
: 2026-12-07

Observed from
: grep ^flags /proc/cpuinfo; rustc --print cfg -C target-cpu=native

Checked on
: 2026-12-07


<a id="bit-instructions"></a>
### Count and move bits

Parent
: run-instructions

Pos
: 3

Icon
: 🔢

Meaning
: population count, leading zeros, bit extract and deposit, add with carry as one instruction each, with loops as the fallback

Provided here
: the CPU's popcnt, lzcnt, bmi1, bmi2, adx

Providers
: 1

Observed on
: 2026-12-07

Observed from
: grep ^flags /proc/cpuinfo; rustc --print cfg -C target-cpu=native

Checked on
: 2026-12-07


<a id="wait-on-a-write"></a>
### Sleep until a write

Parent
: run-instructions

Pos
: 4

Icon
: ⏰

Meaning
: a core sleeps until another writes a watched cache line, with a futex or a spin as the fallback

Provided here
: the CPU's monitor and mwaitx (MONITORX/MWAITX on AMD); the kernel's futex

Providers
: 2

Duplicates
: futex, a spin loop

Observed on
: 2026-12-07

Observed from
: grep ^flags /proc/cpuinfo; rustc --print cfg -C target-cpu=native

Checked on
: 2026-12-07
