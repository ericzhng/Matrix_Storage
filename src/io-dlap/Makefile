AR = ar
CCFLAG = -lm
TARGET = test
LIB_DIR = src

all: test

test: dlap_io_prb.f90 $(LIB_DIR)/dlap_io.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)


# fortran library
$(LIB_DIR)/dlap_io.a: $(LIB_DIR)/dlap_io.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/dlap_io.o: $(LIB_DIR)/dlap_io.f90
	gfortran -c -o $@ $< $(CCFLAG)

run:
	./$(TARGET)

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
