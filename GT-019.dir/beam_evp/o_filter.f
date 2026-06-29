      program o_filter
      include '/usr/local/inc/exodusII.inc'
      character*24 infile, outfile
      integer asv(3), nparam, ng
      real*8 params(2)
      parameter (nparam=5,ng=0)

      infile = 'params.in'
      outfile = 'results.out'

c      call asvrd(infile, nparam, ng, asv, params)

      call outfilt(asv, nparam, params, ng, outfile)

      stop
      end


      subroutine asvrd(infile, nparam, ng, asv, params)
      character*24 infile
      character*30 junk
      integer i, nparam, ng, asv(3)
      real*8 params(2)
      
      open(unit=22, file=infile, status='old')

      do 10 i=1,nparam
         read(22,*) params(i), junk
 10   continue
      
      do 20 i=1,ng
         read(22,*) asv(i)
 20   continue

      close(22)
      end


      subroutine outfilt(asv, nparam, params, ng, outfile)
      integer asv(3), i, nparam, ng
      real*8 params(2)
      character*24 outfile
      character*24 expfile1,expfile2,rsfile1,rsfile2
      real*8 J_cost1, J_cost2, g(2)
      
      integer cpu_ws, exopen, exread, io_ws, idexo, ierr
      integer idexo1, idexo2
      real*8 vers, J_cost1, J_cost2, J_cost

      cpu_ws=8
      io_ws=0
      expfile1 = 'sample1.txt'
      expfile2 = 'sample2.txt'
      rsfile1 = 'all_temp1.dat'
      rsfile2 = 'all_temp2.dat'
c
c     open exodusII data base
c     page 25 of SAND92-2137
c
      idexo1 = EXOPEN ("out1.exoII", EXREAD, cpu_ws, io_ws, vers, ierr)

      call costf(idexo1, expfile1,rsfile1, J_cost1)

      idexo2 = EXOPEN ("out2.exoII", EXREAD, cpu_ws, io_ws, vers, ierr)

      call costf(idexo2, expfile2,rsfile2, J_cost2)

      J_cost = J_cost1 + J_cost2
c
c     write the squared error to the file results.out 
c     for dakota to read
c
      open(unit=33, file=outfile, status='unknown')
      write(33,1050) J_cost
 1050 format(t5,e20.10,'      f')
      return

      if (asv(1) .gt. 3) then
         write(*,*) 'Hessian is not available, exiting '
         call exit(0)
      endif

      if (asv(1) .gt. 2) then
         write(*,*) 'Gradient is not available, exiting '
         call exit(0)
      endif

      if (asv(1) .eq. 1 .or. asv(1) .eq. 3 .or. asv(1) .eq. 5 ) then
         write(33,*) J_cost, 'f'
      endif

      do 30 i=1,ng
         
         if (asv(i) .gt. 3) then
            write(*,*) 'Hessian is not available, exiting '
            call exit(0)
         endif

         if (asv(i) .gt. 2) then
            write(*,*) 'Gradient is not available, exiting '
            call exit(0)
         endif

         if (asv(i) .eq. 1 .or. asv(i) .eq. 3 .or. asv(i) .eq. 5 ) then
            write(33,1060) g(i),i
 1060       format(t5,e15.8,'   g',i4)
         endif

 30    continue

       end


      subroutine costf(idexo, expfile,rsfile, J_cost)
      include '/usr/local/inc/exodusII.inc'
      integer yvarind, dvarind, i, idexo, j, k, ntime, nvar, ierr
      integer num_dim, num_nodes, num_elem, num_elem_blk
      integer num_node_sets, num_side_sets, num_nodes_in_set
      integer time_step
      integer ids(10), idss, iout
      integer npt, npt_exp, ncol
      integer node_list(100)
      integer num_df_in_set
      integer tvarind
      real*8 redum, f
      parameter (ncol = 80)
      real*8 x(500), y(500), z(500), DMY(500), Y0(500), length(500)
      real*8 TP(500), TNODES(500)
      real*8 temp_e(500), time(500),length_e(500), res_sol(500)
      real*8 omg(100), rhoc(100), ycoord(100)
      real*8 rho1, rho2, rhomix, spvolmix, sqerr
      real*8 webspeed, J_cost
      character*(MXSTLN) coord_names(3), vname(20)
      character*(MXLNLN) titl
      character cdum
      character*24 expfile, rsfile
      iout = 55
      open(unit=55, file=rsfile, status='unknown')

c     rho1 = density of solvent (ethanol)
c     rho2 = density of polymer

      rho1 = 0.7893
      rho2 = 1.1
