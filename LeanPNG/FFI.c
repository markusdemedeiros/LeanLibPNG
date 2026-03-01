#include <png.h>
#include <stdlib.h>
#include <string.h>
#include <lean/lean.h>

/* Free a png_image structure, allocated on the heap. */
static void png_image_finalizer(void *p) {
    png_image_free((png_image *)p);
    free(p);
}

/* Update a png_image so that it has the correct default values. */
static void png_image_defaults(png_imagep p) {
    p->opaque = NULL;
    p->version = PNG_IMAGE_VERSION;
    p->flags = 0;
    p->colormap_entries = 0;
}

/* Flag used so that the png_image class is registered at most once. */
static lean_external_class *png_image_class = NULL;

/* Get the external class for png_image, registered at most once. */
static lean_external_class *get_png_image_class() {
    if (png_image_class == NULL)
        png_image_class = lean_register_external_class(png_image_finalizer, NULL);
    return png_image_class;
}

/* Allocate a new libpng png_image structure. */
LEAN_EXPORT lean_obj_res c_new() {
    png_image *p = malloc(sizeof(png_image));
    if (p == NULL)
        return lean_io_result_mk_error(lean_mk_io_user_error(lean_mk_string("malloc failed")));
    memset(p, 0, sizeof(png_image));
    png_image_defaults(p);
    return lean_io_result_mk_ok(lean_alloc_external(get_png_image_class(), p));
}

/* Obtain the width of a PNG image structure. */
LEAN_EXPORT lean_obj_res c_get_width(b_lean_obj_arg p_obj) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    return lean_io_result_mk_ok(lean_box_uint32(p->width));
}

/* Update the width of a PNG image structure. */
LEAN_EXPORT lean_obj_res c_set_width(b_lean_obj_arg p_obj, uint32_t w) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    p->width = w;
    return lean_io_result_mk_ok(lean_box(0));
}

/* Update the height of a PNG image structure. */
LEAN_EXPORT lean_obj_res c_set_height(b_lean_obj_arg p_obj, uint32_t h) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    p->height = h;
    return lean_io_result_mk_ok(lean_box(0));
}

/* Obtain the height of a PNG image structure. */
LEAN_EXPORT lean_obj_res c_get_height(b_lean_obj_arg p_obj) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    return lean_io_result_mk_ok(lean_box_uint32(p->height));
}

/* PNG_FORMAT_* constants. */
LEAN_EXPORT lean_obj_res c_format_gray()         { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_GRAY)); }
LEAN_EXPORT lean_obj_res c_format_ga()           { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_GA)); }
LEAN_EXPORT lean_obj_res c_format_ag()           { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_AG)); }
LEAN_EXPORT lean_obj_res c_format_rgb()          { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_RGB)); }
LEAN_EXPORT lean_obj_res c_format_bgr()          { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_BGR)); }
LEAN_EXPORT lean_obj_res c_format_rgba()         { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_RGBA)); }
LEAN_EXPORT lean_obj_res c_format_argb()         { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_ARGB)); }
LEAN_EXPORT lean_obj_res c_format_bgra()         { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_BGRA)); }
LEAN_EXPORT lean_obj_res c_format_abgr()         { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_ABGR)); }
LEAN_EXPORT lean_obj_res c_format_linear_y()     { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_LINEAR_Y)); }
LEAN_EXPORT lean_obj_res c_format_linear_ya()    { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_LINEAR_Y_ALPHA)); }
LEAN_EXPORT lean_obj_res c_format_linear_rgb()   { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_LINEAR_RGB)); }
LEAN_EXPORT lean_obj_res c_format_linear_rgba()  { return lean_io_result_mk_ok(lean_box_uint32(PNG_FORMAT_LINEAR_RGB_ALPHA)); }

/* Begin reading a PNG image from a memory buffer. */
LEAN_EXPORT lean_obj_res c_begin_read_from_memory(b_lean_obj_arg p_obj, b_lean_obj_arg buf_obj) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    const void* buf = lean_sarray_cptr(buf_obj);
    size_t size = lean_sarray_size(buf_obj);
    if (!png_image_begin_read_from_memory(p, buf, size))
        return lean_io_result_mk_error(lean_mk_io_user_error(lean_mk_string(p->message)));
    return lean_io_result_mk_ok(lean_box(0));
}

