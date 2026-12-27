"""Trailer v7 (27/12/2026): the whole game told by its voice, with the subtitles in Spanish.
The voice speaks English (the game's only recording); every phrase shows its Spanish as it is said, on the
game's own band of paper. One piece of music, What Breaks, Returns from 40 s: the Mother breaks on its hit
(44.0 s of the cut), it is whole and at its fullest from 55 s, and falls silent at 80 s, for the title.

1. Record the shots at 1080p into Builds/trailer/v7 (tools/trailer_shot.tscn; barrier, seconds, edge):
   SHOOT below has them; the window needs an override.cfg of 1920x1080 while recording.
2. python tools/trailer_v7.py          -> Builds/trailer/v7/just_tap_trailer_v7_es.mp4 and its .srt
   python tools/trailer_v7.py clean    -> the same cut without burned subtitles (to upload with the .srt)
Needs Pillow and numpy; ffmpeg from the PATH or from winget.
"""
import glob
import os
import shutil
import subprocess
import sys
import wave

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Builds", "trailer", "v7")
FFMPEG = shutil.which("ffmpeg") or glob.glob(os.path.expandvars(
    r"%LOCALAPPDATA%\Microsoft\WinGet\Packages\Gyan.FFmpeg*\ffmpeg*\bin\ffmpeg.exe"))[0]
SHOOT = {"gris": "3 22", "raiz": "13 24", "espiral": "22 22", "bucle": "29 46", "marea": "70 26", "cielo": "79 34",
         "madre": "90 58", "ballena": "45 26 edge", "hoyo": "95 16", "caida": "100 48 edge", "alba": "108 36", "casa": "119 32"}

SONG_FROM = 40.0
END = 80.0       # the drop: the title on paper
TITLE = 8.5
T = 0.5          # dissolve
W, H = 1920, 1080
RATE = 48000
VOICE_DB = -14.0  # every voice's level while it speaks (RMS)
DUCK = 12.0      # dB
INK, PAPER = (59, 56, 53), (235, 230, 222)

# (when it starts, shot, from where in the shot)
SHOTS = [
    (0.0, "gris", 4.6),        # the line, the taps, the first barriers
    (8.0, "raiz", 8.0),
    (14.5, "espiral", 12.5),   # red: the spiral winds in
    (18.0, "bucle", 5.6),      # the ring breaks, and another closes
    (24.2, "bucle", 26.4),     # the petals
    (30.2, "marea", 11.2),     # the turtle under the sand
    (36.0, "cielo", 14.2),     # let go: the sky opens
    (42.0, "madre", 22.62),    # gold in the cracks; she breaks on the song's hit
    (47.3, "madre", 36.0),     # whole again, standing
    (50.0, "madre", 41.6),     # the light on her palm
    (55.4, "ballena", 8.0),    # the whale, where the song is at its fullest
    (60.4, "hoyo", 6.5),
    (64.2, "caida", 30.5),     # inside the hole, and out on its other side
    (72.2, "alba", 20.5),      # the sun
    (76.2, "casa", 15.0),      # home
]

# (when, voice file, [(from, to, Spanish)]): from and to in seconds of the voice, at its own pauses
VOICES = [
    (0.8, "vo_tr_01", [(0.0, 3.4, "Esta es la historia de un día gris."), (3.8, 6.0, "Tal vez… uno como el tuyo.")]),
    (8.0, "vo_tr_02", [(0.0, 2.7, "No empieza con nada grande."), (2.85, 4.4, "Solo un toque."), (4.6, 6.4, "Y después… otro.")]),
    (18.4, "vo_08", [(0.0, 4.6, "Vuelve y vuelve, ¿no?")]),
    (24.3, "vo_09", [(0.0, 2.7, "El enojo es energía…"), (2.8, 5.4, "…que todavía no encontró su camino.")]),
    (30.5, "vo_23", [(0.0, 2.2, "Está bien estar triste…"), (2.4, 5.1, "…y seguir al mismo tiempo.")]),
    (36.2, "vo_12", [(0.0, 3.0, "Respira…"), (3.3, 5.8, "…y suéltalo.")]),
    (42.0, "vo_tr_04", [(0.2, 2.6, "Hay días que se desarman."), (3.1, 5.0, "Y tú sigues tocando igual.")]),
    (49.7, "madre_03_en", [(0.0, 3.3, "Y las grietas que tanto dolieron…"), (3.6, 5.7, "…son las que ahora brillan.")]),
    (57.2, "vo_demo_2", [(0.0, 2.8, "Pero no estás solo en esto.")]),
    (72.4, "vo_tr_05", [(0.0, 1.8, "Y de a poco…"), (1.95, 4.6, "…todo encuentra su lugar.")]),
    (81.2, "vo_00", [(0.0, 2.05, "Si tuviste un mal día…"), (2.15, 3.9, "…solo toca.")]),
]


