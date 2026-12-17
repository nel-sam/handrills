"""Draws the quoting exercise's pixel art and writes it as SVG (one <rect>
per horizontal run of a color), plus PNG previews for review."""
import struct, sys, zlib, os

class Canvas:
    def __init__(self, w, h, fill=None):
        self.w, self.h = w, h
        self.px = [[fill] * w for _ in range(h)]
    def rect(self, x0, y0, x1, y1, c):  # inclusive
        for y in range(max(0, y0), min(self.h - 1, y1) + 1):
            for x in range(max(0, x0), min(self.w - 1, x1) + 1):
                self.px[y][x] = c
    def dot(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y][x] = c
    def paste(self, other, ox, oy, flip=False):
        for y in range(other.h):
            for x in range(other.w):
                c = other.px[y][other.w - 1 - x if flip else x]
                if c is not None:
                    self.dot(ox + x, oy + y, c)
    def svg(self):
        out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" '
               f'width="{self.w * 10}" height="{self.h * 10}" shape-rendering="crispEdges">']
        for y, row in enumerate(self.px):
            x = 0
            while x < self.w:
                c = row[x]
                run = 1
                while x + run < self.w and row[x + run] == c:
                    run += 1
                if c is not None:
                    out.append(f'<rect x="{x}" y="{y}" width="{run}" height="1" fill="{c}"/>')
                x += run
        out.append('</svg>')
        return '\n'.join(out) + '\n'
    def png(self, path, scale, bg='#FFFFFF'):
        raw = bytearray()
        for row in self.px:
            line = b''.join(bytes.fromhex((c or bg)[1:]) * scale for c in row)
            for _ in range(scale):
                raw += b'\x00' + line
        def chunk(t, d):
            return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
        open(path, 'wb').write(b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', self.w * scale, self.h * scale, 8, 2, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(bytes(raw), 9)) + chunk(b'IEND', b''))

# Palette, from the Verbs card art.
INK = '#2A0D3E'
SKIN, SKIN_SHADE = '#F6CBB0', '#E0A688'
BLUSH = '#FF9CC9'
MOUTH = '#B03A78'
WHITE = '#FFEEF7'

CHARACTERS = {
    'jieun': dict(hair='#3B1F2B', hair_hi='#5A2A3A', top='#FF5F9E', top_shade='#D9437F',
                  bottom='#6D38A8', bottom_shade='#5E2A96', skirt=True, long_hair=True),
    'minsu': dict(hair='#2A1A22', hair_hi='#4A2E3A', top='#5FA8E8', top_shade='#3F86C8',
                  bottom='#3A2A6E', bottom_shade='#2A1E56'),
    'teacher': dict(hair='#5A2A3A', hair_hi='#7A3E52', top='#B98AE0', top_shade='#9A68C6',
                    bottom='#4F2282', bottom_shade='#3E1A6A', skirt=True, long_skirt=True,
                    bun=True, glasses=True),
}

def character(name, pose):
    p = CHARACTERS[name]
    c = Canvas(24, 32)
    hair, top, ts = p['hair'], p['top'], p['top_shade']
    # Hair behind the head (long hair falls to the shoulders).
    if p.get('long_hair'):
        c.rect(5, 4, 18, 15, hair)
    # Face.
    c.rect(7, 4, 16, 11, SKIN)
    c.rect(8, 12, 15, 12, SKIN)
    # Hair on top: crown plus a fringe with a side part.
    c.rect(7, 1, 16, 3, hair)
    c.rect(6, 2, 17, 4, hair)
    c.rect(6, 5, 7, 8, hair)
    c.rect(16, 5, 17, 8, hair)
    c.rect(8, 4, 11, 5, hair)
    c.rect(14, 4, 15, 4, hair)
    c.rect(9, 1, 12, 1, p['hair_hi'])
    if p.get('bun'):
        c.rect(10, 0, 13, 0, hair)
        c.rect(9, 0, 9, 0, p['hair_hi'])
    if not p.get('long_hair') and not p.get('bun'):
        # Short hair: tidy sides that stop above the jaw.
        c.rect(6, 5, 6, 7, hair)
        c.rect(17, 5, 17, 7, hair)
        c.rect(16, 3, 17, 4, p['hair_hi'])
    # Eyes, blush, mouth.
    c.rect(9, 7, 9, 8, INK)
    c.rect(14, 7, 14, 8, INK)
    c.dot(8, 9, BLUSH); c.dot(15, 9, BLUSH)
    if p.get('glasses'):
        frame = '#6D38A8'
        for gx in (7, 12):
            c.rect(gx, 6, gx + 4, 6, frame)
            c.rect(gx, 9, gx + 4, 9, frame)
            c.rect(gx, 6, gx, 9, frame)
            c.rect(gx + 4, 6, gx + 4, 9, frame)
        c.rect(9, 7, 9, 8, INK)
        c.rect(14, 7, 14, 8, INK)
    if pose == 'listen':
        c.rect(11, 10, 12, 10, SKIN_SHADE)
    else:
        c.rect(11, 10, 12, 10, MOUTH)
    # Neck and torso.
    c.rect(11, 12, 12, 13, SKIN_SHADE)
    c.rect(8, 14, 15, 21, top)
    c.rect(8, 14, 9, 21, ts)
    c.rect(10, 14, 13, 14, WHITE)  # collar
    # Bottom half.
    if p.get('long_skirt'):
        c.rect(8, 22, 15, 23, p['bottom'])
        c.rect(7, 24, 16, 28, p['bottom'])
        c.rect(7, 24, 8, 28, p['bottom_shade'])
        c.rect(9, 29, 10, 29, SKIN)
        c.rect(13, 29, 14, 29, SKIN)
    elif p.get('skirt'):
        c.rect(8, 22, 15, 23, p['bottom'])
        c.rect(7, 24, 16, 25, p['bottom'])
        c.rect(7, 24, 8, 25, p['bottom_shade'])
        c.rect(9, 26, 10, 29, SKIN)
        c.rect(13, 26, 14, 29, SKIN)
    else:
        c.rect(8, 22, 15, 23, p['bottom'])
        c.rect(8, 24, 10, 29, p['bottom'])
        c.rect(13, 24, 15, 29, p['bottom'])
        c.rect(8, 24, 8, 29, p['bottom_shade'])
    c.rect(8, 30, 10, 31, INK)
    c.rect(13, 30, 15, 31, INK)
    # Left arm (away from the listener) always hangs down.
    c.rect(6, 14, 7, 18, ts)
    c.rect(6, 19, 7, 20, SKIN)
    # Right arm, toward the listener, makes the pose.
    if pose == 'listen':
        c.rect(16, 14, 17, 18, top)
        c.rect(16, 19, 17, 20, SKIN)
    elif pose == 'talk':  # open palm out at chest height
        c.rect(16, 14, 17, 16, top)
        c.rect(18, 15, 19, 16, top)
        c.rect(20, 13, 21, 16, SKIN)
    elif pose == 'ask':  # hand to the chin, thinking
        c.rect(16, 14, 17, 17, top)
        c.rect(15, 15, 15, 17, ts)
        c.rect(15, 11, 16, 13, SKIN)
        c.dot(14, 11, SKIN_SHADE)
    elif pose == 'point':  # arm straight out, one finger
        c.rect(16, 14, 20, 15, top)
        c.rect(21, 14, 22, 15, SKIN)
        c.dot(23, 14, SKIN)
    elif pose == 'invite':  # arm up, waving the listener along
        c.rect(16, 13, 17, 15, top)
        c.rect(18, 10, 19, 14, top)
        c.rect(19, 6, 21, 9, SKIN)
        c.dot(22, 6, SKIN); c.dot(22, 8, SKIN)
    return c

def cafe():
    c = Canvas(96, 60, '#FFE1F0')
    # Wallpaper dots.
    for y in range(3, 34, 6):
        for x in range(2 + (y // 6 % 2) * 3, 96, 6):
            c.dot(x, y, '#FFC8E4')
    # Window with an evening sky.
    c.rect(6, 6, 33, 27, '#6D38A8')
    c.rect(8, 8, 31, 25, '#7A3FA8')
    c.rect(8, 18, 31, 25, '#B862C9')
    c.rect(11, 11, 18, 12, '#FFC8E4'); c.rect(10, 12, 19, 12, '#FFC8E4')
    c.rect(24, 15, 28, 15, '#FFC8E4')
    c.rect(19, 8, 20, 25, '#6D38A8')
    c.rect(8, 16, 31, 17, '#6D38A8')
    c.rect(5, 28, 34, 29, '#9650BE')  # sill
    # Plant on the sill.
    c.rect(28, 24, 31, 27, '#B03A78')
    c.rect(27, 20, 29, 23, '#5E8F6A'); c.rect(30, 21, 32, 23, '#5E8F6A')
    # Hanging lamps.
    for lx in (44, 70):
        c.rect(lx, 0, lx, 7, '#2E1050')
        c.rect(lx - 3, 8, lx + 3, 10, '#FF5F9E')
        c.rect(lx - 2, 11, lx + 2, 11, WHITE)
    # Menu board.
    c.rect(56, 14, 84, 27, '#2E1050')
    c.rect(57, 15, 83, 26, '#4F2282')
    for i, y in enumerate((17, 20, 23)):
        c.rect(59, y, 70 + i * 3, y, WHITE)
        c.rect(77, y, 81, y, '#FFC8E4')
    # Wainscot and counter.
    c.rect(0, 36, 95, 43, '#B862C9')
    c.rect(0, 35, 95, 35, '#9650BE')
    for x in range(4, 96, 12):
        c.rect(x, 37, x, 43, '#9650BE')
    c.rect(60, 30, 95, 31, '#9650BE')
    c.rect(62, 32, 95, 43, '#6D38A8')
    # Coffee machine and cups on the counter.
    c.rect(84, 21, 92, 29, '#4F2282')
    c.rect(86, 23, 90, 24, '#FF5F9E')
    c.rect(87, 27, 89, 29, WHITE)
    c.rect(66, 27, 68, 29, WHITE); c.rect(69, 28, 69, 28, WHITE)
    # Floor tiles.
    c.rect(0, 44, 95, 59, '#5E2A96')
    for y in range(44, 60, 4):
        for x in range((y // 4 % 2) * 4, 96, 8):
            c.rect(x, y, x + 3, y + 3, '#4F2282')
    return c

def classroom():
    c = Canvas(96, 60, '#FFF0F6')
    # Chalkboard with a lesson on it.
    c.rect(26, 5, 75, 27, '#9650BE')
    c.rect(28, 7, 73, 25, '#3E6B5A')
    for i, y in enumerate((10, 14, 18)):
        c.rect(31, y, 46 + i * 6, y, WHITE)
    c.rect(56, 10, 68, 10, '#FFC8E4')
    c.rect(58, 14, 66, 18, '#FFC8E4')
    c.rect(59, 15, 65, 17, '#3E6B5A')
    c.rect(28, 26, 73, 27, '#B862C9')
    c.rect(34, 26, 37, 26, WHITE)
    # Clock.
    c.rect(84, 6, 90, 12, '#6D38A8')
    c.rect(85, 7, 89, 11, WHITE)
    c.rect(87, 8, 87, 9, INK); c.rect(88, 9, 88, 9, INK)
    # Window.
    c.rect(4, 6, 19, 27, '#6D38A8')
    c.rect(6, 8, 17, 25, '#BFE3FF')
    c.rect(6, 19, 17, 25, '#D8F0FF')
    c.rect(11, 8, 12, 25, '#6D38A8')
    c.rect(8, 11, 10, 11, WHITE); c.rect(14, 14, 16, 14, WHITE)
    # Wainscot.
    c.rect(0, 33, 95, 43, '#FFC8E4')
    c.rect(0, 32, 95, 32, '#B862C9')
    # Teacher's desk on the right, behind the characters.
    c.rect(78, 30, 95, 31, '#9650BE')
    c.rect(80, 32, 93, 43, '#6D38A8')
    c.rect(84, 26, 88, 29, '#FF5F9E')  # books
    c.rect(84, 28, 88, 28, '#D9437F')
    # Floor boards.
    c.rect(0, 44, 95, 59, '#B98AE0')
    for y in range(47, 60, 4):
        c.rect(0, y, 95, y, '#9A68C6')
    for y in range(44, 60, 4):
        for x in range((y // 4 % 2) * 12 + 6, 96, 24):
            c.rect(x, y, x, y + 2, '#9A68C6')
    return c

def park():
    c = Canvas(96, 60, '#BFE3FF')
    # Sun and clouds.
    c.rect(78, 5, 85, 12, '#FFE38A'); c.rect(77, 7, 86, 10, '#FFE38A')
    c.rect(10, 7, 22, 9, WHITE); c.rect(13, 5, 19, 6, WHITE)
    c.rect(46, 11, 56, 12, WHITE); c.rect(49, 9, 54, 10, WHITE)
    # Far hills.
    for x in range(96):
        top = 26 + abs((x % 40) - 20) // 3
        c.rect(x, top, x, 34, '#9ED39E')
    # Cherry trees.
    for tx, size in ((8, 9), (70, 11)):
        c.rect(tx + size - 1, 24, tx + size + 1, 40, '#6E3A4A')
        c.rect(tx, 12, tx + size * 2, 24, '#FF9CC9')
        c.rect(tx + 2, 9, tx + size * 2 - 2, 11, '#FF9CC9')
        c.rect(tx + 3, 14, tx + 6, 16, '#FFC8E4')
        c.rect(tx + size, 20, tx + size + 4, 22, '#FF5F9E')
    # Grass and path.
    c.rect(0, 35, 95, 59, '#7CC48A')
    for x in range(2, 96, 7):
        c.dot(x, 37 + x % 3, '#5EA870')
    c.rect(0, 46, 95, 59, '#F2D8B8')
    for x in range(3, 96, 9):
        c.rect(x, 50 + x % 2 * 4, x + 1, 50 + x % 2 * 4, '#E0BE98')
    # Bench.
    c.rect(36, 36, 58, 37, '#B03A78')
    c.rect(36, 40, 58, 41, '#B03A78')
    c.rect(38, 42, 39, 45, '#6E3A4A'); c.rect(55, 42, 56, 45, '#6E3A4A')
    # Falling petals.
    for x, y in ((30, 18), (62, 8), (90, 22), (40, 28)):
        c.dot(x, y, '#FF9CC9')
    return c

def home():
    c = Canvas(96, 60, '#FFE8D6')
    # Striped wallpaper.
    for x in range(0, 96, 8):
        c.rect(x, 0, x + 1, 43, '#FFDCC4')
    # Framed picture and shelf.
    c.rect(10, 8, 25, 19, '#B03A78')
    c.rect(11, 9, 24, 18, '#BFE3FF')
    c.rect(11, 14, 24, 18, '#7CC48A')
    c.rect(19, 11, 21, 12, '#FFE38A')
    c.rect(64, 12, 86, 13, '#9650BE')
    c.rect(66, 7, 67, 11, '#FF5F9E'); c.rect(68, 8, 69, 11, '#5FA8E8')
    c.rect(70, 6, 71, 11, '#6D38A8')
    c.rect(78, 9, 81, 11, '#5E8F6A'); c.rect(77, 7, 82, 8, '#7CC48A')
    # Floor lamp.
    c.rect(88, 18, 94, 22, '#FFE38A')
    c.rect(90, 23, 91, 43, '#6D38A8')
    # Sofa behind the characters.
    c.rect(28, 26, 67, 33, '#9A68C6')
    c.rect(26, 30, 69, 41, '#B98AE0')
    c.rect(26, 30, 29, 41, '#9A68C6'); c.rect(66, 30, 69, 41, '#9A68C6')
    c.rect(33, 28, 39, 33, '#FF9CC9'); c.rect(56, 28, 62, 33, '#FFE38A')
    c.rect(28, 42, 29, 43, '#4F2282'); c.rect(66, 42, 67, 43, '#4F2282')
    # Wooden floor and rug.
    c.rect(0, 44, 95, 59, '#C98A6A')
    for y in range(48, 60, 4):
        c.rect(0, y, 95, y, '#B5765A')
    c.rect(12, 48, 83, 57, '#FF9CC9')
    c.rect(14, 50, 81, 55, '#FFC8E4')
    c.rect(16, 52, 79, 53, '#FF9CC9')
    return c

BACKGROUNDS = {'cafe': cafe, 'classroom': classroom, 'park': park, 'home': home}
POSES = ['talk', 'ask', 'point', 'invite', 'listen']

if __name__ == '__main__':
    # usage: python3 tool/quoting_art.py assets/quoting [preview dir]
    out = sys.argv[1]
    preview = sys.argv[2] if len(sys.argv) > 2 else None
    os.makedirs(f'{out}/backgrounds', exist_ok=True)
    os.makedirs(f'{out}/characters', exist_ok=True)
    for name, draw in BACKGROUNDS.items():
        open(f'{out}/backgrounds/{name}.svg', 'w').write(draw().svg())
    for name in CHARACTERS:
        for pose in POSES:
            open(f'{out}/characters/{name}_{pose}.svg', 'w').write(character(name, pose).svg())
    if preview:
        os.makedirs(preview, exist_ok=True)
        sheet = Canvas(5 * 26, len(CHARACTERS) * 34, '#FFF4EC')
        for row, name in enumerate(CHARACTERS):
            for i, pose in enumerate(POSES):
                sheet.paste(character(name, pose), i * 26 + 1, row * 34 + 1)
        sheet.png(f'{preview}/characters.png', 8)
        pairs = [('minsu', 'talk', 'jieun'), ('teacher', 'point', 'minsu'),
                 ('jieun', 'invite', 'minsu'), ('minsu', 'ask', 'teacher')]
        scenes = Canvas(2 * 98, 2 * 62, '#FFFFFF')
        for i, (bg, (speaker, pose, listener)) in enumerate(zip(BACKGROUNDS.values(), pairs)):
            scene = bg()
            scene.paste(character(speaker, pose), 14, 26)
            scene.paste(character(listener, 'listen'), 58, 26, flip=True)
            scenes.paste(scene, i % 2 * 98, i // 2 * 62)
        scenes.png(f'{preview}/scenes.png', 5)
    print('done')
