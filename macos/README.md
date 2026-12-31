# Steamless CLI for macOS (.NET 10)

Native macOS CLI build and `.app` bundle wrapper for `atom0s/Steamless` v3.1.0.5 targeting `net10.0`.

## Requirements
- .NET 10 SDK (`dotnet`)

## Build

```zsh
chmod +x macos/build-app.sh
./macos/build-app.sh
```

This builds `Steamless.CLI.dll` with `SharpDisasm` 1.1.11 (excluding WPF-only files used by the Windows GUI) and packages `macos/dist/Steamless.app`.

## Usage

```zsh
~/Applications/Steamless.app/Contents/MacOS/Steamless --help
~/Applications/Steamless.app/Contents/MacOS/Steamless --keepbind --keepstub /path/to/game.exe
```
