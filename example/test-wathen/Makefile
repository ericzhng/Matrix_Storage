AR = ar
CCFLAG = -lm
TARGET = wathen_prb
LIB_DIR = ./

all: $(TARGET)

$(TARGET): wathen_prb.cpp $(LIB_DIR)/wathen.a
	g++ $^ -o $@ -I$(LIB_DIR) $(CCFLAG)


# cpp library
$(LIB_DIR)/wathen.a: $(LIB_DIR)/wathen.o
	$(AR) rcs $@ $^
	rm $<

$(LIB_DIR)/wathen.o: $(LIB_DIR)/wathen.cpp $(LIB_DIR)/wathen.hpp
	g++ -c -o $@ $< $(CCFLAG)

run:
	./$(TARGET)

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
