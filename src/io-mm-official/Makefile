AR = ar
CCFLAG = -lm
LIB_DIR = ./

all: testio

testio: testio.f $(LIB_DIR)/mmio.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)


# fortran library
$(LIB_DIR)/mmio.a: $(LIB_DIR)/mmio.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/mmio.o: $(LIB_DIR)/mmio.f
	gfortran -c -o $@ $< $(CCFLAG)

run:
	./testio matrix_data.txt

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a example_read example_write

