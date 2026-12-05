AR = ar
CCFLAG = -lm
LIB_DIR = src

all: cc_to_st-c st_to_cc-c cc_to_st-cpp st_to_cc-cpp cc_to_st-fortran st_to_cc-fortran

cc_to_st-c: cc_to_st_prb.c $(LIB_DIR)/cc_to_st-c.a
	gcc $^ -o $@ -I$(LIB_DIR) $(CCFLAG)

st_to_cc-c: st_to_cc_prb.c $(LIB_DIR)/st_to_cc-c.a
	gcc $^ -o $@ -I$(LIB_DIR) $(CCFLAG)

cc_to_st-cpp: cc_to_st_prb.cpp $(LIB_DIR)/cc_to_st-cpp.a
	g++ $^ -o $@ -I$(LIB_DIR) $(CCFLAG) -std=c++11

st_to_cc-cpp: st_to_cc_prb.cpp $(LIB_DIR)/st_to_cc-cpp.a
	g++ $^ -o $@ -I$(LIB_DIR) $(CCFLAG) -std=c++11

cc_to_st-fortran: cc_to_st_prb.f90 $(LIB_DIR)/cc_to_st-fortran.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)

st_to_cc-fortran: st_to_cc_prb.f90 $(LIB_DIR)/st_to_cc-fortran.a
	gfortran $^ -o $@ -I$(LIB_DIR) $(CCFLAG)



# c library
$(LIB_DIR)/cc_to_st-c.a: $(LIB_DIR)/cc_to_st-c.o
	$(AR) rcs $@ $^
	rm $^
	
$(LIB_DIR)/st_to_cc-c.a: $(LIB_DIR)/st_to_cc-c.o
	$(AR) rcs $@ $^
	rm $^

$(LIB_DIR)/cc_to_st-c.o: $(LIB_DIR)/cc_to_st.c $(LIB_DIR)/cc_to_st.h
	gcc -c -o $@ $< $(CCFLAG)

$(LIB_DIR)/st_to_cc-c.o: $(LIB_DIR)/st_to_cc.c $(LIB_DIR)/st_to_cc.h
	gcc -c -o $@ $< $(CCFLAG)



# cpp library
$(LIB_DIR)/cc_to_st-cpp.a: $(LIB_DIR)/cc_to_st-cpp.o
	$(AR) rcs $@ $^
	rm $^

$(LIB_DIR)/st_to_cc-cpp.a: $(LIB_DIR)/st_to_cc-cpp.o
	$(AR) rcs $@ $^
	rm $^

$(LIB_DIR)/cc_to_st-cpp.o: $(LIB_DIR)/cc_to_st.cpp $(LIB_DIR)/cc_to_st.hpp
	g++ -c -o $@ $< $(CCFLAG)

$(LIB_DIR)/st_to_cc-cpp.o: $(LIB_DIR)/st_to_cc.cpp $(LIB_DIR)/st_to_cc.hpp
	g++ -c -o $@ $< $(CCFLAG)



# fortran library
$(LIB_DIR)/cc_to_st-fortran.a: $(LIB_DIR)/cc_to_st-fortran.o
	$(AR) rcs $@ $^
	rm $^
	
$(LIB_DIR)/st_to_cc-fortran.a: $(LIB_DIR)/st_to_cc-fortran.o
	$(AR) rcs $@ $^
	rm $^

$(LIB_DIR)/cc_to_st-fortran.o: $(LIB_DIR)/cc_to_st.f90
	gfortran -c -o $@ $< $(CCFLAG)

$(LIB_DIR)/st_to_cc-fortran.o: $(LIB_DIR)/st_to_cc.f90
	gfortran -c -o $@ $< $(CCFLAG)

TARGET1 = cc_to_st
run1:
	./$(TARGET1)-c
	./$(TARGET1)-cpp
	./$(TARGET1)-fortran

TARGET2 = st_to_cc
run2:
	./$(TARGET2)-c
	./$(TARGET2)-cpp
	./$(TARGET2)-fortran

clean:
	rm -f $(LIB_DIR)/*.o $(LIB_DIR)/*.a $(TARGET)
