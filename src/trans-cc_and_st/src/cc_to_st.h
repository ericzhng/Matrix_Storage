
/*
CC_PRINT prints a sparse matrix in CC format.
CC_TO_ST converts sparse matrix information from CC to ST format.
ST_PRINT prints a sparse matrix in ST format.
TIMESTAMP prints the current YMDHMS date as a time stamp.
*/

void cc_print ( int m, int n, int ncc, int icc[], int ccc[], double acc[], char *title );

void cc_to_st ( int m, int n, int ncc, int icc[], int ccc[], double acc[], int *nst, int ist[], int jst[], double ast[] );

void st_print ( int m, int n, int nst, int ist[], int jst[], double ast[], char *title );

void timestamp ( );
