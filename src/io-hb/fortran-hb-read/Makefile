AR = ar
CCFLAG = -lm
TARGET = test
LIB_DIR = ./

all: test

test: hb_read_prb.f $(LIB_DIR)/hb_read.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)

# fortran library
$(LIB_DIR)/hb_read.a: $(LIB_DIR)/hb_read.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/hb_read.o: $(LIB_DIR)/hb_read.f
	gfortran -c -o $@ $< $(CCFLAG)

run:
	./$(TARGET)

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
