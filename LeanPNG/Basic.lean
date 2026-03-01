namespace LibPNG

inductive PNGFormat where
  | gray | ga | ag | rgb | bgr | rgba | argb | bgra | abgr
  | linearY | linearYA | linearRGB | linearRGBA

namespace PNGFormat

@[extern "c_format_gray"]        private opaque grayVal       : IO UInt32
@[extern "c_format_ga"]          private opaque gaVal         : IO UInt32
@[extern "c_format_ag"]          private opaque agVal         : IO UInt32
@[extern "c_format_rgb"]         private opaque rgbVal        : IO UInt32
@[extern "c_format_bgr"]         private opaque bgrVal        : IO UInt32
@[extern "c_format_rgba"]        private opaque rgbaVal       : IO UInt32
@[extern "c_format_argb"]        private opaque argbVal       : IO UInt32
@[extern "c_format_bgra"]        private opaque bgraVal       : IO UInt32
@[extern "c_format_abgr"]        private opaque abgrVal       : IO UInt32
@[extern "c_format_linear_y"]    private opaque linearYVal    : IO UInt32
@[extern "c_format_linear_ya"]   private opaque linearYAVal   : IO UInt32
@[extern "c_format_linear_rgb"]  private opaque linearRGBVal  : IO UInt32
@[extern "c_format_linear_rgba"] private opaque linearRGBAVal : IO UInt32

def toUInt32 : PNGFormat → IO UInt32
  | gray       => grayVal
  | ga         => gaVal
  | ag         => agVal
  | rgb        => rgbVal
  | bgr        => bgrVal
  | rgba       => rgbaVal
  | argb       => argbVal
  | bgra       => bgraVal
  | abgr       => abgrVal
  | linearY    => linearYVal
  | linearYA   => linearYAVal
  | linearRGB  => linearRGBVal
  | linearRGBA => linearRGBAVal

end PNGFormat

/-- A pointer to a libpng png_image struct. -/
opaque PNGImage : Type

namespace PNGImage

/-- Allocate a new PNGImage, with all fields set to zero. -/
@[extern "c_new"] opaque new : IO PNGImage

/-- Return the width of a PNGImage. -/
@[extern "c_get_width"] opaque getWidth (p : @& PNGImage) : IO UInt32

/-- Update the width of a PNGImage. -/
@[extern "c_set_width"] opaque setWidth (p : @& PNGImage) (w : UInt32) : IO Unit

/-- Return the height of a PNGImage. -/
@[extern "c_get_height"] opaque getHeight (p : @& PNGImage) : IO UInt32

/-- Update the height of a PNGImage. -/
@[extern "c_set_height"] opaque setHeight (p : @& PNGImage) (h : UInt32) : IO Unit

/-- Begin reading a PNG from a memory buffer, filling width/height/format/flags from the header. -/
@[extern "c_begin_read_from_memory"] opaque beginReadFromMemory (p : @& PNGImage) (buf : @& ByteArray) : IO Unit

/-- Finish reading a PNG, decoding pixels into a returned ByteArray. -/
@[extern "c_finish_read"] opaque finishRead (p : @& PNGImage) (rowStride : UInt32) : IO ByteArray

/-- Begin reading a PNG from a file, filling width/height/format/flags from the header. -/
@[extern "c_begin_read_from_file"] opaque beginReadFromFile (p : @& PNGImage) (filename : @& String) : IO Unit

/-- Return the required buffer size in bytes for this image. -/
@[extern "c_image_size"] opaque imageSize (p : @& PNGImage) : IO USize

/-- Write a PNGImage to a file. The buffer must be at least PNG_IMAGE_SIZE bytes. -/
@[extern "c_write_to_file"] opaque writeToFile (p : @& PNGImage) (filename : @& String) (buffer : @& ByteArray) (rowStride : UInt32) : IO Unit

/-- Write a PNGImage to memory, returning the PNG-encoded bytes. -/
@[extern "c_write_to_memory"] opaque writeToMemory (p : @& PNGImage) (buffer : @& ByteArray) (rowStride : UInt32) : IO ByteArray

/-- Return the format of a PNGImage (raw PNG_FORMAT_* value). -/
@[extern "c_get_format_raw"] opaque getFormatRaw (p : @& PNGImage) : IO UInt32

/-- Update the format of a PNGImage (raw PNG_FORMAT_* value). -/
@[extern "c_set_format_raw"] opaque setFormatRaw (p : @& PNGImage) (fmt : UInt32) : IO Unit

end PNGImage
end LibPNG
