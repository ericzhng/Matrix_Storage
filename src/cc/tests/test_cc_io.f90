program main

  use cc_io
  implicit none

  character ( len = 255 ) :: data_dir
  character ( len = 255 ) :: data_prefix
  integer ( kind = 4 ) :: argc

  argc = command_argument_count ( )
  if ( argc >= 1 ) then
    call get_command_argument ( 1, data_dir )
  else
    data_dir = 'data'
  end if
  data_prefix = trim ( data_dir ) // '/simple'

  call timestamp ( )
  write ( *, '(a)' ) ''
  write ( *, '(a)' ) 'CC_IO_PRB'
  write ( *, '(a)' ) '  FORTRAN90 version'
  write ( *, '(a)' ) '  Test the CC_IO library.'

  call test01 ( 'test_simple_f90' )
  call test02 ( trim ( data_prefix ) )

  write ( *, '(a)' ) ''
  write ( *, '(a)' ) 'CC_IO_PRB'
  write ( *, '(a)' ) '  Normal end of execution.'
  write ( *, '(a)' ) ''
  call timestamp ( )

end program main

subroutine test01 ( prefix )

  use cc_io
  implicit none

  character ( len = * ), intent ( in ) :: prefix
  integer ( kind = 4 ), parameter :: m = 5
  integer ( kind = 4 ), parameter :: n = 5
  integer ( kind = 4 ), parameter :: ncc = 12

  real ( kind = 8 ), dimension ( ncc ) :: acc = (/ &
    2.0d0,  3.0d0, &
    3.0d0, -1.0d0,  4.0d0, &
    4.0d0, -3.0d0,  1.0d0, 2.0d0, &
    2.0d0, &
    6.0d0, 1.0d0 /)
  integer ( kind = 4 ), dimension ( n + 1 ) :: ccc = (/ &
    1, 3, 6, 10, 11, 13 /)
  integer ( kind = 4 ), dimension ( ncc ) :: icc = (/ &
    1, 2, &
    1, 3, 5, &
    2, 3, 4, 5, &
    3, &
    2, 5 /)
  integer ( kind = 4 ) :: ncc_read
  integer ( kind = 4 ) :: n_read

  write ( *, '(a)' ) ''
  write ( *, '(a)' ) 'TEST01'
  write ( *, '(a)' ) '  Write a sparse matrix in CC format to 3 files.'
  write ( *, '(a)' ) ''
  write ( *, '(a,i4)' ) '  Full rows    M = ', m
  write ( *, '(a,i4)' ) '  Full columns N = ', n
  write ( *, '(a,i4)' ) '  Full storage   = ', m * n

  call cc_print ( m, n, ncc, icc, ccc, acc, '  The matrix in 1-based CC format:' )
  call cc_write ( prefix, ncc, n, icc, ccc, acc )

  call cc_header_read ( prefix, ncc_read, n_read )
  if ( ncc_read /= ncc .or. n_read /= n ) then
    write ( *, '(a,i0,a,i0)' ) 'TEST01 failed: header mismatch ncc=', ncc_read, ' n=', n_read
    stop 1
  end if

end subroutine test01

subroutine test02 ( prefix )

  use cc_io
  implicit none

  character ( len = * ), intent ( in ) :: prefix
  real ( kind = 8 ), allocatable :: acc(:)
  integer ( kind = 4 ), allocatable :: ccc(:)
  integer ( kind = 4 ), allocatable :: icc(:)
  integer ( kind = 4 ) :: m
  integer ( kind = 4 ) :: n
  integer ( kind = 4 ) :: ncc

  write ( *, '(a)' ) ''
  write ( *, '(a)' ) 'TEST02'
  write ( *, '(a)' ) '  Read a sparse matrix in CC format from 3 files.'

  call cc_header_read ( prefix, ncc, n )
  if ( ncc /= 12 .or. n /= 5 ) then
    write ( *, '(a,i0,a,i0)' ) 'TEST02 failed: unexpected header ncc=', ncc, ' n=', n
    stop 1
  end if

  allocate ( acc(1:ncc) )
  allocate ( ccc(1:n+1) )
  allocate ( icc(1:ncc) )

  call cc_data_read ( prefix, ncc, n, icc, ccc, acc )

  m = n
  call cc_print ( m, n, ncc, icc, ccc, acc, '  The matrix in 1-based CC format:' )

  deallocate ( acc )
  deallocate ( ccc )
  deallocate ( icc )

end subroutine test02
