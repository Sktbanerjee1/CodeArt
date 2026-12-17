Every style comes with ready-made colour schemes, and **every style accepts your own colours**.
All eight styles have two colour modes:

| Mode | What you get | How to choose |
|---|---|---|
| **Mono** | Shades of a single colour, from deep shadow to light | `palette_mode = "mono", mono = "cobalt"`, or **any colour**: a hex code like `mono = "#E0457B"` or an R colour name like `mono = "tomato"` |
| **Multi** | A set of several colours | a palette name, e.g. `multi = "tropical"`, or **your own colours**: `multi = c("#0B3954", "#087E8B", "#FF5A5F")` |

Pin-field and Silk flow call their multi setting `palette` (`palette = "aurora"` or
`palette = c(...)`) and keep their own named palettes; Liquid neon adds its looping neon palettes.
Multi is the default for pin-field, silk, discs, blocks and liquid; mono for shards, cubes and wires.

Mono presets (any style): `steel_teal` · `teal` · `emerald` · `cobalt` · `violet` · `crimson` · `amber` · `rose` · `slate` · `silver`

Multi palettes (any style): `jade_night` · `tropical` · `sunset` · `ocean` · `forest` · `ember` · `berry` · `desert` · `neon` · `slate_accent` · `sorbet` · `bauhaus` · `pastel` · `cherry_frost`

`sorbet`, `bauhaus` and `pastel` are light, paper-like palettes made for Split discs; `cherry_frost`
(reds, pinks and steel blues) was made for Floating blocks. All of them work in the other styles too.

## Number of tones

For shards, cubes, wires, discs and blocks, `n_tones` sets how many colour steps are used: fewer gives a
bold, poster-like look; more gives smoother shading.

```r
render_shards(shards_params(mono = "violet", n_tones = 4))
```

## Previewing colours before rendering

```r
list_palettes()                                    # all palette names, by style
preview_colours(SILK_PALETTES$sunset$ramp)         # show a silk palette as swatches
preview_colours(tone_palette("mono", "#E0457B", n = 6))   # the shades of your own colour
preview_colours(c("#0B3954", "#087E8B", "#FF5A5F"))      # your own multi colours
```

## Palettes by style

Each style page shows its palette sheet and examples:

- [Pin-field](Style-Pin-field#colours)
- [Silk flow](Style-Silk-flow#colours)
- [Crystal shards](Style-Crystal-shards#colours)
- [Iso cubes](Style-Iso-cubes#colours)
- [Wire flow](Style-Wire-flow#colours)
- [Split discs](Style-Split-discs#colours)
- [Floating blocks](Style-Floating-blocks#colours)
- [Liquid neon](Style-Liquid-neon#colours)

## Your own colours

Any hex code or R colour name works in every style: see [Your own colours](Your-Own-Colours).

---

← [Getting started](Getting-Started) · [Home](Home) · [Pin-field](Style-Pin-field) →
