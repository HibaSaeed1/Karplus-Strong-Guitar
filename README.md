# Guitar String Synthesis & Melody Player (MATLAB)

A MATLAB project that synthesizes guitar string sounds from scratch using the
**Karplus-Strong algorithm**, then sequences the generated notes into a short
melody with an interactive GUI player (pitch shift, loudness boost, echo, and
a live waveform display).

Built as a Signals & Systems Complex Engineering Problem (CEP).

## How it works

1. **`src/GuitarNotes.m`** — generates six guitar open-string notes
   (E2, A2, D3, G3, B3, E4) using the Karplus-Strong plucked-string algorithm:
   a burst of noise is fed through a delay line with averaging + feedback,
   which physically models the decay of a plucked string. Each note is
   written out as a `.wav` file.
2. **`src/melody.m`** — loads those note recordings, layers/delays them for
   resonance and smoothing, arranges them into a short melody, and writes the
   result to `audio/melody.wav`. It also opens a GUI with playback controls:
   - **Normal** – play as-is
   - **Pitch Up / Pitch Down** – resample playback rate
   - **Loudness Boost** – amplify
   - **Echo** – layered delayed copies
   - A live waveform plot updates while the audio plays.

## Requirements

- MATLAB (R2018b or later recommended)
- Audio Toolbox (for `audioread`, `audiowrite`, `audioplayer`)

## Usage

```matlab
% 1. Generate the raw guitar note samples
run('src/GuitarNotes.m')

% 2. Build the melody and launch the player GUI
run('src/melody.m')
```

Run both scripts from a folder where the generated `.wav` note files are
accessible (or copy them into `audio/` and adjust paths), since `melody.m`
reads the note files produced by `GuitarNotes.m`.

## Project structure

```
.
├── src/
│   ├── GuitarNotes.m     # Karplus-Strong string synthesis
│   └── melody.m          # Melody sequencing + GUI player
├── audio/
│   ├── E2.wav, A2.wav, D3.wav, G3.wav, B3.wav, E4.wav   # generated notes
│   └── melody.wav        # final rendered melody
└── docs/
    ├── CEP_Report.pdf          # full project report
    └── Report_Explanation.pdf  # supplementary explanation
```

## Background

The [Karplus-Strong algorithm](https://en.wikipedia.org/wiki/Karplus%E2%80%93Strong_string_synthesis)
models a plucked string by feeding an initial burst of noise through a
short delay line with feedback and averaging. The delay length sets the
pitch, and the averaging acts as a simple low-pass filter that mimics the
natural decay and damping of a real string.

## License

MIT — see [LICENSE](LICENSE).
