AR = ar
CCFLAG = -lm
TARGET = test
LIB_DIR = src

all: test-c test-cpp test-fortran

test-c: hb_io_prb.c $(LIB_DIR)/hb_io-c.a
	gcc $^ -o $@ -I$(LIB_DIR) $(CCFLAG)

test-cpp: hb_io_prb.cpp $(LIB_DIR)/hb_io-cpp.a
	g++ $^ -o $@ -I$(LIB_DIR) $(CCFLAG) -std=c++11

test-fortran: hb_io_prb.f90 $(LIB_DIR)/hb_io-fortran.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)


# cpp library
$(LIB_DIR)/hb_io-cpp.a: $(LIB_DIR)/hb_io-cpp.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/hb_io-cpp.o: $(LIB_DIR)/hb_io.cpp $(LIB_DIR)/hb_io.hpp
	g++ -c -o $@ $< $(CCFLAG)

# c library
$(LIB_DIR)/hb_io-c.a: $(LIB_DIR)/hb_io-c.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/hb_io-c.o: $(LIB_DIR)/hb_io.c $(LIB_DIR)/hb_io.h
	gcc -c -o $@ $< $(CCFLAG)

# fortran library
$(LIB_DIR)/hb_io-fortran.a: $(LIB_DIR)/hb_io-fortran.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/hb_io-fortran.o: $(LIB_DIR)/hb_io.f90
	gfortran -c -o $@ $< $(CCFLAG)

run:
	./$(TARGET)-c
	./$(TARGET)-cpp
	./$(TARGET)-fortran

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
