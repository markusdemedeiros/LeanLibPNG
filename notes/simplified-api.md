# libpng Simplified API Summary (Chapter V)

## `png_image` struct fields

- `opaque` — internal; init to NULL, free with `png_image_free`
- `version` — must be `PNG_IMAGE_VERSION`
- `width`, `height` — pixel dimensions
- `format` — bitmask describing in-memory layout
- `flags` — informational flags (colorspace, speed, 16-bit hint)
- `colormap_entries` — entries in colormap (write only)
- `warning_or_error` — 0=ok, 1=warn, 2=err, 3=both
- `message[64]` — null-terminated error/warning string

## Format flags (`PNG_FORMAT_FLAG_*`)

- `ALPHA`, `COLOR`, `LINEAR` (16-bit), `COLORMAP`, `BGR`, `AFIRST`
- Predefined 8-bit sRGB: `PNG_FORMAT_{GRAY,GA,AG,RGB,BGR,RGBA,ARGB,BGRA,ABGR}`
- Linear 16-bit: `PNG_FORMAT_LINEAR_{Y,Y_ALPHA,RGB,RGB_ALPHA}`
- Colormapped: `PNG_FORMAT_{RGB,BGR,RGBA,ARGB,BGRA,ABGR}_COLORMAP`

## Image flags (`PNG_IMAGE_FLAG_*`)

- `COLORSPACE_NOT_sRGB` — RGB not sRGB
- `FAST` — write: speed over compression
- `16BIT_sRGB` — read: treat 16-bit input as sRGB

## Read API

- `png_image_begin_read_from_file(image, filename)`
- `png_image_begin_read_from_stdio(image, FILE*)`
- `png_image_begin_read_from_memory(image, ptr, size)`
- `png_image_finish_read(image, background, buffer, row_stride, colormap)`

## Write API

- `png_image_write_to_file(image, filename, convert_to_8bit, buffer, row_stride, colormap)`
- `png_image_write_to_stdio(image, FILE*, convert_to_8bit, buffer, row_stride, colormap)`
- `png_image_write_to_memory(image, memory, memory_bytes*, convert_to_8bit, buffer, row_stride, colormap)`

## Cleanup

- `png_image_free(image)` — frees `opaque`; also called implicitly by `finish_read` on success

## Key macros (buffer sizing)

- `PNG_IMAGE_SIZE(image)` — total buffer bytes
- `PNG_IMAGE_ROW_STRIDE(image)` — components per row
- `PNG_IMAGE_BUFFER_SIZE(image, row_stride)`
- `PNG_IMAGE_COLORMAP_SIZE(image)`

---

## PNG_FORMAT_* detail

Format is a bitmask built from these flags:

| Flag | Meaning |
|------|---------|
| `FLAG_COLOR` | color (RGB) vs grayscale |
| `FLAG_ALPHA` | has alpha channel |
| `FLAG_LINEAR` | 16-bit linear samples; else 8-bit sRGB |
| `FLAG_COLORMAP` | pixel data is 1-byte indices into a colormap |
| `FLAG_BGR` | byte order is BGR instead of RGB |
| `FLAG_AFIRST` | alpha byte comes first instead of last |

- All combinations are valid; predefined names are shorthands (e.g. `PNG_FORMAT_RGBA` = `FLAG_COLOR | FLAG_ALPHA`)
- Never set `FLAG_COLORMAP` directly — use `png_image_{read,write}_colormap`
- `FLAG_BGR` and `FLAG_AFIRST` may not be available on all builds
- Linear (16-bit) formats have no BGR or AFIRST variants; component order is fixed
- 8-bit: 1 byte per channel, sRGB encoded for color/gray, linear for alpha
- 16-bit (`FLAG_LINEAR`): 2 bytes per channel, native byte order, fully linear

## PNG_IMAGE macros detail

