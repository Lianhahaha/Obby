"""Turns public domain texts from Project Gutenberg (build/books/<number>.txt) into src/library, one folder for each book.
python3 dev/books.py          downloads what is missing first"""
import pathlib, re, urllib.request
ROOT = pathlib.Path(__file__).resolve().parents[1]
RAW, OUT = ROOT / "build/books", ROOT / "src/library"
ROMAN = r"[IVXLC]+"


def raw(n):
    f = RAW / f"{n}.txt"
    if not f.exists():
        RAW.mkdir(parents=True, exist_ok=True)
        f.write_bytes(urllib.request.urlopen(f"https://www.gutenberg.org/cache/epub/{n}/pg{n}.txt", timeout=60).read())
    t = f.read_text("utf-8-sig").replace("\r", "")
    return t[t.index("\n", t.index("*** START OF")) + 1 : t.index("*** END OF")]


def flow(t, verse=False):
    """Paragraphs on one line each. Verse keeps its lines."""
    t = re.sub(r"\[(?:Footnote[^\]]*|Illustration[^\]]*|\d+|[a-z])\]", "", t)
    t = t.replace("_", "").replace("--", "—")
    t = re.sub(r"(?<=[A-Za-zé,;.:!?”’)])\d{1,3}(?!\d)", "", t) # numbers of footnotes, stuck to a word
    t = t.replace("[", "").replace("]", "") # words the translators put in
    out = []
    for p in re.split(r"\n\s*\n", t):
        lines = [re.sub(r"\s+", " ", l).strip() for l in p.split("\n") if l.strip()]
        if lines:
            short = verse and max(map(len, lines)) < 60
            out.append(("\n" if short else " ").join(lines))
    return "\n\n".join(out).strip()


def split(t, pattern, name=None):
    """[(heading, text)] cut at every line the pattern matches."""
    hits = list(re.finditer(pattern, t, re.M))
    return [((name or (lambda m: m.group(0).strip()))(m), t[m.end() : (hits[i + 1].start() if i + 1 < len(hits) else len(t))]) for i, m in enumerate(hits)]


def nice(s):
    small = {"of", "the", "and", "or", "on", "to", "a", "in", "by", "for"}
    w = s.strip(" .").lower().split()
    return " ".join(x if i and x in small else re.sub(r"^(\W*)(\w)", lambda m: m.group(1) + m.group(2).upper(), x) for i, x in enumerate(w))


def tao():
    t = raw(216)
    t = t[t.index("PART 1."):]
    t = re.sub(r"^PART .*$", "", t, flags=re.M)
    t = re.sub(r"^Ch\. 1\. 1\.", "1. 1.", t, flags=re.M)
    # Every chapter begins with its number after two empty lines. Verses inside have numbers too, so count along.
    out, at = [], 0
    for n in range(1, 82):
        m = re.compile(rf"\n\n\n *{n}\.(?=\s)").search(t, at)
        assert m, n
        out.append((n, m.start(), m.end())); at = m.end()
    out = [(f"Chapter {n}", t[e : out[i + 1][1] if i + 1 < len(out) else len(t)]) for i, (n, _, e) in enumerate(out)]
    return [(a, flow(b, True)) for a, b in out]


def enchiridion():
    t = raw(45109)
    parts = split(t, rf"^ {{20,}}({ROMAN})(?:\[\d+\])?$", lambda m: "Part " + m.group(1))
    last, text = parts[-1]
    cut = re.search(r"^\s*(FOOTNOTES|NOTES|Transcriber|INDEX|\* \* \*|Footnotes).*$", text, re.M | re.I)
    parts[-1] = (last, text[: cut.start()] if cut else text)
    return [(a, flow(b)) for a, b in parts]


def aesop():
    t = raw(21)
    body = t[: t.index("\nFOOTNOTES\n", t.index("supperless"))]
    body = body[body.rindex("\n\n\n\n", 0, body.index("supperless")) :]
    # A heading, two empty lines, the fable, four empty lines.
    body = re.sub(r"(?<=[^\n])\n\n\n(?=[^\n])", "\n\n", body)
    out = []
    for block in re.split(r"\n\n\n+", body):
        head, _, text = block.strip().partition("\n\n")
        if text and len(head) < 90 and "\n" not in head and not head.endswith("."):
            out.append((head.strip(), flow(text, True)))
    return out


def meditations():
    t = raw(2680)
    t = t[t.index("\nTHE FIRST BOOK\n"): t.index("\nAPPENDIX\n", t.index("\nTHE TWELFTH BOOK\n"))]
    return [(a, flow(b)) for a, b in split(t, r"^THE (\w+) BOOK$", lambda m: f"The {m.group(1).capitalize()} Book")]


def analects():
    t = raw(3330)
    # The transcriber's Chinese spelling notes are left out with the indents.
    return [(a, flow(re.sub(r"^\s*CHAPTER?\.? +([IVXLC]+)\.?", r"\n\1.", b, flags=re.M))) for a, b in split(t, rf"^BOOK ({ROMAN})\. +(.*)$", lambda m: f"Book {m.group(1)}. {nice(m.group(2))}")]


