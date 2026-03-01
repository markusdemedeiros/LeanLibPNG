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