**Sample macros** (describe one pixel or one colormap entry):
- `PNG_IMAGE_SAMPLE_CHANNELS(fmt)` — number of channels (1..4)
- `PNG_IMAGE_SAMPLE_COMPONENT_SIZE(fmt)` — bytes per channel (1 or 2)
- `PNG_IMAGE_SAMPLE_SIZE(fmt)` — bytes per sample = channels × component size
- `PNG_IMAGE_MAXIMUM_COLORMAP_COMPONENTS(fmt)` — max components for a 256-entry colormap

**Pixel macros** (for colormapped images a pixel is always 1 byte, otherwise same as sample):
- `PNG_IMAGE_PIXEL_CHANNELS(fmt)`
- `PNG_IMAGE_PIXEL_COMPONENT_SIZE(fmt)`
- `PNG_IMAGE_PIXEL_SIZE(fmt)`

**Row/image macros** (take a `png_image`, not just a format):
- `PNG_IMAGE_ROW_STRIDE(image)` — minimum components between rows; multiply by component size to get bytes
- `PNG_IMAGE_BUFFER_SIZE(image, row_stride)` — total bytes for a custom stride
- `PNG_IMAGE_SIZE(image)` — total bytes at minimum stride (use for `malloc`)
- `PNG_IMAGE_COLORMAP_SIZE(image)` — bytes for colormap buffer (always sized for 256 entries)

All macros are compile-time constants if their arguments are constants — usable in array declarations, `case` labels, and `#if` tests.

## `png_imagep`

Just a libpng typedef for `png_image *`. All API functions take `png_imagep`; it's the same as passing a pointer directly.

## Read API detail

**Setup:** zero the struct (`memset` or init `opaque=NULL`), set `version = PNG_IMAGE_VERSION`.

**Begin read** (fills `width`, `height`, `format`, `flags` from PNG header; does not decode pixels):
- `png_image_begin_read_from_file(image, filename)`
- `png_image_begin_read_from_stdio(image, FILE*)`
- `png_image_begin_read_from_memory(image, ptr, size)`

After begin, set `image.format` to the desired in-memory format (assign directly), then allocate `PNG_IMAGE_SIZE(image)` bytes.

**Finish read** (decodes pixels, frees internal state):
- `png_image_finish_read(image, background, buffer, row_stride, colormap)`
  - `background` — sRGB color to composite against when removing alpha from 8-bit format; NULL = composite into buffer; ignored for linear (always composites on black)
  - `row_stride` — components between rows; positive=top-down, negative=bottom-up, 0=auto
  - `colormap` — destination for colormap data, or NULL

**Cleanup:** call `png_image_free` to abort after begin but before finish; finish frees implicitly on success.

**Return values:** non-zero on success, zero on failure — check `warning_or_error` and `message`.

## Write API detail

**Setup:** `memset` to zero, then set `version`, `width`, `height`, `format`, `flags` (0 or `COLORSPACE_NOT_sRGB`), `colormap_entries`.

**Write functions:**
- `png_image_write_to_file(image, filename, convert_to_8bit, buffer, row_stride, colormap)`
- `png_image_write_to_stdio(image, FILE*, convert_to_8bit, buffer, row_stride, colormap)`
- `png_image_write_to_memory(image, memory, memory_bytes*, convert_to_8bit, buffer, row_stride, colormap)`

**Common parameters:**
- `convert_to_8bit` — if 16-bit linear input, convert to 8-bit sRGB on output
- `row_stride` — same convention as read; 0=auto
- `colormap` — colormap buffer or NULL

**`write_to_memory` two-pass sizing:** call with `memory=NULL` to get required size in `*memory_bytes`, then allocate and call again.

**Limitations:** no interlacing, no sub-8-bit pixels, no indexed/paletted images, no ancillary chunks.

**Return values:** non-zero on success, zero on failure — check `warning_or_error` and `message`.

## Wrapping recommendations

- **Wrap**: all 3 read sources, all 3 write sinks, `png_image_free`, struct fields, error checking
- **Skip/defer**: colormap variants, `AFIRST`/`BGR` formats, `LINEAR` formats, `png_image_write_to_memory`, `FAST` and `16BIT_sRGB` flags
