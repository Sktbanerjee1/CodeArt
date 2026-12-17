Use any colours you like, in any style. Colours can be hex codes (`"#RRGGBB"`, from any colour
picker) or R colour names (run `colors()` to see them all).

```r
# multi: two or more colours
render_cubes(cubes_params(palette_mode = "multi", multi = c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F")))
render_silk(silk_params(palette = c("#3B2BD9", "#E0286E", "#FFC46B")))

# mono: one colour, the style makes the shades
render_discs(discs_params(palette_mode = "mono", mono = "tomato"))
render_pinfield(pinfield_params(palette_mode = "mono", mono = "#2EC4B6"))
```

**Give it a name.** `custom_palette()` checks the colours and names the palette, so files are
called `..._beach_...` instead of `..._custom-3fa91c_...`:

```r
beach <- custom_palette(c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F"), name = "beach")
preview_colours(beach)                                   # see it first
render_liquid(liquid_params(multi = beach))
```

**Use it everywhere by name.** `register_palette()` keeps a palette for the session, so its name
works like a built-in one, including in batches:

```r
register_palette("beach", c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F"))
render_blocks(blocks_params(multi = "beach"))
render_variants(render_discs, discs_params(), multi = c("beach", "sorbet", "pastel"))
```

Or try several of your own palettes at once by giving a list:

```r
render_variants(render_shards, shards_params(palette_mode = "multi"),
                multi = list(c("#264653", "#2A9D8F", "#E9C46A"), c("#22223B", "#9A8C98", "#F2E9E4")))
```

How each style uses your colours:

| Style | Your colours are used… |
|---|---|
| Pin-field | in the order given, from the edges to the glowing core; background, valley floor and pin tips are picked to match (or set `bg`, `valley`, `tip`) |
| Silk flow | in the order given along the ribbons; the background is a deep tint of the first colour (or set `bg`) |
| Shards, cubes, wires, discs, blocks | sorted from dark to light for shading; `n_tones` blends more or fewer steps |
| Liquid neon | in the order given, looping back to the first colour |

---

← [Liquid neon](Style-Liquid-neon) · [Home](Home) · [Size, shape and resolution](Size-Shape-and-Resolution) →