def sub_png(i, text):
    """A line on the game's band of paper (Screens.Subtitle), as a whole transparent frame's strip."""
    font = ImageFont.truetype(os.path.join(ROOT, "fonts", "CormorantGaramond-Italic.ttf"), 50)
    font.set_variation_by_axes([600])
    w = int(font.getlength(text))
    s = 3   # drawn big and brought down, for clean corners
    pad_x, h = 38, 78
    band = Image.new("L", ((w + pad_x * 2) * s, h * s), 0)
    ImageDraw.Draw(band).rounded_rectangle((0, 0, band.width - 1, band.height - 1), 28 * s, fill=226)
    band = band.resize((w + pad_x * 2, h), Image.LANCZOS)
    im = Image.new("RGBA", band.size, PAPER + (0,))
    im.putalpha(band)
    top = Image.new("RGBA", im.size, INK + (0,))
    ImageDraw.Draw(top).text((im.width / 2, h / 2 - 3), text, font=font, fill=INK + (255,), anchor="mm")
    im = Image.alpha_composite(im, top)
    p = os.path.join(OUT, "sub_%02d.png" % i)
    im.save(p)
    return p


def stamp(t):
    ms = int(round(t * 1000))
    return "%02d:%02d:%02d,%03d" % (ms // 3600000, ms // 60000 % 60, ms // 1000 % 60, ms % 1000)


def decode(path, *args):
    """A sound as stereo floats at 48 kHz."""
    raw = subprocess.run([FFMPEG, "-v", "error", *args, "-i", path, "-ac", "2", "-ar", str(RATE), "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, 2).copy()


def mix_audio(total):
    """The voices, each brought to one level and set exactly on its time, over the song, which steps back
    DUCK dB while they speak. Leaves the two stems beside the mix, to measure them."""
    size = int(total * RATE)
    voice, key = np.zeros((size, 2), np.float32), np.zeros(size, np.float32)
    for at, name, parts in VOICES:
        v = decode(os.path.join(ROOT, "audio", "voices", name + ".mp3"))
        loud = np.abs(v).max(1) > 0.02
        v *= 10 ** (VOICE_DB / 20) / np.sqrt((v[loud] ** 2).mean())
        i = int(at * RATE)
        voice[i:i + len(v)] += v[:size - i]
        for a, b, _ in parts:
            key[int((at + a - 0.25) * RATE):int((at + b) * RATE)] = 1.0
    # the song goes down in about a quarter of a second and comes back in about one
    step, gain, g = RATE // 100, np.ones(size, np.float32), 0.0
    for i in range(0, size, step):
        g += (key[i] - g) * (0.10 if key[i] > g else 0.025)
        gain[i:i + step] = 10 ** (-DUCK * g / 20)
    song = decode(os.path.join(ROOT, "audio", "music", "what_breaks_returns.ogg"), "-ss", str(SONG_FROM), "-t", str(total))
    song = np.pad(song, ((0, max(0, size - len(song))), (0, 0)))[:size]
    t = np.arange(size) / RATE
    song *= (gain * np.clip(t / 2.0, 0, 1) * np.clip((total - t) / 2.5, 0, 1))[:, None]
    for name, x in (("voz", voice), ("musica", song), ("mezcla", voice + song)):
        path = os.path.join(OUT, name + ".wav")
        with wave.open(path, "wb") as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes((np.clip(x * 0.6, -1, 1) * 32767).astype("<i2").tobytes())   # headroom; loudnorm sets the level
    for at, name, parts in VOICES:   # how far the voice stands over the song, dB
        def db(x, a, b):
            return 10 * np.log10((x[int((at + a) * RATE):int((at + b) * RATE)] ** 2).mean() + 1e-9)
        print(name, " ".join("%+.0f" % (db(voice, a + 0.1, b - 0.3) - db(song, a + 0.1, b - 0.3)) for a, b, _ in parts))
    return path


def main():
    clean = "clean" in sys.argv
    total = END + TITLE
    subs = [(at + a, at + b, text) for at, _, parts in VOICES for a, b, text in parts]
    with open(os.path.join(OUT, "just_tap_trailer_v7_es.srt"), "w", encoding="utf-8") as f:
        for i, (a, b, text) in enumerate(subs):
            f.write("%d\n%s --> %s\n%s\n\n" % (i + 1, stamp(a), stamp(b), text))

    cmd, lines, n = [FFMPEG, "-v", "error", "-stats", "-y"], [], len(SHOTS)
    for i, (start, name, at) in enumerate(SHOTS):
        end = SHOTS[i + 1][0] if i + 1 < n else END
        d = end - start + (T if i + 1 < n else 0.0)
        cmd += ["-ss", "%.3f" % at, "-t", "%.3f" % (d + 0.2), "-i", os.path.join(OUT, name + ".avi")]
        # half the dissolve is lent by each side, so the cut falls on its time
        extra = ",fade=t=out:st=%.2f:d=1.4:color=0xebe6de" % (d - 1.4) if i == n - 1 else ""
        lines.append("[%d:v]trim=duration=%.3f,setpts=PTS-STARTPTS,fps=30,scale=%d:%d:in_range=pc:out_range=tv,setsar=1,format=yuv420p%s[s%d]"
                     % (i, d, W, H, extra, i))
    acc = "s0"
    for i in range(1, n):
        lines.append("[%s][s%d]xfade=transition=fade:duration=%.2f:offset=%.3f[x%d]" % (acc, i, T, SHOTS[i][0], i))
        acc = "x%d" % i
    font = "fonts/CormorantGaramond.ttf"
    ital = "fonts/CormorantGaramond-Italic.ttf"
    lines.append(("color=c=0xebe6de:s=%dx%d:r=30:d=%.1f,format=yuv420p,vignette=angle=0.42,"
                  "drawtext=fontfile=%s:text='just tap':fontsize=170:fontcolor=0x3b3835:x=(w-text_w)/2:y=h*0.35:alpha='clip((t-0.4)/1.6,0,1)',"
                  "drawtext=fontfile=%s:text='demo gratis en itch.io':fontsize=54:fontcolor=0x5a534c:x=(w-text_w)/2:y=h*0.35+215:alpha='clip((t-4.6)/1.2,0,1)',"
                  "setsar=1,format=yuv420p[title]") % (W, H, TITLE, font, ital))
    lines.append("[%s][title]concat=n=2:v=1:a=0,fade=t=in:st=0:d=1.6:color=0xebe6de,fade=t=out:st=%.2f:d=0.9:color=0xebe6de[v]" % (acc, total - 0.9))
    acc, k = "v", n
    if not clean:
        for i, (a, b, text) in enumerate(subs):
            cmd += ["-loop", "1", "-framerate", "30", "-t", "%.3f" % (b - a + 0.1), "-i", sub_png(i, text)]
            f = 0.22
            lines.append("[%d:v]format=rgba,fade=t=in:st=0:d=%.2f:alpha=1,fade=t=out:st=%.3f:d=%.2f:alpha=1,setpts=PTS+%.3f/TB[p%d]"
                         % (k, f, b - a - f, f, a, i))
            lines.append("[%s][p%d]overlay=x=(W-w)/2:y=H*0.875-h/2:eof_action=pass[o%d]" % (acc, i, i))
            acc = "o%d" % i
            k += 1
    lines.append("[%s]format=yuv420p[vout]" % acc)
    cmd += ["-i", mix_audio(total)]
    lines.append("[%d:a]loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000[aout]" % k)
    fc = os.path.join(OUT, "fc_sin_subs.txt" if clean else "fc.txt")
    open(fc, "w", encoding="utf-8").write(";\n".join(lines))
    out = os.path.join(OUT, "just_tap_trailer_v7%s.mp4" % ("_sin_subs" if clean else "_es"))
    cmd += ["-/filter_complex", fc, "-map", "[vout]", "-map", "[aout]", "-t", "%.2f" % total, "-c:v", "libx264", "-preset", "medium",
            "-crf", "18", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out]
    subprocess.run(cmd, check=True, cwd=ROOT)
    print("%s · %.1f s" % (out, total))


main()
