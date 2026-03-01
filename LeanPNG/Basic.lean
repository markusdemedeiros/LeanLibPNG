namespace LibPNG

/-- A pointer to a libpng png_image struct. -/
opaque PNGImage : Type

namespace PNGImage

/-- Allocate a new PNGImage, with all fields set to zero. -/
@[extern "c_new"] opaque new : IO PNGImage

/-- Return the width of a PNGImage. -/
@[extern "c_get_width"] opaque getWidth (p : PNGImage) : IO UInt32

/-- Update the width of a PNGImage. -/
@[extern "c_set_width"] opaque setWidth (p : PNGImage) (w : UInt32) : IO Unit

/-- Return the width of a PNGImage. -/
@[extern "c_get_height"] opaque getHeight (p : PNGImage) : IO UInt32

/-- Update the height of a PNGImage. -/
@[extern "c_set_height"] opaque setHeight (p : PNGImage) (h : UInt32) : IO Unit

end PNGImage
end LibPNG
