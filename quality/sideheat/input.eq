{include(Defs_noscale)}
# Note: hash marks are comment characters. Everything following a hash mark
# will be ignored. Lines beginning with a hash mark will be deleted.
#
$ GOMA input file

FEM Problem Specifications
--- ------- --------------

FEM file                         = sidesharp.exoII
Output EXODUS II file            = out.exoII
GUESS file                       = guess.d
SOLN file                        =
Write intermediate results	 = no
Initial Guess                    = zero

General Specifications
------- --------------
Number of processors = 1
Output level = 1
Debug = 0
#Number of Jacobian File Dumps = 1

Time Integration Specifications
---- ----------- --------------
Time integration                 = transient
delta_t                          = 1.e-4
Maximum number of time steps     = 80
Maximum time                     = 1800.0
Minimum time step                = 1.0E-8
Maximum time step                = 50.0
Time step parameter              = 0.5
Time step error                  = -0.5 1 1 1 0 1 0
Printing Frequency               = 1 0.2
Initial Time                      = 0.0
Initialize = TEMPERATURE 0 {T_DA}
Initialize = VELOCITY1 0 0.
Initialize = VELOCITY2 0 0.
Jacobian quality weight          = 1.0
Volume change quality weight     = 1.0
Angle quality weight             = 1.0
Triangle quality weight          = 1.0
Element quality tolerance        = 0.3

Solver Specifications
------ --------------
Solution Algorithm               = umf
Matrix reorder                   = rcm
Size of Krylov subspace          = 150 
Matrix drop tolerance = 0.0
Matrix ILUT fill factor          = 1.0
Maximum Linear Solve Iterations  =  10  
Orthogonalization                = classical
Number of Newton Iterations      = 10
Newton correction factor         = 1
Normalized Residual Tolerance    = 1e-6
Residual Ratio Tolerance         = 1e-2
Pressure Stabilization           = no
Pressure Stabilization Scaling   = .1

Boundary Condition Specifications
-------- --------- --------------
Number of BC			 = -1
#
BC = DY NS 2 0.
BC = DY NS 4 0.
BC = DX NS 3 0.
BC = DY NS 3 0.
BC = KINEMATIC SS 10 0.0 
BC = CAPILLARY SS 10 0. 0. 0.0 
BC = QSIDE SS 10 {qtop}
BC = T NS 3 {T_DA}
BC = V NS 3 0.
BC = U NS 3 0.
BC = V NS 4 0.
BC = V NS 2 0.
END OF BC

----
Problem Description
---
Number of Materials = 1
MAT = generic 1
  	Coordinate System = CARTESIAN
  	Element Mapping   = isoparametric
  	Mesh Motion = ARBITRARY
        Number of bulk species = 3
	Number of EQ	 = -1
	EQ = momentum1   Q2 U1 Q2   0 1 1 1 1 0 
	EQ = momentum2   Q2 U2 Q2   0 1 1 1 1 0
	EQ = continuity  Q1 P  Q1   1         0
	EQ = mesh1       Q2 D1 Q2   0 0 0 1 0 0 
	EQ = mesh2       Q2 D2 Q2   0 0 0 1 0 0 
        EQ = energy      Q1 T  Q1  1.   1.   1.   1.   0.  0. 
        END OF EQ
        EQ = species_bulk Q1 Y Q1   1.   1.   1.   1    1.  1.
	
Post Processing Specifications
---- ---------- --------------
Streamwise normal stress	= no
Second Invarient of Strain	= no
Mesh Dilatation			= no
Navier Stokes Residuals		= no
Moving Mesh Residuals		= no
Mass Diffusion Vectors		= no
Mass Fluxlines			= yes
Energy Conduction Vectors	= no
Energy Fluxlines		= no
Time Derivatives		= no
Mesh Stress Tensor		= no
Viscosity                       = yes
Density                         = yes
Stream Function                 = yes