def war():
    t = raw(132)
    t = t[t.index("\nChapter I. LAYING PLANS"):]
    out = []
    for m, body in split(t, rf"^Chapter ({ROMAN})\.? (.*)$", lambda m: f"{m.group(1)}. {nice(m.group(2))}"):
        # The notes of 1910 stand in square brackets, some of which never close. What Sun Tzu wrote is numbered, so the
        # next number always ends a note.
        n, depth, keep = 1, 0, []
        for p in re.split(r"\n\s*\n", body):
            v = re.match(r"\s*(\d+)((?:, ?\d+)*)\. ", p)
            if v and n <= int(v.group(1)) <= n + 2:
                n, depth = int(re.findall(r"\d+", v.group(0))[-1]) + 1, 0
            line = []
            for c in p:
                if c == "[": depth += 1
                elif c == "]": depth = max(0, depth - 1)
                elif depth == 0: line.append(c)
            line = "".join(line)
            if re.search(r"\w", line): keep.append(line)
        out.append((m, flow("\n\n".join(keep))))
    return out


def odyssey():
    t = raw(1727)
    t = t[t.index("\nBOOK I\n", t.index("PREFACE TO SECOND EDITION\n", 6000)): t.index("\nFOOTNOTES:", 100000)]
    out = []
    for a, b in split(t, rf"^BOOK ({ROMAN})$", lambda m: f"Book {m.group(1)}"):
        head, _, text = b.strip().partition("\n\n")
        text = re.sub(r"\[\d+\]", "", text)
        out.append((a, ". ".join(nice(x) for x in re.sub(r"\s+", " ", head).split("—")) + ".\n\n" + flow(text)))
    return out


def edda():
    t = raw(14726)
    heads = [m for m in re.finditer(r"^ {0,30}([A-Z][A-Z' ,\-\.;]{7,})$", t, re.M)]
    def piece(name, start_after=0):
        for i, m in enumerate(heads):
            if m.group(1).strip(" .") == name and m.start() > start_after and i + 1 < len(heads) and heads[i + 1].start() - m.end() > 600:
                body = t[m.end() : heads[i + 1].start()]
                high = re.search(r"HIGH ONE'S\[\d+\] LAY", body) # another poem, not for children
                return body[: body.rindex("\n", 0, high.start())] if high else body
        raise KeyError(name)
    out = []
    v = t.index("THE VALA'S PROPHECY")
    v = t[t.rindex("VALA'S PROPHECY", 0, t.index("THE LAY OF VAFTHRUDNIR.", 20000)) :]
    out.append(("The Vala's Prophecy", v[v.index("\n") : v.index("THE LAY OF VAFTHRUDNIR.")]))
    for n in ("THE LAY OF VAFTHRUDNIR", "THE LAY OF GRIMNIR", "THE LAY OF VEGTAM, OR BALDR'S DREAMS", "THE LAY OF HYMIR", "THE LAY OF THRYM, OR THE HAMMER RECOVERED", "THE LAY OF THE DWARF ALVIS"):
        out.append((nice(n), piece(n)))
    prose = t.index("THE DELUDING OF GYLFI.", t.index("THE YOUNGER EDDAS OF STURLESON.", 200000))
    for i, m in enumerate(heads):
        if m.start() >= prose and i + 1 < len(heads):
            text = t[m.end() : heads[i + 1].start()]
            if m.group(1).startswith("GLOSSARY"): break
            if len(text) > 400 and "mythological" not in text: # that word is the editor speaking
                name = {"UNIVERSE": "Of Ragnarok, or the Twilight of the Gods, and the Conflagration of the Universe"}.get(m.group(1).strip(" ."), nice(m.group(1)).replace(".,", ","))
                out.append((name, text))
    clean = []
    for a, b in out:
        cut = re.search(r"^\s*FOOTNOTES", b, re.M)
        clean.append((a, flow(b[: cut.start()] if cut else b, True)))
    return clean


BOOKS = {"Edda": edda, "Tao": tao, "Odyssey": odyssey, "Aesop": aesop, "Meditations": meditations, "Enchiridion": enchiridion, "Analects": analects, "War": war}


def main():
    for name, make in BOOKS.items():
        folder = OUT / name
        folder.mkdir(parents=True, exist_ok=True)
        for old in folder.glob("*.luau"): old.unlink()
        chapters = [(a, b) for a, b in make() if b]
        parts, size = [[]], 0
        for a, b in chapters:
            if size and size + len(b) > 55000: parts.append([]); size = 0
            parts[-1].append((a, b)); size += len(b)
        q = lambda s: "[==[\n" + s + "]==]"
        for i, p in enumerate(parts, 1):
            (folder / f"{i:02}.luau").write_text("-- Made by dev/books.py\nreturn {\n" + "".join(f"{{ {q(a)}, {q(b)} }},\n" for a, b in p) + "}\n")
        total = sum(len(b) for _, b in chapters)
        print(f"{name:12} {len(chapters):4} chapters {total:7} letters {len(parts)} files | {chapters[0][0]} ... {chapters[-1][0]}")


main()
