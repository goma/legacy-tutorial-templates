#!/bin/csh
echo "Generating land data files."
upstream_land.pl > upstream_land.dat1
downstream_land.pl > downstream_land.dat1
echo "Generating initial (coarse) mesh."
cubit -batch -nojournal -nographics initial_SS_coarse_mesh.jou >& initial_SS_coarse_mesh.cubit.out
echo "Running goma on slot_SS_step1.input"
goma -a -i slot_SS_step1.input -se slot_SS_step1.err -so slot_SS_step1.out
echo "Generating regular (refined) mesh."
cubit -batch -nojournal -nographics initial_SS_refinement_remesh.jou >& initial_SS_refinement_remesh.cubit.out
echo "Mapvar'ing"
cp slot_SS_out_1.exoII tmp.e
cp initial_refinement_remesh.g tmp.g
mapvar tmp << EOF >& mapvar.tmp.out
  def 2
  run
  exit
EOF
#
# slot.exoII is used especially for geometry information, the FEM
# file card. 
#
cp tmp.int slot.exoII
echo "Running goma on slot_SS_step2.input"
goma -a -i slot_SS_step2.input -se slot_SS_step2.err -so slot_SS_step2.out
echo "Running goma on slot_SS_step3.input"
goma -a -i slot_SS_step3.input -se slot_SS_step3.err -so slot_SS_step3.out
echo "Running goma on slot_SS_step4.input"
goma -a -i slot_SS_step4.input -se slot_SS_step4.err -so slot_SS_step4.out
echo "Running goma on slot_SS_step5.input"
goma -a -i slot_SS_step5.input -se slot_SS_step5.err -so slot_SS_step5.out
echo "Running goma on slot_SS_step6.input"
goma -a -i slot_SS_step6.input -se slot_SS_step6.err -so slot_SS_step6.out
#
# Now we remesh to get the starting mesh for continuation/hunting
# runs.  The problem with the current mesh at this point is that it
# has large displacements in it.  It would be nice to start from a
# mesh with (nearly) zero displacements, n'est ce pas?
#
echo "Generating starting mesh for continuation/hunting runs."
cp slot_SS_out_6.exoII remesh-in.exoII
cubit -batch -nojournal -nographics remesh.jou >& remesh.cubit.out 
echo "Mapvar'ing"
cp slot_SS_out_6.exoII remap.e
mapvar -a remap << EOF >& mapvar.remap.out
  def 2
  run
  exit
EOF
cp remap.int slot.exoII
echo "Running goma on slot_SS_final.input"
goma -a -i slot_SS_final.input -se slot_SS_final.err -so slot_SS_final.out
