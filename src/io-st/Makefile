AR = ar
CCFLAG = -lm
TARGET = test
LIB_DIR = src

all: test-c test-cpp test-fortran

test-c: st_io_test.c $(LIB_DIR)/st_io-c.a
	gcc $^ -o $@ -I$(LIB_DIR) $(CCFLAG)

test-cpp: st_io_test.cpp $(LIB_DIR)/st_io-cpp.a
	g++ $^ -o $@ -I$(LIB_DIR) $(CCFLAG) -std=c++11

test-fortran: st_io_test.f90 $(LIB_DIR)/st_io-fortran.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)


# cpp library
$(LIB_DIR)/st_io-cpp.a: $(LIB_DIR)/st_io-cpp.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/st_io-cpp.o: $(LIB_DIR)/st_io.cpp $(LIB_DIR)/st_io.hpp
	g++ -c -o $@ $< $(CCFLAG)

# c library
$(LIB_DIR)/st_io-c.a: $(LIB_DIR)/st_io-c.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/st_io-c.o: $(LIB_DIR)/st_io.c $(LIB_DIR)/st_io.h
	gcc -c -o $@ $< $(CCFLAG)

# fortran library
$(LIB_DIR)/st_io-fortran.a: $(LIB_DIR)/st_io-fortran.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/st_io-fortran.o: $(LIB_DIR)/st_io.f90
	gfortran -c -o $@ $< $(CCFLAG)

run:
	./$(TARGET)-c
	./$(TARGET)-cpp
	./$(TARGET)-fortran

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
