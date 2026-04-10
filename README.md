# Flying Grimaces

A native Mac OS 8.5 screensaver featuring chrome-winged Grimaces drifting across your vintage iMac screen, with occasional Hamburglar cameos. Built as a loving homage to Berkeley Systems' iconic **Flying Toasters** (1989).

![Flying Grimaces running on 1998 iMac G3](demo.gif)

## Features

- **10 sprite frames** created with SpriteCook AI
- **Parallax depth system** - large sprites move faster than small ones for realistic flight dynamics  
- **Chrome wings** - faithful to the original Flying Toasters aesthetic
- **Hamburglar cameos** - occasional appearances add variety to the flock
- **Period-authentic QuickDraw rendering** - native PowerPC code using classic Mac APIs
- **Configurable via control panel** - adjust speed, sprite count, and Hamburglar frequency (After Dark version)
- **43KB binary** - minimal footprint, zero dependencies beyond Mac OS 8.5

## System Requirements

- iMac G3 (PowerPC) or compatible vintage Mac
- Mac OS 8.5 or later
- ~1MB RAM for sprite animation
- Works best when other applications are quit first (classic Mac OS window layering)

## Quick Start

### Option 1: Download Pre-built Binary
1. Download `FlyingGrimaces.bin` from [Releases](releases)
2. Transfer to your vintage Mac via HTTP, floppy, ZIP disk, etc.
3. Decode the MacBinary file using Stuffit Expander
4. Double-click `FlyingGrimaces` to launch
5. Click or press any key to exit

### Option 2: Build from Source
See [Building](#building) section below.

## Building

### Prerequisites

- Modern Mac (Intel or Apple Silicon) running macOS
- [Retro68](https://github.com/autc04/Retro68) cross-compilation toolchain
- Python 3 with Pillow: `pip install Pillow`
- CMake (usually installed with Retro68)

### Build Steps

1. **Clone and setup:**
   ```bash
   git clone https://github.com/yourusername/flying-grimaces.git
   cd flying-grimaces
   mkdir build && cd build
   ```

2. **Generate sprite data:**
   ```bash
   python3 ../png_to_header.py ../sprites
   ```

3. **Configure and compile:**
   ```bash
   cmake .. -DCMAKE_TOOLCHAIN_FILE=$HOME/Retro68-build/toolchain/powerpc-apple-macos/cmake/retroppc.toolchain.cmake
   make
   ```

4. **Transfer to vintage Mac:**
   ```bash
   # Serve the MacBinary file
   python3 -m http.server 8080
   
   # Download on vintage Mac, then decode with Stuffit Expander
   ```

## Technical Architecture

### Sprite Pipeline
- **Input:** 10 PNG sprites (4 large Grimace, 4 small Grimace, 2 Hamburglar frames)
- **Processing:** Custom Python converter snaps colors to Mac System 8-bit palette
- **Transparency:** Magenta (`#FF00FF`) sentinel with tolerance for compression artifacts
- **Output:** Compiled C arrays with separate pixel/mask data

### Animation System
- **Frame rate:** 60fps with TickCount() timing
- **Sprite management:** 12 concurrent sprites with randomized parameters
- **Movement:** Right-to-left drift at 3-7 pixels/frame
- **Recycling:** Sprites wrap and respawn with new random properties

### Rendering
- **Graphics API:** Classic QuickDraw using `SetCPixel()` 
- **Window management:** Borderless fullscreen window with `plainDBox`
- **Memory:** Handle-based state allocation for code resource compatibility

## Project Structure

```
flying-grimaces/
├── flying_grimaces.c          # Main application code
├── CMakeLists.txt            # Build configuration  
├── png_to_header.py          # Sprite converter
├── sprites/                  # Source PNG artwork
│   ├── grimace_lg_1.png     # Large Grimace frames (48×48)
│   ├── grimace_sm_1.png     # Small Grimace frames (32×32)  
│   └── hamburglar_1.png     # Hamburglar frames (48×32)
└── README.md                # This file
```

## Development Notes

### Classic Mac Quirks
- **Window layering:** Mac OS 8.5 requires quitting other apps for proper fullscreen behavior
- **Resource forks:** MacBinary encoding preserves both data and resource forks during HTTP transfer
- **Memory management:** Uses `Handle` allocation since code resources can't have globals

### Cross-compilation Pipeline
```
Modern Mac → Retro68 GCC → PowerPC Assembly → MakePEF → Rez → MacBinary
```

### Performance
- **Optimization:** Per-pixel rendering via `SetCPixel` is simple and fast enough for 233MHz G3
- **Memory footprint:** Minimal Handle-based state management
- **Hardware acceleration:** Native PowerPC execution, no 68K emulation layer needed

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Make your changes (sprite art, code improvements, etc.)
4. Test on actual vintage hardware if possible
5. Submit a pull request

### Adding New Characters
To add Birdie, Ronald, or other McDonaldland characters:
1. Create sprite frames following the naming convention
2. Add new `SPRITE_KIND_*` constant in the header
3. Update `spawn_sprite()` function with new character logic
4. Rebuild sprite header: `python3 png_to_header.py sprites`

## License

MIT License - see [LICENSE](LICENSE) for details.

## Credits

- **Sprite artwork:** Created using [SpriteCook](https://spritecook.ai) by [@grilliottodd](https://twitter.com/grilliottodd)
- **Cross-compilation:** [Retro68](https://github.com/autc04/Retro68) toolchain
- **Build system:** [CMake](https://cmake.org) by [@Kitware](https://twitter.com/Kitware)
- **Inspiration:** Berkeley Systems' Flying Toasters (1989)
- **Creator:** [@maddiedreese](https://twitter.com/maddiedreese)

## Known Issues

- Requires quitting other applications for proper fullscreen behavior on Mac OS 8.5
- Third-party dock/launcher utilities may remain visible over the screensaver
- Menu bar occasionally shows through on some Mac OS versions

## Related Projects

- [Retro68](https://github.com/autc04/Retro68) - Cross-compiler for classic Macs
- [SpriteCook](https://spritecook.ai) - AI-powered sprite creation tool

---
