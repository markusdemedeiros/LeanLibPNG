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


def test2x2 := ByteArray.mk #[
    255, 0,   0,   255,
    0,   255, 0,   255,
    0,   0,   255, 255,
    255, 255, 255, 255
  ]

def expected2x2_hexdump : ByteArray := ByteArray.mk #[
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x02, 0x08, 0x06, 0x00, 0x00, 0x00, 0x72, 0xb6, 0x0d,
  0x24, 0x00, 0x00, 0x00, 0x01, 0x73, 0x52, 0x47, 0x42, 0x00, 0xae, 0xce, 0x1c, 0xe9, 0x00, 0x00,
  0x00, 0x19, 0x49, 0x44, 0x41, 0x54, 0x08, 0x99, 0x05, 0xc1, 0x01, 0x0d, 0x00, 0x00, 0x0c, 0xc3,
  0x20, 0x96, 0xdc, 0xbf, 0xe5, 0x1e, 0x44, 0xd2, 0x4d, 0xc2, 0x03, 0x3e, 0xff, 0x06, 0x00, 0x3e,
  0xe7, 0x9a, 0xaf, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82
]

def testOutputDir : String := "test-output"
def test2x2Path : String := testOutputDir ++ "/2x2.png"

def testWriteToFile : IO Unit := do
  let path := test2x2Path
  let i ← PNGImage.new
  i.setWidth 2
  i.setHeight 2
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let size := (← i.imageSize).toNat
  unless test2x2.size == size do
    throw (IO.userError s!"buffer size mismatch: expected {size}, got {test2x2.size}")
  i.writeToFile path test2x2 0
  unless (← System.FilePath.pathExists path) do
    throw (IO.userError s!"expected file {path} to exist after write")

def testWriteToMemory : IO Unit := do
  let i ← PNGImage.new
  i.setWidth 2
  i.setHeight 2
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let size := (← i.imageSize).toNat
  unless test2x2.size == size do
    throw (IO.userError s!"buffer size mismatch: expected {size}, got {test2x2.size}")
  let out ← i.writeToMemory test2x2 0
  unless out == expected2x2_hexdump do
    throw (IO.userError "writeToMemory output does not match expected PNG bytes")

def testBeginReadFromFile : IO Unit := do
  -- depends on testWriteToFile having run first
  let i ← PNGImage.new
  i.beginReadFromFile test2x2Path
  checkEq "width after begin read"  (← i.getWidth)  2
  checkEq "height after begin read" (← i.getHeight) 2

def testRoundTrip : IO Unit := do
  -- depends on testWriteToFile having run first
  let i ← PNGImage.new
  i.beginReadFromFile test2x2Path
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let pixels ← i.finishRead 0
  unless pixels == test2x2 do
    throw (IO.userError "round-trip pixel data does not match original")

def testMemoryRoundTrip : IO Unit := do
  let i ← PNGImage.new
  i.setWidth 2
  i.setHeight 2
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let encoded ← i.writeToMemory test2x2 0
  let j ← PNGImage.new
  j.beginReadFromMemory encoded
  j.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let pixels ← j.finishRead 0
  unless pixels == test2x2 do
    throw (IO.userError "in-memory round-trip pixel data does not match original")

def testReadBadFile : IO Unit := do
  let i ← PNGImage.new
  let threw ← try
    i.beginReadFromFile "nonexistent.png"
    pure false
  catch _ => pure true
  unless threw do
    throw (IO.userError "expected beginReadFromFile to throw on nonexistent file")

def testFormatConversion : IO Unit := do
  -- Write as RGBA, read back as RGB (drops alpha)
  let i ← PNGImage.new
  i.setWidth 2
  i.setHeight 2
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let encoded ← i.writeToMemory test2x2 0
  let j ← PNGImage.new
  j.beginReadFromMemory encoded
  j.setFormatRaw (← PNGFormat.rgb.toUInt32)
  let pixels ← j.finishRead 0
  -- 2x2 RGB = 12 bytes: red(255,0,0) green(0,255,0) blue(0,0,255) white(255,255,255)
  let expectedRGB := ByteArray.mk #[
    255, 0,   0,
    0,   255, 0,
    0,   0,   255,
    255, 255, 255
  ]
  unless pixels == expectedRGB do
    throw (IO.userError "RGBA→RGB format conversion produced wrong pixels")

