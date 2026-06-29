# Makefile for goma with user-defined routines
#
#            ARCH = aix4
#            ARCH = hpux9
#            ARCH = irix6
#            ARCH = sun4

             ARCH = sun5
#          INSTALL = /usr/local/bin/install
#	INSTFLAGS = -g goma -m 0755
               CC = $(PURE) cc

##All lines beginning with #CRMPC are needed for company distributions
#CRMPC INSTALL_DIR = /home/dalabre/Distribution_sun 
          INSTALL_DIR = /home/dalabre/Distribution_sun

              TOP = $(HOME)
               LD = ld
              LEX = lex
            SHELL = /bin/sh
             MAKE = make

#       MAKEFLAGS = b	


          APREPRO = aprepro
         EXO1EXO2 = ex1ex2v2
            FASTQ = fastq
            GJOIN = gjoin
            GEN3D = gen3d
           GREPOS = grepos
            GROPE = grope
               RM = rm -f
            LD_FLAGS = 
#sgi         LD_FLAGS =	-o32
         CPPFLAGS = 
               AR = ar
          ARFLAGS = rv
           RANLIB = true

#            PURE = purify

#                   -DDUMP_CMSR_MATRIX -DPEANUT_BUTTER

##All lines beginning with #CRMPC are needed for company distributions

      TRILINOS_DIR = /home/srsubia/trilinos
#       TRILINOS_DIR = 

#
###################################################################
#
# Hey! You shouldn't have to "-Dsolaris" or "-Daix" anymore!
# But you do have to do "-Dhpux" and "-Dlinux" etc. Probably not!
# 
# USE_CHEMKIN: If you want to use chemkin, you need to define this
#              compiler definition during the compile.
#
#
#          DEFINES = -DOSF1
#          DEFINES = -Dsun4
#          DEFINES = -Dhpux
#          DEFINES = -Dsgi
#
#           DEFINES = -DRRLOBER
	   DEFINES = -DAZTEC_2 -DMNROT=30 -DHAVE_FRONT #-DTRILINOS -DPARALLEL
#chm			 -DUSE_CHEMKIN -DSENKIN_OUTPUT -DDEBUG_HKM

          EXODUSII_INC = -I/usr/local/inc
#AZ2.0    EXODUSII_INC = -I/usr/local/inc
#CRMPC     EXODUSII_INC = -I$(INSTALL_DIR)/SEAMS/inc
#    EXODUSII_INC = -I$(INSTALL_DIR)/SEAMS/inc -I/usr/local/include

###########################################################################
#
#       MPI SECTION
#
# Should work without any knowledge of MPI...
#
    MPI_TOP = /usr/local/mpich-1.1.2
    MPI_INC = -I$(MPI_TOP)/include -I$(MPI_TOP)/build/solaris/ch_shmem/include -I$(MPI_TOP)/mpe
#    MPI_LIB = -L$(MPI_TOP)/build/solaris/ch_shmem/lib -lmpe -lmpich -lpmpich -lthread -lsocket
#   MPI_LIB = -L$(MPI_TOP)/build/solaris/ch_p4 -lmpe -lmpi -lpmpi -lthread -lsocket -lnsl
############################################################################
############################################################################
#
#
# GOMA and SPARSE take include files from current working directory...
#
         GOMA_INC = -I$(TOP)/goma/include/goma

       SPARSE_INC =

#az1.1      AZTEC_INC = -I/usr/local/Aztec-1.1/include
#CRMPC  AZTEC_INC = -I$(INSTALL_DIR)/Aztec-1.1/include
#   AZTEC_INC = -I/usr/local/Aztec-2.0/include
#       AZTEC_INC = -I$(INSTALL_DIR)/Aztec-1.1/include
       AZTEC_INC = -I/usr/local/Aztec-2.0/include
#      AZTEC_INC = -I$(TRILINOS_DIR)/src/aztec

        _INC = -I.

        INCLUDES = $(_INC) $(GOMA_INC) $(SPARSE_INC) \
                   $(AZTEC_INC) $(MPI_INC) $(EXODUSII_INC) $(NETCDF_INC) \
                   $(CHEMKIN_INC)

# I would recommend not ever compiling with -fast, it can cause core dumps
# on otherwise working code. RRL 8/25/98
#          CCFLAGS =  -xO3
#          CCFLAGS = -fast -xO3
          CCFLAGS = -xO3
