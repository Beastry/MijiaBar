#!/usr/bin/env python3
"""小屋徽章：没有专属灯具的设备（风扇、插座、净化器、传感器……）放在地上的 12×12 像素小图标。

输出 Sources/MijiaBarApp/Resources/House/badge-<kind>-{on,off}.png（1x，App 里按 2 倍、最近邻放大，和底图像素格一致）。
off 版去饱和、压暗，对应设备关着；开着时 App 再在脚下画一圈对应颜色的光。
"""
from pathlib import Path
from PIL import Image, ImageEnhance

OUT = Path(__file__).resolve().parents[1] / "Sources/MijiaBarApp/Resources/House"
PAL = {
    "k": (42, 31, 26), "w": (242, 239, 230), "g": (169, 165, 156), "d": (93, 89, 83), "s": (207, 211, 214),
    "y": (255, 215, 94), "o": (242, 155, 56), "b": (110, 198, 255), "B": (58, 123, 213), "r": (224, 90, 71),
    "G": (108, 192, 112), "c": (127, 224, 224), "n": (138, 90, 59), "v": (133, 97, 168),
    "R": (179, 107, 122),
}
SPRITES = {
    "toilet": """
............
...kkkkkk...
..kwwwwwwk..
.kwwccccwwk.
.kwcwwwwcwk.
.kwcwwwwcwk.
.kwwccccwwk.
..kwwwwwwk..
...kwwwwk...
...kwwGwk...
...kkkkkk...
............""",
    "projector": """
............
....b...b...
..kkkkkkkk..
.kwwwwwwwwk.
kwwkddkwwwwk
kwwkddkwwwwk
kwwwwwwwwwwk
kwwgwwggwwwk
.kwwwwwwwwk.
..kkkkkkkk..
...kk..kk...
............""",
    "router": """
..k..k......
..k..k......
..k..k......
..k..k......
..k..k......
..kkkkkkkk..
kwwwwwwwwwwk
kwBwwwwGwwwk
kwwwwwwwwwwk
..kkkkkkkk..
...kk..kk...
............""",
    "coffee-machine": """
............
...kkkk.kk..
..kwwwwkbbk.
.kwwwwwwkbk.
.kwwGwwwkbk.
.kkkkkkkkkk.
.kwwwwwwwwk.
..kddddddk..
...knnnnk...
...kwwwwk...
..kkkkkkkk..
............""",
    "steamer": """
.....kk.....
...kkwwkk...
..kwwwwwsk..
.kkkkkkkkkk.
.kwssssssgk.
.ksggggggsk.
kkkkkkkkkkkk
.kwssssssgk.
.ksggggggsk.
.kkkkkkkkkk.
.kwwbbwwcwk.
..kkkkkkkk..""",
    "air-fryer": """
............
..kkkkkkkk..
.kwwwwwwwwk.
.kwwwowwwwk.
.kddddddddk.
.kdwwwwwwdk.
.kdoooooodk.
.kwwwwwwwwk.
..kkkkkkkk..
............
............
............""",
    "hair-dryer": """
............
.kkkkkkkkkk.
kwwwwwwwwwk.
kwddwwwwRwk.
kwddwwwwwwk.
kwwwwwwwwwk.
.kkkkkkkkkk.
...kwwk.....
...kwwk.....
...kwwwwk...
....kkkkk...
............""",
    "litter-box": """
....kkkk....
..kkwwwwkk..
.kwwwwwwwwk.
.kwwkkkkwwk.
kwwkddddkwwk
kwwkddddkwwk
kwwkddddkwwk
.kwkggggkwk.
.kwwkkkkwwk.
.kwwwwwwGwk.
.kkkddddkkk.
..kk....kk..""",
    "pet-waterer": """
............
...kkkkkk...
...kssssk...
...ksbbsk...
...kbbbbk...
...kbbbbk...
..kkkkkkkk..
.kwwwwwwwwk.
.kwkkbbkkwk.
.kwbbbbbbwk.
..kwBbbwGk..
...kkkkkk...""",
    "pet-feeder": """
...kkkkkk...
...kssssk...
...ksnnsk...
...knnngk...
...ksnnsk...
...knnnsk...
..kkkkkkkk..
..kwwwwwwk..
..kwwGwwwk..
..kwkkkkwk..
...knnnnk...
....kkkk....""",
    "microwave": """
............
............
............
kkkkkkkkkkkk
kwwwwwwwwwwk
kwddddddwGGk
kwdoooonwddk
kwdoooonwgwk
kwdssssdwgwk
kwwwwwwwwwwk
..kk....kk..
............""",
    "oven": """
............
............
.kkkkkkkkkk.
.kwwwwwwwwk.
.kddddddwgk.
.kwsssswwdk.
.kdoododwgk.
.kdssssdwgk.
.kddddddwwk.
.kssssssssk.
..kk....kk..
............""",
    "wireless-switch": """
............
..kkkkkkkk..
.kwwwwwwwwk.
.kwsswwsswk.
.kwsswwsswk.
.kwsswwsswk.
.kwsswwsswk.
.kwsswwsswk.
.kwwwwwwwwk.
.kwwwRwwwwk.
..kkkkkkkk..
............""",
    "ir-remote": """
............
............
............
..kkkkkkkk..
.kwwwwwwwwk.
.kwwwwwwwwk.
.kssssssssk.
.skkkkkkdsk.
.skddddkvsk.
..kkkkkkkk..
...dd..dd...
............""",
    "scale": """
............
............
............
..kkkkkkkk..
.kwwkkwwwwk.
.kwwkbbkwwk.
.kwwkkkkwwk.
.kwwwwwwwwk.
.kssssssssk.
..kkkkkkkk..
..kd....dk..
............""",
    "air-monitor": """
............
...kkkkkk...
..kwwwwwwk..
..kwkkkkwk..
..kwkGGkwk..
..kwkGGkwk..
..kwkkkkwk..
..kwwwwwwk..
..kwdgdgwk..
..kssssssk..
...kddddk...
............""",
    "water-dispenser": """
...kkkkkk...
..kwwwwwwk..
..kwccwBBk..
..kwccwddk..
..kwccwkkk..
..kwccwkdwk.
..kwccwkkwk.
..kwccwddwk.
..kwwwkggk..
..kwwwwwwk..
..kssssssk..
...kkkkkk...""",
    "bath-heater": """
............
.kkkkkkkkkk.
.kwwwwwwwwk.
.kwyyyywddk.
.kwywwywggk.
.kwyyyywddk.
.kwywwywggk.
.kwyyyywddk.
.kwwwwwwwwk.
.kssssssssk.
.kkkkkkkkkk.
............""",
    "humidifier": """
.....c......
....c.c.....
.....c......
...kkkkkk...
..kwwwwwwk..
..kwgssgwk..
..kwgccgwk..
..kwgccgwk..
..kwwwwwwk..
..kwwccwwk..
...kddddk...
....kkkk....""",
    "vacuum": """
....kkkk....
...kwwwwk...
...kwddwk...
...kkkkkk...
..kkkkkkkk..
.kwwwwwwwwk.
kwwwsswwwwwk
kwwwsswwwwwk
kgwwwwwwwwgk
.kgwccccwgk.
..kggggggk..
...kkkkkk...""",
    "fan": """
....kkkk....
...kssssk...
..ksbb..sk..
.ks.bb.bbsk.
.ks..kk..sk.
.ksbbkkbbsk.
.ksb..bb.sk.
..ks..bbsk..
...kssssk...
....kddk....
...kddddk...
..kkkkkkkk..""",
    "plug": """
............
..kkkkkkkk..
..kwwwwwwk..
..kwkwwkwk..
..kwkwwkwk..
..kwwwwwwk..
..kwwGGwwk..
..kwwwwwwk..
..kkkkkkkk..
.....kk.....
.....kk.....
....kkkk....""",
    "ac": """
............
kkkkkkkkkkkk
kwwwwwwwwwwk
kwwwwwwwwGwk
kwwwwwwwwwwk
kssssssssssk
kkkkkkkkkkkk
..b..b..b...
.b..b..b....
..b..b..b...
............
............""",
    "tv": """
............
kkkkkkkkkkkk
kBBBBBBBBBBk
kBbbBBBBBBBk
kBBBBBBBBBBk
kBBBBBBGGBBk
kBBBBBGGGGBk
kkkkkkkkkkkk
.....kk.....
...kkkkkk...
............
............""",
    "light": """
....kkkk....
...kyyyyk...
..kyywyyyk..
..kyywyyyk..
..kyyyyyyk..
..kyyyyyyk..
...kyyyyk...
....kook....
....kssk....
....kddk....
.....kk.....
............""",
    "heater": """
............
.kkkkkkkkkk.
.kokokokook.
.kokokokook.
.kokokokook.
.kokokokook.
.kokokokook.
.kkkkkkkkkk.
.kd......dk.
............
............
............""",
    "dehumidifier": """
..kkkkkkkk..
..kwwwwwwk..
..kwddddwk..
..kwwwwwwk..
..kwwbbwwk..
..kwbbbbwk..
..kwbbbbwk..
..kwwbbwwk..
..kwwwwwwk..
..kwwwwwwk..
..kkkkkkkk..
...k....k...""",
    "sensor": """
.....kk.....
....kwwk....
....kwwk....
....kwrk....
....kwrk....
....kwrk....
...kwrrwk...
..krrrrrrk..
..krrrrrrk..
...krrrrk...
....kkkk....
............""",
    "camera": """
............
...kkkkkk...
..kwwwwwwk..
.kwwkkkkwwk.
.kwkBBbBkwk.
.kwkBBBBkwk.
.kwwkkkkwwk.
..kwwwrwwk..
...kkkkkk...
....kddk....
...kddddk...
...kkkkkk...""",
    "speaker": """
...kkkkkk...
...kddddk...
...kdggdk...
...kddddk...
...kdkkdk...
...kkggkk...
...kgddgk...
...kkggkk...
...kdkkdk...
...kddddk...
...kkkkkk...
............""",
    "airer": """
.kkkkkkkkkk.
.kssssssssk.
.kkyyyyyykk.
..d......d..
...d....d...
..d......d..
...d....d...
..d......d..
kkkkkkkkkkkk
.c........c.
kkkkkkkkkkkk
............""",
    "clock": """
............
............
..kkkkkkkk..
.kssssssssk.
.kskkkkkksk.
.kskyykyksk.
.kskykyyksk.
.kskkkkkksk.
.kssssssssk.
..kkkkkkkk..
....kssk....
...kkkkkk...""",
    "gateway": """
............
............
...kkkkkk...
..kwwwwwwk..
.kwBBBBBBwk.
.kwBggggBwk.
.kwBBBBBBwk.
.kwwwwwwwwk.
.kssssssssk.
..kddddddk..
...kkkkkk...
............""",
    "lock": """
....kkkk....
....kssk....
....kddk....
....kwwk....
....kwwk....
....kddk....
....kGGk....
....ksskkkk.
....ksssssk.
....ksskkkk.
....kssk....
....kkkk....""",
    "hood": """
....kkkk....
....kssk....
....kssk....
....kssk....
...kssssk...
..kssssssk..
.kssssssssk.
kkkkkkkkkkkk
kykddddddkyk
.kkkkkkkkkk.
..y......y..
............""",
    "kitchen": """
............
.....kk.....
...kkkkkk...
..kssssssk..
kkkkkkkkkkkk
.kssssssssk.
.kssssssssk.
.kssssssssk.
.kssssssssk.
..kkkkkkkk..
..kooooook..
............""",
    "printer": """
............
...kkkkkk...
...kwwwwk...
.kkkkkkkkkk.
.kssssssssk.
.kssssssGsk.
.kddddddddk.
.kdkwwwwkdk.
.kkkwwwwkkk.
....kkkk....
............
............""",
    "air-purifier": """
...kkkkkk...
..kwwwwwwk..
..kwkkkkwk..
..kwwwwwwk..
..kwgwgwwk..
..kwwgwgwk..
..kwgwgwwk..
..kwwgwgwk..
..kwwwwwwk..
..kwwccwwk..
..kkkkkkkk..
............""",
    "purifier": """
...kkkkkk...
..kwwwwwwk..
..kwwbbwwk..
..kwbbbbwk..
..kwbbbbwk..
..kwwbbwwk..
..kwwwwwwk..
..kwddddwk..
..kwwwwwwk..
..kwwGwwwk..
..kkkkkkkk..
............""",
    "curtain": """
kkkkkkkkkkkk
knnnkbbknnnk
knonkbbknonk
knnnkbbknnnk
knonkbwknonk
knnnkbbknnnk
knonkbbknonk
knnnkbbknnnk
knonkkkknonk
knnnk..knnnk
kkkkk..kkkkk
............""",
    "fridge": """
..kkkkkkkk..
..kwwwwwwk..
..kwwwwkwk..
..kwwwwkwk..
..kwwwwwwk..
..kkkkkkkk..
..kwwwwwwk..
..kwwwwkwk..
..kwwwwkwk..
..kwwwwkwk..
..kwwwwwwk..
..kkkkkkkk..""",
    "water-heater": """
..kkkkkkkk..
..kwwwwwwk..
..kwkkkkwk..
..kwkookwk..
..kwkkkkwk..
..kwwwwwwk..
..kwwwwrwk..
..kwwwwwwk..
..kkkkkkkk..
....dk.dk...
....dk.dk...
............""",
    "washer": """
.kkkkkkkkkk.
.kwwwwwGGwk.
.kkkkkkkkkk.
.kwwkkkkwwk.
.kwkbbbbkwk.
.kwkbBBbkwk.
.kwkbBBbkwk.
.kwkbbbbkwk.
.kwwkkkkwwk.
.kwwwwwwwwk.
.kkkkkkkkkk.
............""",

}


def draw(rows: list[str]) -> Image.Image:
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        assert len(row) == 12, (row, len(row))
        for x, ch in enumerate(row):
            if ch != ".":
                im.putpixel((x, y), PAL[ch] + (255,))
    return im


def main() -> None:
    for name, art in SPRITES.items():
        rows = [r for r in art.strip("\n").split("\n")]
        assert len(rows) == 12, (name, len(rows))
        on = draw(rows)
        rgb = on.convert("RGB")
        off = ImageEnhance.Brightness(ImageEnhance.Color(rgb).enhance(0.25)).enhance(0.72).convert("RGBA")
        off.putalpha(on.getchannel("A"))
        on.save(OUT / f"badge-{name}-on.png")
        off.save(OUT / f"badge-{name}-off.png")
    print(f"{len(SPRITES)} badges → {OUT}")


if __name__ == "__main__":
    main()
