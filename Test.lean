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

def main : IO Unit := do
  testDefaults
  testSetWidth
  testSetHeight
  testWidthHeightIndependent
  println! "All tests passed."