#         CCFLAGS = -xO3 
#gccsunoptCCFLAGS = -msupersparc -O3
#sgi      CCFLAGS = -O -OPT:Olimit=3175
#linux    CCFLAGS = -ansi -O
#hp       CCFLAGS = -Ae +O1
#OSF1     CCFLAGS = -O3 -migrate -ansi_alias -N32
#ibm      CCFLAGS = -O3 -qstrict
#          CCFLAGS = -xO3
# -f nonstd makes NaNs/etc. crash.  (SUN option)
$         CCFLAGS = -g -fnonstd
#profiling          CCFLAGS = -g -pg
#          FFLAGS = -g

           CFLAGS = $(CCFLAGS) $(DEFINES) $(INCLUDES)

#          SEACAS = /usr/local/eng_sci/struct
#          SEACAS = /usr/local

#            _LIB = -L$(HOME)/.$(ARCH)/lib -L/usr/local/lib
#            _LIB = -L$(HOME)/.$(ARCH)/lib
             _LIB = -L$(INSTALL_DIR)/SEAMS/lib

     EXODUSII_LIB = -lexoIIv2c
#CRMPC all        EXODUSII_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lexoIIv2c
#     EXODUSII_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lexoIIv2c
      EXODUSII_LIB =   /usr/local/lib/libexoIIv2c.a 



       NETCDF_LIB = -lnetcdf
#CRMPC all        NETCDF_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lnetcdf
#      NETCDF_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lnetcdf
#AZ2.0       NETCDF_LIB = /usr/local/lib/libnetcdf.a


       SPARSE_LIB = -lsparse
#CRMPC all    SPARSE_LIB = -L$(INSTALL_DIR)/sparse  -lsparse
#      SPARSE_LIB = -L$(INSTALL_DIR)/sparse  -lsparse


      FORTRAN_LIB = -L/opt/SUNWspro/SC4.2/lib  -lM77 -lF77 -lsunmath
#sun    FORTRAN_LIB = -L/opt/SUNWspro/SC4.2/lib  -lM77 -lF77 -lsunmath
#sgi     FORTRAN_LIB = -lftn
#hp     FORTRAN_LIB = -lf
#linuxFORTRAN_LIB = -lc -lgcc /usr/lib/libf2c.a 
#ibm    FORTRAN_LIB = -lxlf90 -lxlf -lm
#     FORTRAN_LIB = -L/opt/SUNWspro/SC3.0.1/lib \
#                   -lM77 -lF77 -lsunmath -lm -lrpcsvc -lnsl


#       AZTEC_LIB = -L/usr/local/Aztec-1.1/lib -laztec
#        AZTEC_LIB = -laztec
#mpi    AZTEC_LIB = -L/usr/local/lib -laztec-mpi
#       AZTEC_LIB = -L/usr/local/Aztec-1.1/lib -laztec_mpi
#       AZTEC_LIB = -L$(TRILINOS_DIR)/lib-mpi -laztec \
#                   -lifpack -lC -llapack -ly12m -lmachdep -lm
#CRMPC sgi        AZTEC_LIB = -L$(INSTALL_DIR)/aztec  -laztec_o32
#CRMPC hp/sun     AZTEC_LIB = -L$(INSTALL_DIR)/aztec  -laztec
#       AZTEC_LIB = -L$(INSTALL_DIR)/Aztec-1.1/lib  -laztec
        AZTEC_LIB = -L/usr/local/Aztec-2.0/lib  -laztec
#CRMPC all     AZTEC_LIB = -L$(INSTALL_DIR)/Aztec-1.1/lib  -laztec
#AZ2.0	AZTEC_LIB = -L/usr/local/Aztec-2.0/lib  -laztec
#       AZTEC_LIB = -L$(TRILINOS_DIR)/lib -laztec \
#                   -lifpack -lC -llapack -ly12m -lmachdep -lm

       LAPACK_LIB = 
         Y12M_LIB = 
      LINPACK_LIB = 

         BLAS_LIB = -lblas
#        BLAS_LIB = -L$(TRILINOS_DIR)/lib -lblas
#        BLAS_LIB = -L$(TRILINOS_DIR)/lib-mpi -lblas


      HARWELL_LIB =