c
c     read exodusII database parameters
c     page 32 SAND92-2137
c
      call exgini (idexo, titl, num_dim, num_nodes, num_elem, 
     1             num_elem_blk, num_node_sets, num_side_sets, ierr)
c      write (iout, '(/"after exgini, error = ", i3)' ) ierr

      write (iout, '("database parameters:"/
     1               "title = ", a81 /
     2               "num_dim = ", i3 /
     3               "num_nodes = ", i3 /
     4               "num_elem = ", i3 /
     5               "num_elem_blk = ", i3 /
     6               "num_node_sets = ", i3 /
     7               "num_side_sets = ", i3)')
     8               titl,num_dim, num_nodes, num_elem,
     9               num_elem_blk,num_node_sets, num_side_sets

c
c     extract number or variables (nvar) stored for each node
c     page 133 SAND92-2137
c
      call EXGVP(idexo, "n", nvar, ierr)
c
c     extract variable names (vname(.)) in data base
c     page 137 SAND92-2137
c
      call EXGVAN(idexo, "n", nvar, vname, ierr)
c
c     determine index number (yvarind) of variable name "Y0"
c     determine index number (dvarind) of variable name "DMY"
c
      do 10 i=1,nvar
         if (vname(i) .eq. "Y0") then
            yvarind = i
         endif
         if (vname(i) .eq. "DMY") then
            dvarind = i
         endif
         if (vname(i) .eq. "T") then
            tvarind = i
         endif
 10   continue
c
c     extract no of time planes (ntime) in data base
c     page 41 of SAND92-2137

      call EXINQ(idexo, EXTIMS, ntime, redum, cdum, ierr)
c
c     extract time values (time(.)) in data base
c     page 144 of SAND92-2137
      
      call EXGATM(idexo, time, ierr)
c
c     read coordinates of the nodes
c     page 52 of SAND92-2137
c
      call exgcor (idexo, x, y, z, ierr)
c      write (iout, '(/"after exgcor, error = ", i3)' ) ierr

c     read the number of nodes which describes a single node set
c     page 80 of SAND92-2137
c     the node set id of 2 must correspond to that identified in
c     fastq mesh generation file
c
      id_singlenode = 1021
c
c     loop on number of times in data base
c
      do 40 k=1,ntime
c
c     read time value at time step k
c
         time_step = k
c
c     read a nodal variable "DMY" at time step k
c     page 166 of SAND92-2137
c
      call exgnv (idexo, time_step, dvarind, num_nodes, DMY,
     1            ierr)
c      write (iout, '(/"after exgnv, error = ", i3)' ) ierr

c      write (iout, '("nodal variable ",i3," values at time step ",i4)') 
c     1       dvarind, time_step

c      do 940 i = 1, num_nodes
c         write (iout, '(i4,2x,1p,e12.5)') i, DMY(i) 
c 940   continue
c
c     compute displaced y-coordinates the nodal 
c     locations corresponding to 1021
c
c     add y-displacement to original y-coordinate to get current nodal
c     coordinate
         ycoord(time_step) = y(id_singlenode) + dmy(id_singlenode)
c     
c     evaluate residual solvent mass/area (g/cm^2 using trapezoidal rule 
c     integration
c
 40   continue

       write(iout,1010)
 1010 format(5x,'TIME,s', 5x, 'y-coordinate')
       write(iout,1020) (time(k),ycoord(k),k=1,ntime)
 1020 format(t5,1p,e15.8,e15.8)

c
c     open experimental data file; contains experimental time (s) and
c     residual solvent mass/area (g/cm^2)
c
      open(unit=44, file=expfile, status='unknown')
      read (44,*) npt_exp

         do 50 i = 1, npt_exp
            read (44, *) time_e(i), deflect_e(i)
 50      continue

c     
c     Interpolate experiment results at the times corresponding to the
c     goma times. Linear interpolation is used.
c     
      sqerr_t = 0.

      do 70 i=1,ntime
c     
         do 90 j = 1,npt_exp-1

            if ((time_e(j) .lt. time(i)) .and. (time_e(j+1)
     $           .gt. time(i))) then
               f = dabs((time(i)-time_e(j))/(time_e(j+1)-time_e(j)))
               interpolate =  (f*deflect_e(j)+(1-f)*deflect_e(j+1))

               sqerr_t = sqerr_t + (ycoor(i) - interpolate)**2

               write(iout,1070) time(i),time_e(j),time_e(j+1),
     $              ycoord(i), interpolate, sqerr_t
 1070       format(6(e11.5,1x))            
            endif
 90      continue

 70   continue

      J_cost = sqerr_t
c
c     close exodusII data base
c     page 27 of SAND92-2137
c

      call EXCLOS(idexo,ierr)
      return
      end







