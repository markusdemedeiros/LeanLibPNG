#include <png.h>
#include <stdlib.h>
#include <string.h>
#include <lean/lean.h>

/* Free a png_image structure, allocated on the heap. */
static void png_image_finalizer(void *p) {
    png_image_free((png_image *)p);
    free(p);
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
LEAN_EXPORT lean_obj_res c_new(lean_obj_arg world) {
    png_image *p = malloc(sizeof(png_image));
    memset(p, 0, sizeof(png_image));
    return lean_io_result_mk_ok(lean_alloc_external(get_png_image_class(), p));
}
