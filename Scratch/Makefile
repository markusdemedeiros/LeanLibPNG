CC      = cc
CFLAGS  = $(shell pkg-config --cflags libpng)
LIBS    = $(shell pkg-config --libs libpng)

examples: examples.c
	$(CC) $(CFLAGS) $(LIBS) $< -o $@

clean:
	rm -f examples *.png
