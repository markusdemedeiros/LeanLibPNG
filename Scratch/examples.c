#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <png.h>

/* Helper: print error and exit */
static void die(const char *msg, png_image *img) {
    if (img && img->warning_or_error)
        fprintf(stderr, "libpng: %s\n", img->message);
    fprintf(stderr, "fatal: %s\n", msg);
    exit(1);
}

/* ------------------------------------------------------------------ */
/* Example 1: Create a solid red 4x4 RGB PNG                           */
/* ------------------------------------------------------------------ */
static void example1(void) {
    png_image img;
    memset(&img, 0, sizeof(img));
    img.version = PNG_IMAGE_VERSION;
    img.width   = 4;
    img.height  = 4;
    img.format  = PNG_FORMAT_RGB;

    /* 3 bytes per pixel */
    unsigned char buf[4 * 4 * 3];
    for (int i = 0; i < 4 * 4; i++) {
        buf[i*3 + 0] = 255; /* R */
        buf[i*3 + 1] = 0;   /* G */
        buf[i*3 + 2] = 0;   /* B */
    }

    if (!png_image_write_to_file(&img, "red.png", 0, buf, 0, NULL))
        die("example1: write failed", &img);

    printf("example1: wrote red.png (%ux%u RGB)\n", img.width, img.height);
}

/* ------------------------------------------------------------------ */
/* Example 2: Create a 256x1 grayscale gradient PNG                   */
/* ------------------------------------------------------------------ */
static void example2(void) {
    png_image img;
    memset(&img, 0, sizeof(img));
    img.version = PNG_IMAGE_VERSION;
    img.width   = 256;
    img.height  = 1;
    img.format  = PNG_FORMAT_GRAY;

    unsigned char buf[256];
    for (int i = 0; i < 256; i++)
        buf[i] = (unsigned char)i;

    if (!png_image_write_to_file(&img, "gradient.png", 0, buf, 0, NULL))
        die("example2: write failed", &img);

    printf("example2: wrote gradient.png (%ux%u GRAY)\n", img.width, img.height);
}

/* ------------------------------------------------------------------ */
/* Example 3: Create an 8x8 RGBA checkerboard (red vs transparent)    */
/* ------------------------------------------------------------------ */
static void example3(void) {
    png_image img;
    memset(&img, 0, sizeof(img));
    img.version = PNG_IMAGE_VERSION;
    img.width   = 8;
    img.height  = 8;
    img.format  = PNG_FORMAT_RGBA;

    unsigned char buf[8 * 8 * 4];
    for (int y = 0; y < 8; y++) {
        for (int x = 0; x < 8; x++) {
            int idx = (y * 8 + x) * 4;
            if ((x + y) % 2 == 0) {
                /* opaque red */
                buf[idx+0] = 255; buf[idx+1] = 0; buf[idx+2] = 0; buf[idx+3] = 255;
            } else {
                /* fully transparent */
                buf[idx+0] = 0; buf[idx+1] = 0; buf[idx+2] = 0; buf[idx+3] = 0;
            }
        }
    }

    if (!png_image_write_to_file(&img, "checker.png", 0, buf, 0, NULL))
        die("example3: write failed", &img);

    printf("example3: wrote checker.png (%ux%u RGBA checkerboard)\n", img.width, img.height);
}

/* ------------------------------------------------------------------ */
/* Example 4: Read a PNG and print metadata (no pixel decode)          */
/* ------------------------------------------------------------------ */
static void example4(const char *filename) {
    png_image img;
    memset(&img, 0, sizeof(img));
    img.version = PNG_IMAGE_VERSION;

    if (!png_image_begin_read_from_file(&img, filename))
        die("example4: begin_read failed", &img);

    printf("example4: %s — %ux%u format=0x%x flags=0x%x warning_or_error=%u\n",
           filename, img.width, img.height, img.format, img.flags,
           img.warning_or_error);
    if (img.warning_or_error)
        printf("  message: %s\n", img.message);

    png_image_free(&img);
}

/* ------------------------------------------------------------------ */
/* Example 5: Read a PNG into RGBA, dump first 4 pixels               */
/* ------------------------------------------------------------------ */
static void example5(const char *filename) {
    png_image img;
    memset(&img, 0, sizeof(img));
    img.version = PNG_IMAGE_VERSION;

    if (!png_image_begin_read_from_file(&img, filename))
        die("example5: begin_read failed", &img);

    img.format = PNG_FORMAT_RGBA;

    size_t buf_size = PNG_IMAGE_SIZE(img);
    unsigned char *buf = malloc(buf_size);
    if (!buf) die("example5: malloc failed", NULL);

    if (!png_image_finish_read(&img, NULL, buf, 0, NULL))
        die("example5: finish_read failed", &img);

    printf("example5: %s — first 4 pixels (RGBA):\n", filename);
    int npix = (img.width * img.height < 4) ? (int)(img.width * img.height) : 4;
    for (int i = 0; i < npix; i++)
        printf("  pixel[%d] = {%3u, %3u, %3u, %3u}\n",
               i, buf[i*4], buf[i*4+1], buf[i*4+2], buf[i*4+3]);

    free(buf);
}

/* ------------------------------------------------------------------ */
/* Example 6: Read a PNG, write it back out as grayscale              */
/* ------------------------------------------------------------------ */
static void example6(const char *filename) {
    png_image img;
    memset(&img, 0, sizeof(img));
    img.version = PNG_IMAGE_VERSION;

    if (!png_image_begin_read_from_file(&img, filename))
        die("example6: begin_read failed", &img);

    img.format = PNG_FORMAT_GRAY;

    size_t buf_size = PNG_IMAGE_SIZE(img);
    unsigned char *buf = malloc(buf_size);
    if (!buf) die("example6: malloc failed", NULL);

    if (!png_image_finish_read(&img, NULL, buf, 0, NULL))
        die("example6: finish_read failed", &img);

    /* Reset for writing */
    png_image out;
    memset(&out, 0, sizeof(out));
    out.version = PNG_IMAGE_VERSION;
    out.width   = img.width;
    out.height  = img.height;
    out.format  = PNG_FORMAT_GRAY;

    if (!png_image_write_to_file(&out, "gray_out.png", 0, buf, 0, NULL))
        die("example6: write failed", &out);

    printf("example6: %s -> gray_out.png (%ux%u GRAY)\n",
           filename, img.width, img.height);

    free(buf);
}

/* ------------------------------------------------------------------ */
int main(void) {
    example1();
    example2();
    example3();

    /* Examples 4-6 use one of the files we just created */
    example4("checker.png");
    example5("checker.png");
    example6("red.png");

    return 0;
}
