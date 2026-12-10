# The tree of needs

**The question.** A program needs many things from the computer it runs on: to keep data, to talk to other programs and machines, to read the keyboard, to put text and pictures on a screen, to play sound. Nobody has written these needs down as one list. Each part of the system names its own few, in its own words. And when a developer wants to know what on their own machine already meets a need - lay out a page, say - nothing on the machine can answer; they search the web for hours, and often build their own. On one desktop we counted 14 different things that lay out text and boxes, 9 toolkits for buttons and windows, and 412 copies of 22 common libraries.

**The answer.** Write the needs down once, as a tree: from "change some state" - what every program does - to the most specific, such as "know the screen's resolution" or "lay out a page", each need under the broader one it is a case of: 76 needs today. Then ask the computer, for each need, which of its parts provide it: not from a list someone keeps by hand, but from what the parts themselves declare. A page like this one is not the data either: it is put together from the records each time it is made, and nothing reads data back from it.

**What comes next.** First a reader that answers "what here provides this need" from the machine's own declarations, with a test written now that fails until it exists. Then programs name their needs from the same tree, so the machine can tell a developer what they would duplicate before they build. Then the tree is checked by counting every name in the world's lists against it, and our own tools stop reading other programs' printed output where they can ask the program.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q the-tree-of-needs`, 2026-12-10) - 81 needs in 11 branches, each provider observed on the author's machine on the day it names, 56 sources each read on the day it names. It is itself the author's second point at work: a representation, composed on demand from the rows; the rows are the data. It builds on [what a script needs](needs.md), [actors](actors.md), [a program's surface](a-programs-surface.md), [a program's composition](a-program-composition.md) and [Koyaanisqatsi](idea-koyaanisqatsi.md).*

## 1. Every need of a program, as one tree

At the floor a program is state and the action that changes it; every need is a more specific case of the one it hangs from, read from the floor on the left to the most specific on the right. The colour is how many things on this machine provide the need: **green** one owner, **yellow** two to four, **red** five or more, **grey** none here.

```mermaid
flowchart LR
    act_on_state["♾️ Act on state<br/><small>1 here</small>"]:::one
    compute["🧮 Compute<br/><small>1 here</small>"]:::one
    run_instructions["⚙️ Run instructions<br/><small>1 here</small>"]:::one
    compute_in_vectors["🧮 Compute in vectors<br/><small>1 here</small>"]:::one
    cipher_in_hardware["🔐 Hash, cipher and draw chance in hardware<br/><small>1 here</small>"]:::one
    bit_instructions["🔢 Count and move bits<br/><small>1 here</small>"]:::one
    wait_on_a_write["⏰ Sleep until a write<br/><small>2 here</small>"]:::few
    hold_memory["🧠 Hold working memory<br/><small>1 here</small>"]:::one
    run_concurrently["🧵 Run concurrently<br/><small>1 here</small>"]:::one
    know_time["⏱️ Know the time<br/><small>1 here</small>"]:::one
    draw_chance["🎲 Draw chance<br/><small>1 here</small>"]:::one
    accelerate["🏎️ Compute on an accelerator<br/><small>3 here</small>"]:::few
    persist["💾 Keep state<br/><small>1 here</small>"]:::one
    files["📁 Files<br/><small>1 here</small>"]:::one
    structured_store["🗃️ A structured store<br/><small>8 here</small>"]:::many
    mounted_storage["💽 Removable and remote storage<br/><small>3 here</small>"]:::few
    move_bytes["🔀 Send and read<br/><small>1 here</small>"]:::one
    to_a_program["🔗 To another program here<br/><small>3 here</small>"]:::few
    to_a_machine["🌐 To another machine<br/><small>1 here</small>"]:::one
    speak_http["📨 Speak HTTP<br/><small>6 here</small>"]:::many
    secure_channel["🔒 A secure channel<br/><small>6 here</small>"]:::many
    phone_calls["📞 Calls and messages<br/><small>0 here</small>"]:::none
    to_a_device["🔌 To a device<br/><small>1 here</small>"]:::one
    shape_of_bytes["📦 Give the bytes a shape<br/><small>11 here</small>"]:::many
    sense["👂 Sense<br/><small>1 here</small>"]:::one
    keys["⌨️ Keys and text<br/><small>1 here</small>"]:::one
    pointer_touch["🖱️ Pointer and touch<br/><small>1 here</small>"]:::one
    hear["🎤 Hear<br/><small>1 here</small>"]:::one
    see["📷 See<br/><small>0 here</small>"]:::none
    capture_screen["🖼️ See the screen<br/><small>1 here</small>"]:::one
    place_and_motion["📍 Place, motion, surroundings<br/><small>1 here</small>"]:::one
    express["📣 Express<br/><small>1 here</small>"]:::one
    on_a_screen["🖥️ On a screen<br/><small>2 here</small>"]:::few
    know_the_screen["📐 Know the screen<br/><small>11 here</small>"]:::many
    own_the_display["🎛️ Set the mode, own the display<br/><small>1 here</small>"]:::one
    windows["🪟 A window among others<br/><small>2 here</small>"]:::few
    gpu_buffers["🧱 Buffers on the GPU<br/><small>2 here</small>"]:::few
    draw_3d["🧊 Draw in 3D<br/><small>2 here</small>"]:::few
    draw_2d["🖌️ Draw in 2D<br/><small>4 here</small>"]:::few
    show_images["🏞️ Decode images<br/><small>17 here</small>"]:::many
    show_text["🔤 Show text<br/><small>1 here</small>"]:::one
    lay_out["📏 Lay out in 2D<br/><small>14 here</small>"]:::many
    widgets["🧩 Controls and widgets<br/><small>9 here</small>"]:::many
    interactive_visuals["🎮 Interactive visuals<br/><small>9 here</small>"]:::many
    play_video["🎞️ Play video<br/><small>2 here</small>"]:::few
    compose_documents["📄 Compose a document<br/><small>4 here</small>"]:::few
    frame_timing["🎬 The right frame at the right time<br/><small>1 here</small>"]:::one
    colour["🎨 Colour and HDR<br/><small>1 here</small>"]:::one
    in_sound["🔊 In sound<br/><small>15 here</small>"]:::many
    on_paper["🖨️ On paper<br/><small>0 here</small>"]:::none
    by_touch["📳 By touch<br/><small>0 here</small>"]:::none
    know["🔍 Know<br/><small>1 here</small>"]:::one
    know_hardware["🧰 Know the hardware<br/><small>12 here</small>"]:::many
    know_itself["⚙️ Know its own setup<br/><small>1 here</small>"]:::one
    know_choices["🌍 Know the person's choices<br/><small>2 here</small>"]:::few
    know_power["🔋 Know power and pressure<br/><small>1 here</small>"]:::one
    know_what_is_there["🧭 Know what is there to use<br/><small>8 here</small>"]:::many
    be_trusted["🛡️ Be trusted<br/><small>1 here</small>"]:::one
    identity["🪪 Know who<br/><small>1 here</small>"]:::one
    permission["🛂 Be allowed<br/><small>4 here</small>"]:::few
    keep_secrets["🔑 Keep secrets<br/><small>3 here</small>"]:::few
    cryptography["🔏 Sign, encrypt, hash<br/><small>9 here</small>"]:::many
    live["🔁 Live<br/><small>1 here</small>"]:::one
    be_installed["📥 Be installed<br/><small>5 here</small>"]:::many
    be_started["🚀 Be started<br/><small>1 here</small>"]:::one
    be_stopped["🛑 Be stopped and survive<br/><small>1 here</small>"]:::one
    stay_awake["☕ Keep the machine awake<br/><small>3 here</small>"]:::few
    with_people["🤝 Work with people<br/><small>1 here</small>"]:::one
    clipboard["📋 Copy and paste<br/><small>2 here</small>"]:::few
    notify["🔔 Notify<br/><small>1 here</small>"]:::one
    choose_files["🗂️ Let the person choose<br/><small>2 here</small>"]:::few
    accessible["♿ Be accessible<br/><small>1 here</small>"]:::one
    speak_languages["🈶 Speak the person's language<br/><small>2 here</small>"]:::few
    drag_drop["🫳 Drag and drop<br/><small>1 here</small>"]:::one
    personal_data["📆 The person's records<br/><small>1 here</small>"]:::one
    be_driven_remotely["🛰️ Be seen and driven from afar<br/><small>1 here</small>"]:::one
    be_watched["🔭 Be watched<br/><small>1 here</small>"]:::one
    tell_what_happened["🪵 Leave a log<br/><small>1 here</small>"]:::one
    trace["📈 Trace and measure<br/><small>1 here</small>"]:::one
    report_a_crash["💥 Report a crash<br/><small>1 here</small>"]:::one
    share_state["🔀 Share state with others<br/><small>5 here</small>"]:::many
    act_on_state --> compute
    compute --> run_instructions
    run_instructions --> compute_in_vectors
    run_instructions --> cipher_in_hardware
    run_instructions --> bit_instructions
    run_instructions --> wait_on_a_write
    compute --> hold_memory
    compute --> run_concurrently
    compute --> know_time
    compute --> draw_chance
    compute --> accelerate
    act_on_state --> persist
    persist --> files
    persist --> structured_store
    persist --> mounted_storage
    act_on_state --> move_bytes
    move_bytes --> to_a_program
    move_bytes --> to_a_machine
    to_a_machine --> speak_http
    to_a_machine --> secure_channel
    to_a_machine --> phone_calls
    move_bytes --> to_a_device
    move_bytes --> shape_of_bytes
    act_on_state --> sense
    sense --> keys
    sense --> pointer_touch
    sense --> hear
    sense --> see
    sense --> capture_screen
    sense --> place_and_motion
    act_on_state --> express
    express --> on_a_screen
    on_a_screen --> know_the_screen
    on_a_screen --> own_the_display
    on_a_screen --> windows
    on_a_screen --> gpu_buffers
    on_a_screen --> draw_3d
    on_a_screen --> draw_2d
    draw_2d --> show_images
    on_a_screen --> show_text
    on_a_screen --> lay_out
    on_a_screen --> widgets
    on_a_screen --> interactive_visuals
    on_a_screen --> play_video
    on_a_screen --> compose_documents
    on_a_screen --> frame_timing
    on_a_screen --> colour
    express --> in_sound
    express --> on_paper
    express --> by_touch
    act_on_state --> know
    know --> know_hardware
    know --> know_itself
    know --> know_choices
    know --> know_power
    know --> know_what_is_there
    act_on_state --> be_trusted
    be_trusted --> identity
    be_trusted --> permission
    be_trusted --> keep_secrets
    be_trusted --> cryptography
    act_on_state --> live
    live --> be_installed
    live --> be_started
    live --> be_stopped
    live --> stay_awake
    act_on_state --> with_people
    with_people --> clipboard
    with_people --> notify
    with_people --> choose_files
    with_people --> accessible
    with_people --> speak_languages
    with_people --> drag_drop
    with_people --> personal_data
    with_people --> be_driven_remotely
    act_on_state --> be_watched
    be_watched --> tell_what_happened
    be_watched --> trace
    be_watched --> report_a_crash
    act_on_state --> share_state
    classDef one fill:#dcfce7,stroke:#15803d,color:#111827
    classDef few fill:#fef9c3,stroke:#a16207,color:#111827
    classDef many fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef none fill:#f3f4f6,stroke:#9ca3af,color:#6b7280,stroke-dasharray:4 3
    classDef unknown fill:#ffffff,stroke:#9ca3af,color:#6b7280
```

*What to see: the floor and the branches near it are green - one kernel, one owner at each seam. The red gathers near the person: laying out, widgets, sound, images, the ways to ask about the screen and the hardware.*

Ask: `tad q program-needs` (`--under on-a-screen` for one branch)

## 2. Show something on something

The author's example, from its rows: to show something on a screen, then in 2D or 3D, as text, laid out, as controls, as interactive visuals - and beneath them the lower needs each rests on, down to knowing the hardware, the screen's resolution, and sending bytes to the GPU. The most general at the top, the floor at the bottom; an arrow points from a need to what it rests on.

```mermaid
flowchart TD
    express["📣 Express<br/><small>1 here</small>"]:::one
    on_a_screen["🖥️ On a screen<br/><small>2 here</small>"]:::few
    know_the_screen["📐 Know the screen<br/><small>11 here</small>"]:::many
    own_the_display["🎛️ Set the mode, own the display<br/><small>1 here</small>"]:::one
    windows["🪟 A window among others<br/><small>2 here</small>"]:::few
    gpu_buffers["🧱 Buffers on the GPU<br/><small>2 here</small>"]:::few
    draw_3d["🧊 Draw in 3D<br/><small>2 here</small>"]:::few
    draw_2d["🖌️ Draw in 2D<br/><small>4 here</small>"]:::few
    show_images["🏞️ Decode images<br/><small>17 here</small>"]:::many
    show_text["🔤 Show text<br/><small>1 here</small>"]:::one
    lay_out["📏 Lay out in 2D<br/><small>14 here</small>"]:::many
    widgets["🧩 Controls and widgets<br/><small>9 here</small>"]:::many
    interactive_visuals["🎮 Interactive visuals<br/><small>9 here</small>"]:::many
    play_video["🎞️ Play video<br/><small>2 here</small>"]:::few
    compose_documents["📄 Compose a document<br/><small>4 here</small>"]:::few
    frame_timing["🎬 The right frame at the right time<br/><small>1 here</small>"]:::one
    colour["🎨 Colour and HDR<br/><small>1 here</small>"]:::one
    know_hardware["🧰 Know the hardware<br/><small>12 here</small>"]:::many
    move_bytes["🔀 Send and read<br/><small>1 here</small>"]:::one
    floor["♾️ Act on state<br/><small>the kernel</small>"]:::one
    express --> on_a_screen
    on_a_screen --> interactive_visuals & compose_documents & play_video
    interactive_visuals --> widgets
    widgets --> lay_out
    compose_documents --> lay_out
    lay_out --> show_text & draw_2d
    show_text --> draw_2d
    show_images --> draw_2d
    play_video --> draw_3d
    draw_2d --> gpu_buffers
    draw_3d --> gpu_buffers
    gpu_buffers --> windows
    windows --> frame_timing & colour
    frame_timing --> own_the_display
    colour --> own_the_display
    own_the_display --> know_the_screen
    gpu_buffers --> move_bytes
    know_the_screen --> know_hardware
    know_hardware --> floor
    move_bytes --> floor
    classDef one fill:#dcfce7,stroke:#15803d,color:#111827
    classDef few fill:#fef9c3,stroke:#a16207,color:#111827
    classDef many fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef none fill:#f3f4f6,stroke:#9ca3af,color:#6b7280,stroke-dasharray:4 3
    classDef unknown fill:#ffffff,stroke:#9ca3af,color:#6b7280
```

*What to see: the bottom is green and narrow - one kernel, one compositor, one way to own the display. Going up it turns red: text is shaped by one stack (FontConfig, HarfBuzz, FreeType) and then laid out fourteen ways. Knowing the screen is asked eleven ways, though the compositor answers it in one.*

## 3. How many do the same job here

Each need with more than one provider on the author's desktop (CachyOS, KDE Plasma on Wayland, GTX 1080), counted on the day shown with the command shown. A copy of a library inside a program counts once per need, its copies on disk are named.

| Need | Here | What provides it | The duplicates | Observed |
|---|---:|---|---|---|
| 🏞️ Decode images | 17 | libpng, libjpeg-turbo, libwebp ... one per format | 17 image packages, and four layers over them: gdk-pixbuf2, qt6-imageformats with kimageformats, imagemagick, graphicsmagick; libpng16.so found 24 times on disk | 2026-12-07, `pacman -Qq / grep -xE (image libs); find -name 'libpng16.so*'` |
| 🔊 In sound | 15 | ALSA (/dev/snd) -> PipeWire with wireplumber and pipewire-pulse | one server, fifteen ways to reach it: alsa-lib, libpulse, pipewire, jack2, openal, portaudio, libao, sdl3, sdl2-compat, gstreamer, ffmpeg, libcanberra, phonon-qt6, qt6-multimedia, pipewire-pulse | 2026-12-07, `pgrep -a pipewire; pacman -Qq / grep -xE (audio)` |
| 📏 Lay out in 2D | 14 | no one owner: each toolkit and engine lays out on its own | Blink (9 copies: electron42, electron43, claude-desktop, vscodium, winboat, Steam's CEF, BeamNG's 3, plus QtWebEngine), Gecko (firefox), WebKitGTK 4.1 and 6.0, GTK 2, 3 and 4, Qt Widgets, Qt Quick layouts, Pango, groff, md4c | 2026-12-07, `find -name icudtl.dat, libxul.so, libwebkit*gtk*.so, libQt6WebEngineCore.so; pacman -Qq` |
| 🧰 Know the hardware | 12 | sysfs and udev (the kernel's own answer) | ways to ask: lspci, lsusb, lsblk, lscpu, hwinfo, inxi, dmidecode, udevadm, fwupdmgr, fastfetch, lsmod, sensors - each prints text of its own shape | 2026-12-07, `command -v for each` |
| 📦 Give the bytes a shape | 11 | no one owner: each program picks a parser | JSON parsers: json-c, jansson, jsoncpp, nlohmann-json, simdjson, yyjson, cjson, json-glib, qt6-base, boost-libs, jq; 12 compression libraries | 2026-12-07, `pacman -Qq / grep -xE (json libs)` |
| 📐 Know the screen | 11 | the kernel's DRM modes (/sys/class/drm/card1-HDMI-A-2: 1920x1080) and wl_output from kwin | ways to ask: /sys/class/drm/*/modes, wl_output, zxdg_output, kde_output_device_registry_v2, kscreen-doctor, wayland-info, xrandr, xdpyinfo, hwinfo, inxi, edid-decode - none of them named by apropos for "screen resolution" | 2026-12-07, `head -1 /sys/class/drm/card*-*/modes; command -v for each` |
| 🧩 Controls and widgets | 9 | Qt 6 with Kirigami (the desktop's own) | gtk2, gtk3, gtk4, libadwaita, qt5-base, qt6-base, kirigami, sdl3, glfw - and the web's own controls in every Blink copy | 2026-12-07, `pacman -Qq / grep -xE (toolkits)` |
| 🎮 Interactive visuals | 9 | each toolkit's event loop; SDL and GLFW for games | the same nine toolkits, each with its own loop; libSDL2 found 35 times on disk | 2026-12-07, `pacman -Qq; find -name 'libSDL2*.so*'` |
| 🔏 Sign, encrypt, hash | 9 | openssl | openssl, gnutls, nss, botan, wolfssl, s2n-tls, libgcrypt, nettle, libsodium | 2026-12-07, `pacman -Qq / grep -xE (crypto libs)` |
| 🗃️ A structured store | 8 | sqlite | sqlite, lmdb, rocksdb, gdbm, db5.3, tdb, valkey, postgresql-libs; libsqlite3.so found 24 times on disk | 2026-12-07, `pacman -Qq / grep -xE (db libs); find /usr /opt ~ -name 'libsqlite3.so*'` |
| 🧭 Know what is there to use | 8 | nothing answers it: each index is keyed by a name, a file or a type, none by a need | man -k (29863 pages), pkg-config (1541 modules), ldconfig -p (4478 libraries), busctl (105 system, 168 user names), osquery (153 tables), appstreamcli, pkgfile, nix search | 2026-12-07, `man -k . / wc -l; pkg-config --list-all / wc -l; ldconfig -p / wc -l; busctl list; osqueryi .tables` |
| 📨 Speak HTTP | 6 | curl | curl, wget, libsoup3, neon, qt6-base (QNetwork), python-requests; libcurl.so found 24 times on disk | 2026-12-07, `pacman -Qq / grep (http clients); find -name 'libcurl.so*'` |
| 🔒 A secure channel | 6 | openssl | openssl, gnutls, nss, botan, wolfssl, s2n-tls; libssl.so 29, libgnutls.so 30, libnss3.so 20 copies on disk | 2026-12-07, `pacman -Qq / grep (tls); find -name 'libssl.so*'` |
| 📥 Be installed | 5 | pacman (1821 packages) | pacman, nix, cargo, npm, go - five managers of what is on disk | 2026-12-07, `pacman -Qq / wc -l; command -v pip npm cargo nix ...` |
| 🔀 Share state with others | 5 | the kernel's advisory file locks, inotify, D-Bus signals, eventfd wake-ups; none says why | flock (16 held), POSIX record locks (61 held), inotify (64 instances, 192 watches), D-Bus signals (dbus-broker), eventfd (306) | 2026-12-07, `lslocks -n -o TYPE; find /proc/[0-9]*/fd -lname 'anon_inode:inotify'; fdinfo 'inotify wd:'; find /proc/[0-9]*/fd -lname 'anon_inode:[eventfd]' (measures-cachyos.txt of event-based-model)` |
| 🖌️ Draw in 2D | 4 | cairo with pixman | cairo, Qt's raster engine, Skia inside each Chromium copy, librsvg and qt6-svg for vector files; libcairo.so found 28 times on disk | 2026-12-07, `pacman -Qq; find -name 'libcairo.so*'` |
| 📄 Compose a document | 4 | no one owner: groff, md4c, the browsers' own PDF and HTML | groff, md4c, firefox (HTML and pdf.js), each Blink copy; in the world 84 markup languages | 2026-12-07, `command -v groff pandoc typst tex ...; pacman -Qq` |
| 🛂 Be allowed | 4 | polkit, the portals, systemd's sandboxing | polkit, xdg-desktop-portal, systemd exec sandboxing, bubblewrap - and docker with containerd beside them | 2026-12-07, `pacman -Qq / grep -xE (containers)` |
| 🏎️ Compute on an accelerator | 3 | CUDA and OpenCL on the GTX 1080; Vulkan compute | cuda, opencl-nvidia through ocl-icd, Vulkan compute; onnxruntime-cuda above them | 2026-12-07, `pacman -Qq / grep -E '^(cuda/opencl/ocl-icd/onnxruntime)'` |
| 💽 Removable and remote storage | 3 | udisks2 | udisks2, gvfs, kio - two desktop file layers over one | 2026-12-07, `pacman -Qq` |
| 🔗 To another program here | 3 | unix sockets; dbus-broker (4 buses running); systemd's varlink sockets | D-Bus, varlink, the Wayland protocol - three message systems with three type languages | 2026-12-07, `pgrep -a dbus-broker; ls /run/systemd/io.systemd*` |
| 🔑 Keep secrets | 3 | kwallet behind the Secret portal | kwallet, keepassxc, libsecret clients; systemd credentials | 2026-12-07, `pacman -Qq / grep -xE (secrets)` |
| ☕ Keep the machine awake | 3 | systemd-logind inhibitors (6 held); the Inhibit portal; zwp_idle_inhibit_manager_v1 | logind inhibitors, the Inhibit portal, Wayland idle-inhibit - three ways to say one thing | 2026-12-07, `systemd-inhibit --list; wayland-info` |
| ⏰ Sleep until a write | 2 | the CPU's monitor and mwaitx (MONITORX/MWAITX on AMD); the kernel's futex | futex, a spin loop | 2026-12-07, `grep ^flags /proc/cpuinfo; rustc --print cfg -C target-cpu=native` |
| 🖥️ On a screen | 2 | nvidia_drm (GTX 1080) -> kwin_wayland, with Xwayland beside it | two display protocols live: Wayland and X11 through Xwayland | 2026-12-07, `lspci -k; pgrep -a kwin_wayland Xwayland` |
| 🪟 A window among others | 2 | kwin_wayland (xdg-shell), Xwayland for X11 clients | Wayland and X11 | 2026-12-07, `pgrep -a kwin_wayland Xwayland` |
| 🧱 Buffers on the GPU | 2 | libdrm, GBM and EGL through libglvnd to the nvidia driver | mesa installed beside nvidia-utils; libEGL.so found 14 times on disk | 2026-12-07, `pacman -Q mesa; ls /usr/share/vulkan/icd.d; find -name 'libEGL.so*'` |
| 🧊 Draw in 3D | 2 | Vulkan (nvidia_icd.json) and OpenGL through libglvnd | Vulkan and OpenGL; libvulkan.so found 21 times on disk | 2026-12-07, `ls /usr/share/vulkan/icd.d; find -name 'libvulkan.so*'` |
| 🎞️ Play video | 2 | ffmpeg and GStreamer; VA-API and VDPAU | ffmpeg, gstreamer; libavcodec.so 17 and libffmpeg.so 5 copies on disk | 2026-12-07, `pacman -Qq; find -name 'libavcodec.so*'` |
| 🌍 Know the person's choices | 2 | glibc locales, tzdata; the Settings portal | glibc's locale and ICU's; libicuuc.so found 18 times on disk | 2026-12-07, `pacman -Qq; find -name 'libicuuc.so*'` |
| 📋 Copy and paste | 2 | wl_data_device through kwin_wayland | the Wayland and X11 clipboards bridged by Xwayland; wl-clipboard and xclip for scripts | 2026-12-07, `pacman -Qq` |
| 🗂️ Let the person choose | 2 | the FileChooser and OpenURI portals | gtk and kde portal backends, each with its own dialog | 2026-12-07, `ls /usr/share/xdg-desktop-portal/portals` |
| 🈶 Speak the person's language | 2 | gettext and glibc; ICU | glibc and ICU; ICU's data (icudtl.dat) carried 11 times | 2026-12-07, `find -name icudtl.dat` |

*The world beside it, counted 2026-12-07:* 377 static site generators, 218 front-end frameworks in one benchmark, 49 CSS frameworks, 73 implementations of one Markdown, 84 document markup languages, 120 to 130 widget toolkits, 7647 crates in crates.io's gui category (needs-not-findable-2026-12-07).

## 4. Who in the world names each branch

The tree was found from the world's lists of what a program may ask for, read as leads, not taken whole. Each cell: how many needs of the branch the list names. No list covers every branch; each sees a program from one seat.

| Branch | Linux syscalls (strace classes) | POSIX.1-2024 | XDG portals | Android permissions and HALs | WASI | Fuchsia FIDL | Web APIs (MDN) | systemd | Wayland protocols |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 🧮 Compute | 6 | 2 | 0 | 1 | 6 | 2 | 3 | 3 | 0 |
| 💾 Keep state | 2 | 1 | 2 | 3 | 3 | 1 | 2 | 0 | 0 |
| 🔀 Send and read | 4 | 0 | 2 | 4 | 4 | 4 | 5 | 1 | 0 |
| 👂 Sense | 1 | 0 | 6 | 6 | 0 | 5 | 7 | 0 | 4 |
| 📣 Express | 0 | 0 | 3 | 17 | 0 | 14 | 15 | 0 | 8 |
| 🔍 Know | 2 | 1 | 3 | 4 | 1 | 3 | 2 | 2 | 0 |
| 🛡️ Be trusted | 1 | 0 | 4 | 4 | 1 | 1 | 5 | 4 | 0 |
| 🔁 Live | 1 | 0 | 2 | 4 | 0 | 1 | 1 | 4 | 1 |
| 🤝 Work with people | 0 | 0 | 5 | 7 | 0 | 2 | 8 | 0 | 3 |
| 🔭 Be watched | 0 | 0 | 0 | 2 | 2 | 4 | 1 | 3 | 0 |
| 🔀 Share state with others | 1 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 |

## 5. What was found

1. **No index on the machine is keyed by a need: man, pkg-config, ldconfig, busctl, osquery, AppStream answer names; debtags had needs and died of hand-tagging**
2. **A program's needs are one tree of 76 under act-on-state in ten branches; no world list covers it; duplication grows with height - 2D layout 14 providers here, the floor 1**
3. **A representation is a position in a chain, not a kind: read the composing layer where it can be reached; parsing costs F1 0.47 on PDF tables, 37 breaks in 27 scrapers a year**

<details><summary>No index on the machine is keyed by a need: man, pkg-config, ldconfig, busctl, osquery, AppStream answer names; debtags had needs and died of hand-tagging</summary>

*Asked:* What exists to find, one step away on one's own machine, what provides a need - and why it fails; what searching and duplication cost

Nothing on a Linux machine answers "what here provides need X". Every index is keyed by something else: man -k by page names (29863 here; "screen resolution" returns 0, and of 31 pages for "resolution" none is about the screen; kscreen-doctor, the tool of the running compositor, has no page), pkg-config by library names (1541), ldconfig by sonames (4478), pacman -F and apt-file by file names, busctl by vendor-chosen bus names (105 system, 168 user), osquery by facts about the machine (153 tables), AppStream by apps and their file types (its provides answers "which app opens image/png", never an API), Nix search by attribute and option names, devdocs, Zeal and Dash by symbols of a library already chosen. Two came near: Debian's debtags had a vocabulary of needs (use::, works-with::, interface::) and was retired in November 2023 because no one would keep the hand tags; Hoogle searches by type, a need stated formally, inside Haskell only. The portals are the one place a need is named and a provider chosen for it, for 33 needs of sandboxed apps.

The cost is measured: 61% of professional developers search more than 30 minutes a day, 22% more than an hour (Stack Overflow 2024); half lose more than 10 hours a week to friction (Atlassian 2025); design intent and program behaviour are the needs most deferred (Ko 2007). The duplication the author names is counted in the world on 2026-12-07: 377 static site generators, 218 front-end frameworks in one benchmark, 49 CSS frameworks, 73 CommonMark implementations, 84 document markup languages, 120 to 130 widget toolkits, 7647 crates in crates.io's gui category, 24 JSON implementations for Java alone; 82% of files in non-fork GitHub projects appear in another (Lopes 2017). Whether the duplication is caused by not finding is not measured by anyone found: the studies count copying and searching, not a rebuild that a search would have prevented. The author's claim is therefore a hypothesis with strong circumstantial support, not a measured cause.

*Material:* [research/the-tree-of-needs/2026-12-07/](../../research/the-tree-of-needs/2026-12-07/)

Ask: `tad q row --id needs-not-findable-2026-12-07`

</details>

<details><summary>A program's needs are one tree of 76 under act-on-state in ten branches; no world list covers it; duplication grows with height - 2D layout 14 providers here, the floor 1</summary>

*Asked:* Every need a computer program has, bottom up as one tree, with what provides each on this machine and how many duplicate it

A program's needs form one tree of 76 nodes under one floor, act on state (state and action, idea-koyaanisqatsi), in ten branches: compute, keep state, send and read, sense, express, know, be trusted, live, work with people, be watched (tad q program-needs). It was found from twelve of the world's lists, read as leads: strace's syscall classes (9 of 17 are needs), POSIX.1-2024's options, 33 XDG portals, 15 Android permission groups and about 50 HAL families, 30 WASI proposals, 272 Fuchsia FIDL libraries in about 98 families, MDN's 149 web APIs, systemd's unit types and resource groups, Wayland's protocols and freedesktop's 34 specs. No list covers the whole: each sees a program from where it sits - the kernel (run, memory, files, IPC, clocks), the gatekeeper (portals, permissions, systemd: what must be granted), the device maker (HAL, fuchsia.hardware), the web (closest to everything, ungrouped). Only Wayland splits showing into its lower needs (buffers, frame timing, colour, windows). The real hierarchies of needs (Google's SRE pyramid, Rogati's for AI) rank a team's maturity, not a program's needs; they gave only "bottom first" and the be-watched branch. The author's example holds and widens: show something on something -> on a screen -> know the screen, own the display, a window, GPU buffers, 2D, 3D, text, layout, widgets, interactive visuals, video, documents, frame timing, colour.

Measured on the author's CachyOS desktop 2026-12-07 (research/the-tree-of-needs/2026-12-07/measures-cachyos.txt): one kernel answers the floor; above it duplication grows with the need's height. Lay out in 2D has 14 providers (Blink carried 9 times - electron42, electron43, claude-desktop, vscodium, winboat, Steam's CEF, BeamNG's three, beside QtWebEngine - Gecko, WebKitGTK twice, GTK 2, 3 and 4, Qt Widgets and Quick, Pango, groff, md4c); widgets 9 toolkits; sound one server reached 15 ways; images 17 decoder packages under four layers; know the screen 11 ways to ask, know the hardware 12; JSON 11 parsers; TLS 6 and crypto 9 libraries; 5 package managers. 412 copies of 22 common libraries lie on disk (libSDL2 35, libgnutls 30, libssl 29, libfreetype 28, libcairo 28, libsqlite3 24, libharfbuzz 22). Where an owner sits at the seam the count is 1: the kernel, PipeWire's server, kwin's Wayland globals, the portals, systemd, journald.

*Material:* [research/the-tree-of-needs/2026-12-07/](../../research/the-tree-of-needs/2026-12-07/)

Ask: `tad q row --id needs-tree-2026-12-07`

</details>

<details><summary>A representation is a position in a chain, not a kind: read the composing layer where it can be reached; parsing costs F1 0.47 on PDF tables, 37 breaks in 27 scrapers a year</summary>

*Asked:* Is a representation data? The history and evidence of mixing state and data with how they are shown, and where one holds the line

The author's claim - a representation is composed on demand when someone looks; it is not data and not a source of truth; parsing it for data instead of reading the layer that composes it is the mistake - was named early and holds as a rule of direction. Engelbart's viewspecs (1968) changed the view and never the file; Reenskaug's MVC (1979) made the model the knowledge and the views many and disposable; Codd (1970) protected users from the internal representation, so storage too is a representation of the logical data; Nelson called the WYSIWYG screen a simulation of paper; McIlroy (1978) wanted output to be input, which works only while output is near its data. The costs of the mistake are measured: the best table extraction from PDF scores F1 0.47 (Meuschke 2023); 52% of 25398 public PDFs carry no structure (Luxembourg 2023); 27 scrapers met 37 breaking changes in a year (Lerman 2003); a spreadsheet's display parsing corrupted gene names in 19.6% of papers, 30.9% in 2021 (Ziemann 2016). The cures go two ways: the composing layer emits data (libxo, PowerShell's objects, ip -json, systemd's JSON, nushell; the web's JSON-LD beside the page on 51% of 2.4 billion pages), or the output is parsed from outside (jc, about 200 parsers, a stopgap by its author's words) - the mistake made a tool.

Where the line breaks: when the composing layer is gone or not ours (an old PDF, a foreign site, a letter) the representation is the only data and parsing it is right; when the question is "what was shown" (contracts, evidence, archives) the frozen representation is the record; when nothing composes it (plain text, a Markdown source, a poem) it is the source; and one layer's representation is the next one's data (TeX's DVI, a server's HTML). So representation is a position in a chain, not a kind of thing. The rule, amended: read the composing layer where it can be reached; a stored representation is a rebuildable cache or a record of what was shown, and says which. tad already holds it - rows are data, pages are rendered by queries and never edited; the-cli-claim-tested, 2026-12-02-one-is-the-join-among-owners, systemd-answers-as-a-table and actor-view-is-a-table each say "never parsed from text output". It is half held here today: of the 12 ways to know the hardware, six emit a JSON or key-value form of their own when asked (lsblk, lscpu, fwupdmgr, fastfetch, udevadm, lspci -vmm), each in its own schema, the rest only text; of the 11 ways to know the screen, kscreen-doctor -j emits JSON, xrandr, xdpyinfo, wayland-info and hwinfo text - while their owners (sysfs, udev, wl_registry) answer typed, measured 2026-12-07.

*Material:* [research/the-tree-of-needs/2026-12-07/](../../research/the-tree-of-needs/2026-12-07/)

Ask: `tad q row --id representation-not-data-2026-12-07`

</details>

## 6. A representation is composed, not read back

```mermaid
flowchart LR
    owner[("🗃️ the data<br/>rows, state, a model")]:::one -->|"composed on demand,<br/>the moment someone looks"| view["🖥️ a representation<br/>a page, a listing, a PDF"]:::few
    view -->|"seen by"| person(["🧑 a person"])
    program(["⚙️ another program"]) -->|"asks the composing layer:<br/>the owner's declared shape"| owner
    program -. "parses the representation:<br/>the mistake" .-> view
    view -. "kept only as a cache that can be rebuilt,<br/>or a record of what was shown" .-> kept[("📜 kept representation")]:::none
    classDef one fill:#dcfce7,stroke:#15803d,color:#111827
    classDef few fill:#fef9c3,stroke:#a16207,color:#111827
    classDef many fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef none fill:#f3f4f6,stroke:#9ca3af,color:#6b7280,stroke-dasharray:4 3
    classDef unknown fill:#ffffff,stroke:#9ca3af,color:#6b7280
```

*What to see: two arrows leave the other program. The solid one asks the layer that composes; the dotted one reads a picture of it, and breaks when the picture changes - F1 0.47 for tables read back from PDF, 37 breaks in 27 scrapers a year. Where the composing layer is gone or not ours, the dotted arrow is the only one left, and is then a marked workaround.*

## 7. The decision

**A program's needs are one tree of rows; what provides each is asked of its owners, never typed or parsed; duplicates are counted; a representation is composed, not data** (`2026-12-07-needs-are-rows-providers-are-asked`, 2026-12-07)

1. The tree of a program's needs is held as rows in one's base (program_needs: each need under the need it is a case of, from the floor act-on-state - every program is state and the action that changes it - to the most specific), small enough to read - 76 needs today - and grown by counting against the world's lists, never by copying one of them.

2. What provides a need here is never typed and never parsed: it is asked of the owners that already declare provision - the kernel, the compositor's Wayland globals, the portals, the packages' databases and pkg-config files, systemd's units - by the os-data reader, as one query: providers(need). Until it answers, provided_here is an observation with its day and command, as every observed value is.

3. Duplicates are shown, not forbidden: each need's providers are counted beside it, so the hundredth way to lay out 2D is chosen knowingly, as an option of one system (idea-koyaanisqatsi), or not made.

4. A representation is composed on demand from data and is not a source of truth: one reads the composing layer wherever it can be reached; a representation that is kept says which it is - a cache that can be rebuilt, or a record of what was shown. Parsing a representation is right only where its composing layer is gone or not ours, and then it is a marked workaround with an upstream item asking for the data. The page of this question is composed by a query from the rows, as every page of this base is.

5. A program's declared needs (argenv, 2026-12-07-needs-declared-once-made-true-by-their-owners) name the tree's needs, so the declaration, the question "what provides it" and the answer "what would I duplicate" share one vocabulary.

*Why.* The author's turn 2026-12-07-190334-the-tree-of-needs. Found (needs-tree-2026-12-07): the twelve lists each see a program from one seat and none covers it; the tree drawn from them has 76 needs; on the author's desktop the floor has one provider and the needs near the person have many - 2D layout 14, sound reached 15 ways, widgets 9, 412 copies of 22 libraries on disk - while needs with an owner at the seam (kernel, PipeWire's server, kwin's globals, portals, systemd) count one. Found (needs-not-findable-2026-12-07): no index here is keyed by a need; apropos returns nothing for "screen resolution"; debtags, the one vocabulary of needs, died of hand curation - so the vocabulary is kept small and the providers are read, not tagged. Found (representation-not-data-2026-12-07): the line was drawn by Engelbart, Reenskaug and Codd; crossing it costs F1 0.47 on PDF tables, 37 breaks in 27 scrapers a year, 20-31% of gene lists corrupted; it breaks where the composing layer is gone, where "what was shown" is the question, and where the text is its own source, so the rule is a direction with named exceptions. It extends 2026-12-02-one-is-the-join-among-owners (ask each owner in a declared shape) and the needs, actors and koyaanisqatsi decisions rather than replacing them.

<details><summary>What was weighed and not chosen</summary>

Taking one of the world's lists as the tree (the portals, WASI, Android's groups, MDN's index): each covers one seat - the gatekeeper, the sandbox, the device, the web - and MDN's 149 are ungrouped. Reviving debtags as hand tags: it ended in 2023 because nobody would keep them; providers read from owners need no keeping. Growing AppStream's provides first: worth an upstream item later, but AppStream describes apps, not what a program can call. A Hoogle-style search by type over Rust crates: right where a need is a type, not yet - "lay out 2D" is not one. Forbidding duplicates or choosing one layout engine for all: diversity has its reasons (resilience, experiment); seeing the count is the cure, the choice stays the person's. Filling providers by parsing tools' output (jc's way): it is the mistake the author names, and six of the twelve hardware tools here already give their own JSON - still twelve schemas where the owner has one. A tree by what rests on what: needs form a graph (layout, documents and widgets all rest on text; everything on the screen rests on the hardware), so the tree is drawn by "is a case of", and what a need rests on is a second relation - drawn for the screen branch on the page, kept as rows when a query needs it. The claim "a representation is never data" as absolute: the evidence names where it breaks, so it is held as a direction.

</details>

*Binds:* one-research; lab-tools (the os-data reader); argenv; every page of a tad base.

## 8. Next, and what proves each done

| Step | Waits on | Proof |
|---|---|---|
| argenv: a program's declared needs name the tree's needs (program_needs ids), so a declaration and the question what provides it share one vocabulary | argenv-declares-needs,providers-of-a-need | not said |
| lab-tools: the os-data reader answers what provides a need here - providers(need) read live from the owners that declare provision (kernel, Wayland globals, portals, packages, units), with how each was asked; never parsed from a listing | systemd-answers-as-a-table | research/the-tree-of-needs/2026-12-07/providers_of_a_need.rs |
| Measure where our own tools parse another program's printed output instead of asking its owner, and mark each: a workaround with an upstream item asking for structured output, or a record of what was shown | - | not said |
| Check the tree's coverage by counting: every name of the twelve lists (about 700 - syscall classes, portals, Android groups and HALs, WASI, FIDL families, web APIs, systemd groups, Wayland protocols, freedesktop specs) tagged with a need; an untagged name is a gap | - | not said |

Ask: `tad q next --about the-tree-of-needs`

## 9. Where it came from

*The author, 2026-12-07T19:03:34+01:00:* "and all computer specific needs should be researched discovered and listed, all basic needs bottom up, like displaying something on a something and more specific detailes: on a screen, something more specific like 2d, 3d graphics, objects, drawings and so on, ; interactive visuals , and their lower needs of knowing how to work with some hardware, whats the screen resolution, send something to something, read something from something. again all of the needs bottom up gathered, reasoned about and gathered into one basic tree with a diagram where it will suite, with visual icons where they will suit. and this as an example that if all this were transparent and "one click away" to for being discovered on ones own machine (instead of bigillion stackoverflows, googling hours, tutorials, videos, pages, documentations and so on) far less if any would make 100 duplicating ways of laying out 2d layout like bootstrap, react, vue, latex, libreoffice, docs, markdowns and all that mess where people confuse states, data, with representation, where representation is what is composed on demand the moment someone looks, but its not data, its not a source of truth, needs to be an idiot to parse representation for data instead of its underlying data composition layer, and so on." (`tad q row --id 2026-12-07-190334-the-tree-of-needs`)

*He gave it no name; it was named the-tree-of-needs when it was handed on, and is renamed if he names it.*

<details><summary>The 56 sources, each with what was taken and the day it was read</summary>

- [AOSP platform/hardware/interfaces](https://android.googlesource.com/platform/hardware/interfaces/+/refs/heads/main) - Read 2026-12-07: 56 directories, about 50 HAL families - audio, camera, graphics, sensors, vibrator, keymaster, neuralnetworks
- [Manifest.permission_group](https://developer.android.com/reference/android/Manifest.permission_group) - Read 2026-12-07: 15 groups - people's data (contacts, calendar, SMS, calls), senses (camera, microphone, location, sensors), storage, nearby devices, notifications
- [AppStream specification](https://www.freedesktop.org/software/appstream/docs/) - Read 2026-12-07: metadata about components, the same across distros, used by GNOME Software, Discover, Flathub.
- [State of Developer Experience 2025](https://www.atlassian.com/blog/developer/developer-experience-report-2025) - 3500 developers: 50% lose more than 10 hours a week to friction (33% a year before); searching for information named among the causes
- [awesome-css-frameworks](https://github.com/troxler/awesome-css-frameworks) - Read 2026-12-07: 49 CSS frameworks, 13 marked stalled
- [Bringing the Unix Philosophy to the 21st Century](https://blog.kellybrazil.com/2019/11/26/bringing-the-unix-philosophy-to-the-21st-century/) - jc parses about 200 commands' text into JSON - by its author's words a stopgap until the tools emit JSON themselves
- [A Relational Model of Data for Large Shared Data Banks (Communications of the ACM 13(6))](https://www.engineering.upenn.edu/~zives/03f/cis550/codd.pdf) - read 2026-12-02: Users must be protected from the internal organisation of data; ordering, indexing and access-path dependence are to be removed; row order is immaterial; redundancy is defined by derivability and consistency as a checkable state.
- [List of CommonMark implementations](https://github.com/commonmark/commonmark-spec/wiki/List-of-CommonMark-Implementations) - Read 2026-12-07: 73 implementations of one Markdown in 33 languages, 49 maintained
- [crates.io API: keywords and categories](https://crates.io/api/v1/keywords/json) - Read 2026-12-07: crates tagged json 2280, markdown 2220, gui 3822, layout 640; the gui category holds 7647 crates
- [D-Bus Specification](https://dbus.freedesktop.org/doc/dbus-specification.html) - a message bus over unix sockets; values typed by signatures, descriptors passed as UNIX_FD, each object answers Introspect with an XML interface description
- [Sunsetting Debtags](https://lists.debian.org/debian-devel/2023/11/msg00226.html) - Debian's faceted tags - use::, works-with::, interface:: - a vocabulary of needs tagged by hand, retired when no maintainer came forward
- [The Elm Architecture](https://guide.elm-lang.org/architecture/) - Read 2026-12-07: update takes a message and the model and gives the next model - interfaces built directly on state and action (Redux the same as a reducer).
- [View control: viewspecs](https://dougengelbart.org/content/view/218) - NLS's viewspecs change how the structure is shown and have no effect on the file - the line between data and representation, demonstrated in 1968
- [Event Sourcing](https://martinfowler.com/eaaDev/EventSourcing.html) - Read 2026-12-07: the actions are stored and the state is a fold over them.
- [freedesktop.org specifications](https://specifications.freedesktop.org/) - Read 2026-12-07: 34 specifications - where to keep things (basedir), being found (desktop entry, MIME, autostart), the desktop's gestures (notification, clipboard, trash, secret)
- [Fuchsia FIDL reference](https://fuchsia.dev/reference/fidl) - Read 2026-12-07: 272 libraries in about 98 families; hardware 70, ui 18, net 11, bluetooth 11; families of their own for intl, fonts, accessibility, memory pressure, tracing
- [Hoogle](https://hoogle.haskell.org) - Read 2026-12-07: search by type signature - a need stated formally and searched, inside one language.
- [Static site generators](https://jamstack.org/generators/) - Read 2026-12-07: 377 static site generators listed (a hand count)
- [jc](https://github.com/kellyjonbrazil/jc) - read 2026-12-07: about 200 parsers turning other tools' printed text into JSON - structure recovered after the fact
- [js-framework-benchmark: frameworks/keyed](https://github.com/krausest/js-framework-benchmark) - Read 2026-12-07 through the GitHub API: 218 keyed front-end framework implementations of one benchmark
- [Introducing JSON](https://www.json.org/json-en.html) - Read 2026-12-07: 24 JSON implementations listed for Java, 22 for C
- [Literate Programming](https://www.cs.tufts.edu/~nr/cs257/archive/don-knuth/literate.pdf) - From the known record (not opened 2026-12-07): WEB weaves prose and code chunks into a document and tangles them into a program - the code inside the idea's text, in one reading order
- [Information Needs in Collocated Software Development Teams](https://faculty.washington.edu/ajko/papers/Ko2007InformationNeeds.pdf) - 17 developers watched for two months: 21 kinds of information need; design intent and program behaviour the most deferred, often because only an absent coworker knew
- [Wrapper Maintenance: A Machine Learning Approach](https://arxiv.org/abs/1106.4872) - 27 scrapers watched a year met 37 changes of their sources that broke them
- [libxo: Introduction](https://libxo.readthedocs.io/en/latest/intro.html) - read 2026-12-02: one set of xo_emit calls renders text, XML, JSON or HTML chosen at run time by --libxo; same code path and format strings for all styles.
- [DéjàVu: a map of code duplicates on GitHub](https://doi.org/10.1145/3133908) - 428 million files in 4.5 million non-fork projects, about 85 million unique; duplicated files: JavaScript 94%, C++ 73%, Python 71%, Java 40%
- [PDFs often inaccessible on most visited websites](https://accessibilite.public.lu/en/news/2023-04-28-des-pdf-majoritairement-inaccessibles) - 52% of 25398 public-sector PDFs carried no tags: their structure was not in the file
- [inotify(7), fanotify(7)](https://man7.org/linux/man-pages/man7/inotify.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: filesystem events delivered as reads; fanotify can also grant or deny access and hands over a descriptor of the file
- [proc_locks(5)](https://man7.org/linux/man-pages/man5/proc_locks.5.html) - /proc/locks lists every file lock with the holder's pid (OFD locks show -1) and blocked waiters; no time, no why. Read 2026-12-07.
- [UNIX Time-Sharing System: Foreword (BSTJ 57:6)](https://danluu.com/mcilroy-unix/) - read 2026-12-07 (transcription): do one thing well; expect the output of every program to become the input to another, as yet unknown, program; don't insist on interactive input
- [Web APIs](https://developer.mozilla.org/en-US/docs/Web/API) - Read 2026-12-07: 149 APIs in one alphabetical list, ungrouped - the widest list of a program's needs
- [A Benchmark of PDF Information Extraction Tools](https://arxiv.org/abs/2303.09957) - The best table extraction from PDF scored F1 0.47 (Adobe Extract), Camelot 0.30, Tabula 0.28; tables the worst element for every tool
- [Monad Manifesto](https://mail.jsnover.com/Docs/MonadManifesto.pdf) - read 2026-12-07: the text model 'reflects the state of the technology available when it emerged'; prayer-based parsing of output; the parser driven by the request object's attributes, the same cmdlets driving GUI consoles
- [Project Xanadu (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Project_Xanadu) - Nelson: software simulates paper; transclusion keeps a quote a reference to its source, never a copy of how it looked
- [osquery repository: specs directory, LICENSE, foundation repository](https://github.com/osquery/osquery/tree/master/specs) - read 2026-12-02: 56 cross-platform, 46 Linux and 57 POSIX .table specs; licence Apache-2.0 OR GPL-2.0-only; AArch64 CI badge; an osquery/foundation repository holds a charter.
- [POSIX.1-2024 Base Definitions, chapter 2: Conformance](https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap02.html) - Read 2026-12-07: 30 optional system-interface options and 8 utility options - memory locking, message passing, shared memory, scheduling, spawn, IPv6
- [The original MVC reports (Thing-Model-View-Editor)](https://duo.uio.no/handle/10852/9621) - The model holds the knowledge; views present it, many to one model; his own page answered 404 on 2026-12-07
- [The AI Hierarchy of Needs](https://www.scribd.com/document/586602716/The-AI-Hierarchy-of-Needs) - Collect, move and store, explore, label, learn - bottom first; read from a copy, the original was not reached
- [Text Output Is Not a Contract](https://devblogs.microsoft.com/powershell/?p=5531) - read 2026-12-07: what a command prints for people is not a contract; scripts must take objects
- [2024 Developer Survey: professional developers](https://survey.stackoverflow.co/2024/professional-developers) - Time spent searching for answers a day (n=3803): 61% over 30 minutes, 22% over an hour; 63% over 30 minutes in 2023
- [Site Reliability Engineering, Part III: the service reliability hierarchy](https://sre.google/sre-book/part-III-practices/) - Maslow applied to a service: seven levels with monitoring at the base and the product at the top - about a team's maturity, not a program's needs
- [strace(1): -e trace=%class](https://github.com/strace/strace/blob/master/doc/strace.1.in) - Read 2026-12-07: syscalls grouped into 17 classes, nine of them needs - %file %process %network %signal %ipc %desc %memory %creds %clock; syscalls(2) itself is a flat list of about 484
- [systemd.resource-control(5), systemd.exec(5), systemd(1)](https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html) - Read 2026-12-07 (systemd 262): 11 unit types; exec in 13 option groups, resource-control in 7 (memory, processes, network, devices, cgroups, pressure, coredump)
- [WASI 0.3](https://bytecodealliance.org/articles/WASI-0.3) - Read 2026-12-07 (by a researcher): async in the Component Model, ratified June 2026 - languages meet at typed interfaces, not one program structure
- [WASI Proposals](https://github.com/WebAssembly/WASI/blob/main/docs/Proposals.md) - Read 2026-12-07: 30 proposals; phase 3 clocks, random, filesystem, sockets, cli, http; phase 2 keyvalue, nn, webgpu, i2c, messaging, runtime-config, timezone
- [Wayland Explorer: protocols](https://wayland.app/protocols/) - Read 2026-12-07: core 1, stable 5, staging 31; the only list that splits showing into buffers, frame timing, colour, scale and windows; kwin offered 68 globals here
- [WDC JSON-LD, Microdata, RDFa Data Corpus 2024](https://www.uni-mannheim.de/dws/news/wdc-json-ld-microdata-rdfa-data-corpus-2024-published) - 51% of 2.4 billion pages carry structured data (5.7% in 2010); JSON-LD, 70% of it, is a block of data beside the page, not woven into it
- [ParsingLs](https://mywiki.wooledge.org/ParsingLs) - Read 2026-12-07: ls output cannot be split back into names, as names may hold newlines; ask the filesystem (globs, find -print0, stat)
- [Comparison of browser engines (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Comparison_of_browser_engines) - Read 2026-12-07: 4 stable layout engines (Blink, Gecko, WebKit, NetSurf), 3 experimental, 8 discontinued
- [List of document markup languages (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/List_of_document_markup_languages) - Read 2026-12-07: 84 document markup languages - TeX, LaTeX, ConTeXt, troff, Typst, Lout among them; 20 lightweight markups compared
- [List of widget toolkits (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/List_of_widget_toolkits) - Read 2026-12-07: about 160 entries, 120 to 130 distinct toolkits
- [XDG Desktop Portal API reference](https://flatpak.github.io/xdg-desktop-portal/docs/api-reference.html) - Read 2026-12-07: 33 org.freedesktop.portal interfaces, each one thing a sandboxed app must ask for; 28 answered on the author's desktop by the gtk, kde, kwallet and plasmanotify backends
- [What do developers search for on the web?](https://doi.org/10.1007/s10664-017-9514-4) - 60 developers' queries and 235 engineers surveyed: 34 search tasks in 7 groups, one of them reusing third-party code
- [Standards](https://xkcd.com/927/) - The folk statement: 14 competing standards, one more to unite them, now 15
- [CSS Zen Garden](https://csszengarden.com/) - One HTML document, hundreds of stylesheets: one structure, many representations
- [Gene name errors are widespread in the scientific literature](https://genomebiology.biomedcentral.com/articles/10.1186/s13059-016-1044-7) - A spreadsheet's display parsing turned gene names (SEPT2) into dates and stored them: errors in 19.6% of papers with gene lists, 30.9% in 2021's follow-up

</details>