/* Begin reading a PNG image from a file. */
LEAN_EXPORT lean_obj_res c_begin_read_from_file(b_lean_obj_arg p_obj, b_lean_obj_arg filename_obj) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    const char* filename = lean_string_cstr(filename_obj);
    if (!png_image_begin_read_from_file(p, filename))
        return lean_io_result_mk_error(lean_mk_io_user_error(lean_mk_string(p->message)));
    return lean_io_result_mk_ok(lean_box(0));
}

/* Finish reading a PNG image, returning the pixel data as a ByteArray. */
LEAN_EXPORT lean_obj_res c_finish_read(b_lean_obj_arg p_obj, uint32_t row_stride) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    size_t size = PNG_IMAGE_SIZE(*p);
    lean_obj_res buf = lean_alloc_sarray(1, size, size);
    if (!png_image_finish_read(p, NULL, lean_sarray_cptr(buf), (png_int_32)row_stride, NULL)) {
        lean_dec(buf);
        return lean_io_result_mk_error(lean_mk_io_user_error(lean_mk_string(p->message)));
    }
    return lean_io_result_mk_ok(buf);
}

/* Return the size in bytes of the buffer required for a PNG image. */
LEAN_EXPORT lean_obj_res c_image_size(b_lean_obj_arg p_obj) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    return lean_io_result_mk_ok(lean_box_usize(PNG_IMAGE_SIZE(*p)));
}

/* Write a PNG image to a file. */
LEAN_EXPORT lean_obj_res c_write_to_file(b_lean_obj_arg p_obj, b_lean_obj_arg filename_obj, b_lean_obj_arg buffer_obj, uint32_t row_stride) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    const char* filename = lean_string_cstr(filename_obj);
    const void* buffer = lean_sarray_cptr(buffer_obj);
    int result = png_image_write_to_file(p, filename, 0, buffer, (png_int_32)row_stride, NULL);
    if (!result)
        return lean_io_result_mk_error(lean_mk_io_user_error(lean_mk_string(p->message)));
    return lean_io_result_mk_ok(lean_box(0));
}

/* Write a PNG image to a memory buffer, returned as a ByteArray. */
LEAN_EXPORT lean_obj_res c_write_to_memory(b_lean_obj_arg p_obj, b_lean_obj_arg buffer_obj, uint32_t row_stride) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    const void* buffer = lean_sarray_cptr(buffer_obj);
    /* First pass: get required output size (returns 0 by design, check warning_or_error). */
    png_alloc_size_t out_size = 0;
    png_image_write_to_memory(p, NULL, &out_size, 0, buffer, (png_int_32)row_stride, NULL);
    if (p->warning_or_error > 1)
        return lean_io_result_mk_error(lean_mk_io_user_error(lean_mk_string(p->message)));
    /* Allocate a Lean ByteArray of the required size. */
    lean_obj_res out = lean_alloc_sarray(1, out_size, out_size);
    /* Second pass: write into it. */
    if (!png_image_write_to_memory(p, lean_sarray_cptr(out), &out_size, 0, buffer, (png_int_32)row_stride, NULL)) {
        lean_dec(out);
        return lean_io_result_mk_error(lean_mk_io_user_error(lean_mk_string(p->message)));
    }
    return lean_io_result_mk_ok(out);
}

/* Obtain the format of a PNG image structure. */
LEAN_EXPORT lean_obj_res c_get_format_raw(b_lean_obj_arg p_obj) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    return lean_io_result_mk_ok(lean_box_uint32(p->format));
}

/* Update the format of a PNG image structure. */
LEAN_EXPORT lean_obj_res c_set_format_raw(b_lean_obj_arg p_obj, uint32_t fmt) {
    png_image* p = (png_image*)lean_get_external_data(p_obj);
    p->format = fmt;
    return lean_io_result_mk_ok(lean_box(0));
}