#     HARWELL_LIB = -L/home/pasacki/.sun5/lib -lma28
#     HARWELL_LIB = -L/usr/local/lib -lharwell

      UMFPACK_LIB = -L$(INSTALL_DIR)/umfpack/lib  -lfd  -lumfpack

        FRONT_TOP = /home/prschun/fem/frontal/benner
     FRONT_LIBDIR = -L$(FRONT_TOP)/snl_mpfront -L$(FRONT_TOP)/snl_parlib
        FRONT_LIB = -l_snl_mpfront_sun5.5 -l_snl_parlib_sun5.5


          SYS_LIB = -lm -lrpcsvc -lnsl
#sun      SYS_LIB = -lm -lrpcsvc -lnsl
#sgi/hp/linux   SYS_LIB = -lm
#OSF1     SYS_LIB = -lm -lrpcsvc -lots -lots2
#         SYS_LIB =

             LIBS = $(FRONT_LIBDIR) $(FRONT_LIB) \
	            $(EXODUSII_LIB) \
		    $(NETCDF_LIB) \
                    $(SPARSE_LIB) \
		    $(LAPACK_LIB) \
		    $(Y12M_LIB) \
		    $(LINPACK_LIB) \
		    $(AZTEC_LIB) \
	            $(HARWELL_LIB) \
	            $(UMFPACK_LIB) \
		    $(BLAS_LIB)
         END_LIBS = \
		    $(MPI_LIB) \
                    $(FORTRAN_LIB) \
                    $(SYS_LIB)

# old stuff down here ...
#
# Solaris 2.3 ...
#LIBS	=	-L/usr/local/lib -lsparse -lharwell -lexoIIv2c -lnetcdf \
#		/opt/SUNWspro/SC3.0.1/lib/libM77.a -lF77 -lsunmath \
#		-lm -lrpcsvc -lnsl 

# UNICOS 7.0.4 (sacy002)
#LIBS	=	-lm -L/usr/community/Access/lib -lnetcdf -lexoIIc \
#		-L/u/pasacki/lib -lsparse		

# IBM AIX 3.2 (spnode0?)
#LIBS	=	-L/usr/local/lib -lsparse -lharwell -lexoIIv2c -lnetcdf \
#		-lxlf90 -lxlf -lm -bI:/usr/lpp/xlf/lib/lowsys.exp

#
# The binaries and libraries will be difft for each platform, but the
# include files will be the same.
#
           LIBDIR = $(TOP)/goma/lib

           BINDIR = $(TOP)/goma/bin


            G_LIB = libgoma.a	

            U_LIB = libgomau.a

           TARGET = goma

#
# List only the ones you need to change!
#

U_SRC=  user_bc.c user_post.c user_mp.c user_mp_gen.c user_print.c user_ac.c

U_OBJ=  user_bc.o user_post.o user_mp.o user_mp_gen.o user_print.o user_ac.o

U_INC=	

#____________ You should not normally need to modify below this line___________

#
# Make a goma executable in this directory from the installed library of
# core routines and from any updates to the user routines that are in
# this directory.
#

all: $(TARGET)

$(TARGET): $(U_LIB)
	$(CC) -o $@ $(CCOPTIONS) \
		-L$(LIBDIR) -lgoma \
		libgomau.a \
		$(LIBS) $(END_LIBS) $(LD_FLAGS)

$(U_LIB): $(U_OBJ)
	@if [ ! -f $(U_LIB) ]; then\
		cp $(LIBDIR)/$(U_LIB) .;\
	fi;\
	$(AR) $(ARFLAGS) $@ $(U_OBJ) ;\
	$(RANLIB) $@ 

clean:
	-rm -f *.o *~ *.BAK

realclean:
	-rm -f *.o *~ *.BAK goma libgoma.a libgomau.a

tags:
	etags $(SRCS) $(INCS)

depend:
	makedepend -- $(INCLUDES) $(CFLAGS) -- $(SRCS)

.c.o:
	$(CC) -c $(CFLAGS) $(CPPFLAGS) $<

.fas.exoII:
	$(RM) $@
	$(FASTQ) -aprepro -mesh=$*.gen $*.fas
	$(EXO1EXO2) $*.gen $*.exoII
	$(RM) $*.gen

.SUFFIXES: .exoII .gen .fas

# DO NOT DELETE THIS LINE -- make depend depends on it.

