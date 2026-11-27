{ pkgs, lib, ... }:

let
  # Runtime dependencies for Bevy, Winit, Vulkan rendering, and Audio
  runtimeLibs = with pkgs; [
    # Graphics & Mesa Drivers
    mesa
    vulkan-loader
    libGL

    # Wayland & Desktop
    wayland
    libxkbcommon

    # System & Audio
    alsa-lib
    udev
    libpulseaudio
    pipewire

    # XWayland Fallback Libraries
    xorg.libX11
    xorg.libXcursor
    xorg.libXrandr
    xorg.libXi
  ];
in
{
  # Build-time toolchain, headers, and utilities
  packages = with pkgs; [
    # Rust Toolchain
    rustc
    cargo
    rust-analyzer
    clippy

    # Native Build Tools
    pkg-config
    cmake

    # Wayland Development Specs
    wayland
    wayland-protocols

    # Vulkan & Mesa Specs + Utilities
    vulkan-headers
    vulkan-loader
    vulkan-tools # Provides vulkaninfo
    mesa

    # System & Audio Dev Headers
    libxkbcommon
    alsa-lib.dev
    udev.dev
    libpulseaudio
  ];

  env = {
    # Dynamic library lookup path for linked binaries
    LD_LIBRARY_PATH = lib.makeLibraryPath runtimeLibs;

    # Expose .pc files to cargo build scripts via pkg-config
    PKG_CONFIG_PATH = lib.makeSearchPathOutput "dev" "lib/pkgconfig" (
      with pkgs;
      [
        wayland
        wayland-protocols
        mesa
        vulkan-loader
        libxkbcommon
        alsa-lib
        udev
        libpulseaudio
        xorg.libX11
        xorg.libXcursor
        xorg.libXrandr
        xorg.libXi
      ]
    );

    # Explicitly configure Winit for Wayland under Niri
    WINIT_UNIX_BACKEND = "wayland";
  };

  processes = {
    run.exec = "cargo run --features bevy/dynamic_linking";
  };
  enterShell = ''
    echo "Rust: $(rustc --version)"
  '';
}