def testImageSize : IO Unit := do
  let i ← PNGImage.new
  i.setWidth 10
  i.setHeight 20
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  -- 10 * 20 * 4 bytes per pixel = 800
  checkEq "imageSize for 10x20 RGBA" (← i.imageSize) 800

def testMultipleImages : IO Unit := do
  -- Two independent PNGImage instances don't interfere
  let a ← PNGImage.new
  let b ← PNGImage.new
  a.setWidth 10
  b.setWidth 20
  checkEq "a width" (← a.getWidth) 10
  checkEq "b width" (← b.getWidth) 20

def testFormatConversionGray : IO Unit := do
  -- Write as RGBA, read back as grayscale
  let i ← PNGImage.new
  i.setWidth 2
  i.setHeight 2
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let encoded ← i.writeToMemory test2x2 0
  let j ← PNGImage.new
  j.beginReadFromMemory encoded
  j.setFormatRaw (← PNGFormat.gray.toUInt32)
  let pixels ← j.finishRead 0
  -- 2x2 gray = 4 bytes; values are luminance conversions
  checkEq "gray pixel count" pixels.size 4

def test1x1 : IO Unit := do
  let i ← PNGImage.new
  i.setWidth 1
  i.setHeight 1
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let pixel := ByteArray.mk #[128, 64, 32, 255]
  let encoded ← i.writeToMemory pixel 0
  let j ← PNGImage.new
  j.beginReadFromMemory encoded
  j.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let out ← j.finishRead 0
  unless out == pixel do
    throw (IO.userError "1x1 round-trip failed")

def testLargeImage : IO Unit := do
  let w : UInt32 := 256
  let h : UInt32 := 256
  let i ← PNGImage.new
  i.setWidth w
  i.setHeight h
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let size := (← i.imageSize).toNat
  checkEq "large image buffer size" size (256 * 256 * 4)
  -- Generate a gradient: R=x, G=y, B=0, A=255
  let mut buf := ByteArray.empty
  for y in [:256] do
    for x in [:256] do
      buf := buf.push x.toUInt8
      buf := buf.push y.toUInt8
      buf := buf.push 0
      buf := buf.push 255
  let encoded ← i.writeToMemory buf 0
  let j ← PNGImage.new
  j.beginReadFromMemory encoded
  checkEq "large image width"  (← j.getWidth)  256
  checkEq "large image height" (← j.getHeight) 256
  j.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let pixels ← j.finishRead 0
  unless pixels == buf do
    throw (IO.userError "256x256 round-trip failed")

def testWriteBadState : IO Unit := do
  let i ← PNGImage.new
  -- width=0 should cause libpng to reject the write
  i.setWidth 0
  i.setHeight 0
  i.setFormatRaw (← PNGFormat.rgba.toUInt32)
  let buf := ByteArray.empty
  let threw ← try
    i.writeToFile (testOutputDir ++ "/bad.png") buf 0
    pure false
  catch _ => pure true
  unless threw do
    throw (IO.userError "expected writeToFile to throw with width=0")

def main : IO Unit := do
  -- Reset test output directory
  try IO.FS.removeDirAll testOutputDir catch _ => pure ()
  IO.FS.createDirAll testOutputDir
  testDefaults
  testSetWidth
  testSetHeight
  testWidthHeightIndependent
  testDefaultFormat
  testSetFormat
  testFormatRoundtrip
  testFormatsDistinct
  testWriteToFile
  testWriteToMemory
  testBeginReadFromFile
  testRoundTrip
  testMemoryRoundTrip
  testReadBadFile
  testFormatConversion
  testImageSize
  testMultipleImages
  testFormatConversionGray
  test1x1
  testLargeImage
  testWriteBadState
  println! "All tests passed."
