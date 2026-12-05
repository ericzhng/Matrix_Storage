AR = ar
CCFLAG = -lm
TARGET = test
LIB_DIR = src

all: test-c test-fortran

test-c: mm_io_prb.c $(LIB_DIR)/mm_io-c.a
	gcc $^ -o $@ -I$(LIB_DIR) $(CCFLAG)

test-fortran: mm_io_prb.f $(LIB_DIR)/mm_io-fortran.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)


# c library
$(LIB_DIR)/mm_io-c.a: $(LIB_DIR)/mm_io-c.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/mm_io-c.o: $(LIB_DIR)/mm_io.c $(LIB_DIR)/mm_io.h
	gcc -c -o $@ $< $(CCFLAG)

# fortran library
$(LIB_DIR)/mm_io-fortran.a: $(LIB_DIR)/mm_io-fortran.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/mm_io-fortran.o: $(LIB_DIR)/mm_io.f
	gfortran -c -o $@ $< $(CCFLAG)

run:
	./$(TARGET)-c
	./$(TARGET)-fortran

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
