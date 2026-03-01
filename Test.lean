import LeanPNG

open LibPNG

def checkEq [BEq α] [Repr α] (desc : String) (actual expected : α) : IO Unit := do
  if actual != expected then
    throw (IO.userError s!"{desc}: expected {repr expected}, got {repr actual}")

def testDefaults : IO Unit := do
  let i ← PNGImage.new
  checkEq "default width"  (← i.getWidth)  0
  checkEq "default height" (← i.getHeight) 0

def testSetWidth : IO Unit := do
  let i ← PNGImage.new
  i.setWidth 640
  checkEq "width after set" (← i.getWidth) 640

def testSetHeight : IO Unit := do
  let i ← PNGImage.new
  i.setHeight 480
  checkEq "height after set" (← i.getHeight) 480

def testWidthHeightIndependent : IO Unit := do
  let i ← PNGImage.new
  i.setWidth 100
  i.setHeight 200
  checkEq "width unchanged by setHeight" (← i.getWidth)  100
  checkEq "height unchanged by setWidth" (← i.getHeight) 200

def testDefaultFormat : IO Unit := do
  let i ← PNGImage.new
  -- PNG_FORMAT_GRAY = 0, so default (zeroed) format is gray
  checkEq "default format is 0" (← i.getFormatRaw) 0

def testSetFormat : IO Unit := do
  let i ← PNGImage.new
  i.setFormatRaw (← PNGFormat.rgb.toUInt32)
  checkEq "format after set to rgb" (← i.getFormatRaw) (← PNGFormat.rgb.toUInt32)

def testFormatRoundtrip : IO Unit := do
  let i ← PNGImage.new
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  checkEq "rgba roundtrip" (← i.getFormatRaw) (← PNGFormat.rgba.toUInt32)

def testFormatsDistinct : IO Unit := do
  let rgb  ← PNGFormat.rgb.toUInt32
  let rgba ← PNGFormat.rgba.toUInt32
  let gray ← PNGFormat.gray.toUInt32
  if rgb == rgba || rgb == gray || rgba == gray then
    throw (IO.userError "expected rgb, rgba, gray to have distinct format values")

def testWriteToFile : IO Unit := do
  let path := "/tmp/leanpng_test.png"
  let i ← PNGImage.new
  i.setWidth 2
  i.setHeight 2
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let size := (← i.imageSize).toNat
  let buffer := ByteArray.mk #[
    255, 0,   0,   255,
    0,   255, 0,   255,
    0,   0,   255, 255,
    255, 255, 255, 255
  ]
  unless buffer.size == size do
    throw (IO.userError s!"buffer size mismatch: expected {size}, got {buffer.size}")
  i.writeToFile path buffer 0
  unless (← System.FilePath.pathExists path) do
    throw (IO.userError s!"expected file {path} to exist after write")

def main : IO Unit := do
  testDefaults
  testSetWidth
  testSetHeight
  testWidthHeightIndependent
  testDefaultFormat
  testSetFormat
  testFormatRoundtrip
  testFormatsDistinct
  testWriteToFile
  println! "All tests passed."
