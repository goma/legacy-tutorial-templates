# Makefile for goma with user-defined routines
#
#            ARCH = aix4
#            ARCH = hpux9
#            ARCH = irix6
#            ARCH = sun4

             ARCH = sun5
#            PURE = purify -cache-dir="/tmp"
#             PURE = purify
#              PURE =

#          INSTALL = /usr/local/bin/install
#	INSTFLAGS = -g goma -m 0755
               CC = $(PURE) cc

##All lines beginning with #CRMPC are needed for company distributions
#CRMPC INSTALL_DIR = /scr2/prschun 
          INSTALL_DIR = /home/dalabre/Distribution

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


#                   -DDUMP_CMSR_MATRIX -DPEANUT_BUTTER

#
# Installed base of goma include files
#
	   INCDIR = $(TOP)/include/goma
         INCLUDES = -I/usr/local/Aztec-1.1/include -I/usr/local/inc -I$(INCDIR)

#CRMPC   INCLUDES = -I. -I$(INSTALL_DIR)/SEAMS/inc -I$(INSTALL_DIR)/aztec -I/usr/local/inc -I$(INCDIR)



          CCFLAGS = 
#sgi          CCFLAGS = -o32

           CFLAGS = $(CCFLAGS) $(DEFINES) $(INCLUDES)

#          SEACAS = /usr/local/eng_sci/struct
           SEACAS = /usr/local

             _LIB = -L$(HOME)/.$(ARCH)/lib -L/usr/local/lib

     EXODUSII_LIB = -lexoIIv2c
#CRMPC_sgi           EXODUSII_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lexoIIv2c_o32
#CRMPC_hp or sun     EXODUSII_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lexoIIv2c

       NETCDF_LIB = -lnetcdf
#CRMPC_sgi            NETCDF_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lnetcdf_o32
#CRMPC_hp or sun      NETCDF_LIB = -L$(INSTALL_DIR)/SEAMS/lib  -lnetcdf

       SPARSE_LIB = -lsparse
#CRMPC_sgi       SPARSE_LIB = -L$(INSTALL_DIR)/sparse  -lsparse_o32
#CRMPC_hp or sun SPARSE_LIB = -L$(INSTALL_DIR)/sparse  -lsparse

      FORTRAN_LIB = -lM77 -lF77 -lsunmath

      UMFPACK_LIB =  -L$(INSTALL_DIR)/umfpack/lib -lfd -lumfpack

#ibm  FORTRAN_LIB = -lxlf90 -lxlf -lm
#sgi      FORTRAN_LIB = -lftn
#hp       FORTRAN_LIB = -lf
#dbgFORTRAN_LIB = -lxlf90 -lxlf -lm -bnoquiet

        AZTEC_LIB = /usr/local/Aztec-1.1/lib/libaztec.a

       LAPACK_LIB = 

         Y12M_LIB = 

      LINPACK_LIB = 

         BLAS_LIB = -lblas

          MPI_LIB =

      HARWELL_LIB =

#     HARWELL_LIB = -L/usr/local/lib -lharwell
#     FORTRAN_LIB = -L/opt/SUNWspro/SC3.0.1/lib \
#                   -lM77 -lF77 -lsunmath -lm -lrpcsvc -lnsl

          SYS_LIB = -lm -lrpcsvc -lnsl
#sgi      SYS_LIB = -lm
#ibm          SYS_LIB =


             LIBS = $(AZTEC_LIB) \
		    $(EXODUSII_LIB) \
		    $(NETCDF_LIB) \
                    $(SPARSE_LIB) \
		    $(LAPACK_LIB) \
		    $(Y12M_LIB) \
		    $(LINPACK_LIB) \
		    $(MPI_LIB) \
	            $(HARWELL_LIB) \
	            $(UMFPACK_LIB) \
		    $(BLAS_LIB) \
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
           LIBDIR = $(TOP)/.$(ARCH)/lib

           BINDIR = $(TOP)/.$(ARCH)/bin


            G_LIB = libgoma.a	

            U_LIB = libgomau.a

           TARGET = goma

#
# List only the ones you need to change!
#

U_SRC=  user_bc.c user_post.c user_mp.c user_mp_gen.c usr_print.c

U_OBJ=  user_bc.o user_post.o user_mp.o user_mp_gen.o usr_print.o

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
		$(LIBS) $(LD_FLAGS)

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

