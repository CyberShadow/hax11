PREFIX=/usr/local
LIBDIR=$(PREFIX)/lib/hax11

# Values of ld.so's $PLATFORM for each ABI on x86.  Unlike $LIB, whose
# value depends on how the distribution packages glibc, $PLATFORM tells
# the ABIs apart everywhere.  64-bit glibc reports "haswell" or
# "xeon_phi" instead of "x86_64" on some Intel CPUs.
PLATFORMS32=i586 i686
PLATFORMS64=x86_64 haswell xeon_phi

all: lib

lib: lib32/hax11.so lib64/hax11.so $(PLATFORMS32) $(PLATFORMS64)

lib32:
	mkdir lib32
lib64:
	mkdir lib64

$(PLATFORMS32): | lib32
	ln -sfn lib32 $@
$(PLATFORMS64): | lib64
	ln -sfn lib64 $@

lib32/hax11.so: lib32 common.c lib.c Makefile
	gcc -m32 -Wall -Wextra -g lib.c -o $@ -fPIC -shared -ldl -D_GNU_SOURCE
lib64/hax11.so: lib64 common.c lib.c Makefile
	gcc -m64 -Wall -Wextra -g lib.c -o $@ -fPIC -shared -ldl -D_GNU_SOURCE

server: common.c server.c
	gcc -o server -lpthread server.c

# The libraries stay in their original locations, for existing
# LD_PRELOAD settings which name them.
install:
	install -Dm644 lib32/hax11.so -t $(PREFIX)/lib32/
	install -Dm644 lib64/hax11.so -t $(PREFIX)/lib64/
	install -d $(LIBDIR)
	for p in $(PLATFORMS32); do ln -sfn $(PREFIX)/lib32 $(LIBDIR)/$$p; done
	for p in $(PLATFORMS64); do ln -sfn $(PREFIX)/lib64 $(LIBDIR)/$$p; done
	echo "export LD_PRELOAD=$(LIBDIR)/\\\$$PLATFORM/hax11.so " > /etc/profile.d/hax11.sh
	chmod 755 /etc/profile.d/hax11.sh

uninstall:
	rm -f $(PREFIX)/lib32/hax11.so $(PREFIX)/lib64/hax11.so
	cd $(LIBDIR) && rm -f $(PLATFORMS32) $(PLATFORMS64)
	rmdir $(LIBDIR)
	rm -f /etc/profile.d/hax11.sh

.PHONY: all lib install
