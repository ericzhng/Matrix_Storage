AR = ar
CCFLAG = -lm
TARGET = test
LIB_DIR = src

all: test-cpp

test-cpp: hb_io_prb.cpp $(LIB_DIR)/hb_io-cpp.a
	g++ $^ -o $@ -I$(LIB_DIR) $(CCFLAG) -std=c++11


# cpp library
$(LIB_DIR)/hb_io-cpp.a: $(LIB_DIR)/hb_io-cpp.o $(LIB_DIR)/hb_io_oct-cpp.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/hb_io-cpp.o: $(LIB_DIR)/hb_io.cpp $(LIB_DIR)/hb_io.hpp
	g++ -c -o $@ $< $(CCFLAG)

$(LIB_DIR)/hb_io_oct-cpp.o: $(LIB_DIR)/hb_io_oct.cpp $(LIB_DIR)/hb_io.hpp
	g++ -c -o $@ $< $(CCFLAG) -I/usr/include/octave-4.2.2 -I/usr/include/octave-4.2.2/octave

run:
	./$(TARGET)-cpp

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
