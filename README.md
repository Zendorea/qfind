# qfind

Fuzzy-find music in your [Qmmp](https://qmmp.ylsoftware.com/) library from the terminal and add it to the Qmmp playlist.

Qmmp's built-in Library window is a fixed Artist > Album > Track tree with no sorting or filtering by format or genre. `qfind` reads the SQLite database that Qmmp's Library plugin already keeps, shows it in [fzf](https://github.com/junegunn/fzf), and sends what you pick to the running Qmmp with `qmmp --enqueue`. It never writes to your library, your files or Qmmp's settings.

```
$ qfind -f flac electro
tracks> electro
First Track                             │ Artist One               │ Some Album                     │ 2008 │ Electronic   │ FLAC 800k │   2
Second Track                            │ Artist Two               │ Another Album                  │ 2003 │ Electronic   │ MP3 320k  │   6
...
```

## Features

- Aligned columns (title first, then artist, album, year, genre, format, track), CJK-width aware. The preview pane sits on the right, and moves below the list when the window is narrower than 100 columns; `Ctrl-/` hides or shows it.
- Three views: tracks, albums, artists. Switch with `Alt-1/2/3`; picking an album or artist adds all its tracks.
- Re-sort on the fly: artist, album, year, genre, recently added, random.
- Filter by file type (`-f flac -f m4a`) and genre (`-g jazz`).
- Genre grouping: dozens of messy tags ("Electro House", "Electronica", "Dance/Electronic") collapse into one group through an editable regex file.
- Hides non-music entries (zip, rar, ...) unless you pass `--all`.
- De-duplicates by default: when the same recording (same artist, title and length) is in the library more than once, only the best-quality copy is listed, with a `(+N)` marker for the hidden copies. Lossless beats lossy, then higher bit depth and sample rate, then higher bitrate. The Format column shows what you are getting (`FLAC 818k`, `MP3 320k`). Album view still lists every track of a release so albums stay complete. Use `--all-copies` to see every copy.
- Preview pane with codec, sample rate, bit depth, bitrate, duration and cover art (embedded art or `cover.jpg`/`folder.jpg`).
- `-r N`: add N random matches without opening the picker, for example `qfind -f flac -g rock -r 50`.
- Presets: saved option sets, `qfind -p lossless`.

## Requirements

- Python 3.8+ (standard library only)
- [fzf](https://github.com/junegunn/fzf) 0.40+
- [Qmmp](https://qmmp.ylsoftware.com/) with the **Library** plugin enabled and scanned (Settings > Plugins > General > Library, then "Update library")
- Optional: `ffmpeg` and `ffprobe` (audio details, embedded cover art) and [chafa](https://hpjansson.org/chafa/) (draws cover art in the terminal)

## Install

```sh
git clone https://github.com/Zendorea/qfind.git
install -m 755 qfind/qfind ~/.local/bin/qfind
```

`qfind` looks for the database at `~/.config/qmmp/library.sqlite`. Override it with `QFIND_DB=/path/to/library.sqlite`. To use a different player command, set `QFIND_PLAYER`.

## Usage

```
qfind [options] [initial search text]

  -f, --format EXT     only this file type; repeat for several
  -g, --genre TEXT     only this genre (grouped name or raw tag)
  -m, --mode MODE      track (default), album or artist
  -a, --albums         same as --mode album
  -r, --random N       add N random matches, no picker
  -p, --preset NAME    apply a saved option set
      --replace        replace the playlist instead of appending
      --print          print file paths instead of sending them to Qmmp
      --all            include non-music entries
      --no-cover       no cover art in the preview
      --list-genres    list grouped genres with counts
      --list-presets   list presets
```

Keys in the picker:

| Key | Action |
|---|---|
| `Tab` | mark or unmark an entry |
| `Enter` | append marked entries (or the current one) to the Qmmp playlist |
| `Alt-Enter` | replace the playlist with them and start playing |
| `Ctrl-D` | add the whole album of the current track |
| `Ctrl-A` `Ctrl-L` `Ctrl-Y` `Ctrl-G` `Ctrl-N` `Ctrl-R` | sort by artist, album, year, genre, recently added, random |
| `Alt-1` `Alt-2` `Alt-3` | tracks, albums, artists view |

The search box matches every visible column (artist, album, year, genre, title). The file type is not a column, so use -f for that.

## Look and colours

Columns are colour-coded: bold titles, artists in blue, albums in italics, genres in purple, and the format in green for lossless or amber for lossy files. A red `+N` after a title counts the hidden duplicate copies. The window has a rounded border and the preview border shows the focused album.

- `QFIND_THEME=night` (default) is a dark blue theme, `QFIND_THEME=winamp` is green-on-black, and `QFIND_THEME=none` keeps your own `FZF_DEFAULT_OPTS` colours while still colouring the columns.
- `NO_COLOR=1` (see [no-color.org](https://no-color.org)) or `QFIND_THEME=plain` turns all colours off.

## Configuration

Both files are created on first run in `~/.config/qfind/`.

`genres.map` maps genre tags to groups, one `regex => Group` per line. The first match wins and unmatched genres keep their own name. Check the result with `qfind --list-genres`.

`presets` holds one `name: options` per line:

```
lossless: -f flac -f wv -f ape -f aif -f aiff -f wav
electronic-flac: -f flac -g Electronic
mix50: -r 50
```

The preview arranges itself for the pane's shape: when the pane is on the right (tall and narrow) the info is at the top left with the cover below it; when it sits below the list (wide and short) the info is on the left and the cover on the right at full height. It redraws when you resize the window. In kwi, Ghostty and Kitty, `qfind` detects the terminal and draws the real image with Kitty Unicode placeholders, so fzf lays it out like text and old covers never stack. Other terminals get character art from [chafa](https://hpjansson.org/chafa/). If the picture looks squashed or stretched, set `QFIND_CELL_ASPECT` (cell height divided by width, default 2.1). Other terminals use chafa's own detection, with a high-quality character-art fallback. Force a format with `QFIND_IMG=kitty`, `sixels`, `iterm` or `symbols`, or turn covers off with `--no-cover`. If covers stack up in your terminal, use `QFIND_IMG=symbols`.

## Notes

- After you add music, run "Update library" in Qmmp. `qfind` only sees what Qmmp has indexed.
- The file type filter looks at the file extension, so it says nothing about audio quality.
- Qmmp must be installed; `qmmp` starts if it isn't already running.

## License

MIT. See `LICENSE`.

Written with AI assistance (Kiro) and reviewed and run by the author.
