# brk -- rb input file
#
# Rayleigh-Benard convection without PSPG - one block

 1        # element block ID
 3        # number of basic eqnvar
 0 2 1 1  # momentum equation
 3 1 1 1  # energy equation
 9 1 1 1  # pressure

#
# eqnvar interaction specification
#
#    U    T    P
     1    1    1   #   momentum equation
     1    1    0   #     energy equation
     1    0    0   # continuity equation

 9   # number of nodes per element
 0 3 9
 0 3 9
 0 3 9
 0 3 9
 0 3
 0 3
 0 3
 0 3
 0 3
#
