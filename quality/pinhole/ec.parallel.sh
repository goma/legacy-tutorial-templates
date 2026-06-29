#!/bin/sh   
#  Ken S. Chen, Org. 9114, 7/2000; 
#  Automatic Unix script for modeling copper sulfidation using GOMA.  
#  Parallel version - for GT-025.0

set -x

# startup with a virgin mesh and a startup input file 

    cp input.startup input
    cubit -batch -nographics ec.cubit 

# domain decomposition

    brk -n 8 brk_yd.in ec.exoII
 
# run goma (the goma executable resides in this working directory) 

    mpirun -np 8  goma

# reconstruct the solution file

    fix -n 8 ec.out

# save the relevant files before entering the loop for remeshing operation and goma run

    cp ec.exoII ec.exoII.t0
    cp ec.out.exoII ec.out.exoII.t0
    cp input input.t0

# remesh with the latest deformed geometry that is available 
#  in ec.out.exoII (read in by ec-remesh.cubit); the
#   new mesh file is called ec-new.exoII

i=1
max=3

while [ $i -lt $max ]
do

    cubit -batch -nographics ec-remesh.cubit 

# copy the new mesh file to ec.g to the soln file to ec.e

    cp ec-new.exoII ec.g
    cp ec.out.exoII ec.e

# use mapvar to combine the new mesh and the soln file to create
# a super file, ec.exoII, which contains info on mesh and soln

    mapvar ec < mapvar_input
    cp ec.int ec.exoII

# use grope to extract tmax - time reached in the latest GOMA run

    grope ec.out.exoII < grope.input
    tail -1 grope.o > ec.tmax0
    time0=`cut -f2 -d ')' ec.tmax0`
   
# edit the input.template file to specify the initial time in input

    sed -e "s/tinit/$time0/" input.template > input.tmp

# edit the input.template file to specify the initial time step in input

    grope ec.out.exoII < grope.input
    times=`tail -2 grope.o | cut -f2 -d ')'`
    dt=`echo $times | awk '{print $2/4 - $1/4}'`
   
    sed -e "s/dt/$dt/" input.tmp > input

# domain decomposition

    brk -n 8 brk_yd.in ec.exoII
 
# run goma in mp mode (the mp goma executable resides in this working directory) 

    mpirun -np 8  goma

# reconstruct the solution file

    fix -n 8 ec.out

# save the relevant files from the last re-meshing operation and GOMA run

    cp ec.exoII ec.exoII.t$i
    cp ec.out.exoII ec.out.exoII.t$i
    cp input input.t$i

    i=`expr $i + 1`

done

