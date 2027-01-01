"""Draws the start screen images: the spinning flag and the title. Writes to assets/.
Usage: python3 draw.py [title]   (needs rsvg-convert, numpy, pillow and Liberation Sans)"""
import glob, io, os, subprocess, sys
from multiprocessing import Pool
import numpy as np
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__)); SAL = AQUI + '/../assets'
SVG = AQUI + '/windows95.svg'
N, Z, CUADROS, G = 256, 2, 48, 9.0     # canvas, pixel size, frames per turn, half thickness
COL = np.array([[0, 0, 0], [0xf5, 0x66, 0x2e], [0x69, 0xc7, 0x59], [0x3f, 0x88, 0xd4], [0xfb, 0xc9, 0x04]])

def textura():
    g = Image.open(io.BytesIO(subprocess.run(['rsvg-convert', '-w', '1400', SVG], capture_output=True, check=True).stdout)).convert('RGBA'); g = g.crop(g.getbbox())
    k = (N - 14) / max(g.size); t = np.array(g.convert('RGBa').resize((round(g.width * k), round(g.height * k)), Image.BOX).convert('RGBA'))
    return t[..., 3] > 120, ((t[..., None, :3].astype(int) - COL) ** 2).sum(-1).argmin(-1)

def cuadro(i):
    lleno, idx = textura(); H, W = lleno.shape; ang = 2 * np.pi * i / CUADROS
    c, s, ci, si = np.cos(ang), np.sin(ang), np.cos(-.12), np.sin(-.12); m = (N - 1) / 2
    yy, xx = np.mgrid[0:N, 0:N]; X, Y = xx - m, yy - m; im = np.zeros((N, N, 4)); falta = np.ones((N, N), bool)
    for z in np.arange(-N * .56, N * .56, .7):
        y1, z1 = Y * ci + z * si, -Y * si + z * ci; u, w = X * c - z1 * s, X * s + z1 * c
        a, b = np.floor(u + W / 2).astype(int), np.floor(y1 + H / 2).astype(int); d = falta & (a >= 0) & (a < W) & (b >= 0) & (b < H) & (np.abs(w) <= G)
        d[d] = lleno[b[d], a[d]]
        if not d.any(): continue
        cara = np.abs(w[d]) > G - 1.1; n = idx[b[d], a[d]]; q = COL[n].astype(float)
        # light: a bit brighter at the top, and the whole face darkens as it turns away
        luz = (.74 + .26 * abs(c)) * (1.07 - .2 * b[d] / H); q = np.minimum(255, q * np.where(cara, luz, .5)[:, None])
        q[(n == 0) & ~cara] = (0x3a, 0x3c, 0x4c); q[(n == 0) & cara] = (0x05, 0x05, 0x0c)
        im[d, :3] = q; im[d, 3] = 255; falta &= ~d
    lleno2 = im[..., 3] > 0; o = lleno2.copy()     # one pixel grey outline, so the black frame stands out on blue
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): o |= np.roll(lleno2, (dy, dx), (0, 1))
    im[o & ~lleno2] = (0x8c, 0x90, 0xb4, 255)
    Image.fromarray(im.astype(np.uint8)).resize((N * Z, N * Z), 0).quantize(48, method=2).convert('RGBA').save(f'{SAL}/flag/{i:02d}.png', optimize=True)

def titulo(W=336, H=140):
    """Logo style: small word on top, heavy "Vim" and a thin "95". Drawn at 4x and scaled down."""
    E = 4; f = lambda n, t: ImageFont.truetype(glob.glob(f'/usr/share/fonts/**/LiberationSans-{n}.ttf', recursive=True)[0], t * E)
    capa = Image.new('L', (W * E, H * E)); d = ImageDraw.Draw(capa); base = 122 * E; x = 8 * E
    negra = f('Bold', 108)
    for ch, menos in (('V', 4), ('i', 1), ('m', 2)): d.text((x, base), ch, font=negra, fill=255, anchor='ls', stroke_width=E, stroke_fill=255); x += negra.getlength(ch) - menos * E
    d.text((x + 3 * E, base), '95', font=f('Regular', 80), fill=255, anchor='ls')
    d.text((92 * E, 32 * E), 'Neovim', font=f('Regular', 25), fill=255, anchor='ls')
    a = np.array(capa.resize((W, H), Image.LANCZOS)).astype(float) / 255; som = np.zeros_like(a); som[3:, 3:] = a[:-3, :-3]
    al = a + som * (1 - a); rgb = np.where(al[..., None] > 0, (a[..., None] * np.array([0xf2, 0xf2, 0xf8])) / np.maximum(al, 1e-6)[..., None], 0)
    Image.fromarray(np.dstack([rgb, al * 255]).clip(0, 255).astype(np.uint8)).save(SAL + '/title.png', optimize=True)

if __name__ == '__main__':
    os.makedirs(SAL + '/flag', exist_ok=True)
    titulo()
    if 'title' not in sys.argv:
        with Pool(8) as p: p.map(cuadro, range(CUADROS), chunksize=1)
