namespace LibPNG

/-- A pointer to a libpng png_image struct. -/
opaque PNGImage : Type

namespace PNGImage

/-- Allocate a new PNGImage, with all fields set to zero. -/
@[extern "c_new"]
opaque new : IO PNGImage

end PNGImage
end LibPNG
