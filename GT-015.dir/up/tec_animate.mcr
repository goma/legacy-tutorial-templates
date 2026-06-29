#!MC 750
#################################################
#################################################
## Set parameters for the file names and processor labels
$!VARSET |FS|=0
$!VARSET |FE|=178
$!VARSET |DATAFILEPREFIX| = "evalue_dist_"
$!VARSET |LAYOUTNAMEPREFIX| = "evalue_dist"
$!VARSET |EXPORTNAMEPREFIX| = "evalue_dist"
$!VARSET |GRSWITCH|=1
$!VARSET |GRAPHICEXT|="xwd"
#################################################
#################################################
$!OpenLayout "./|LAYOUTNAMEPREFIX|.lay"
#
$!RUNMACROFUNCTION "INITGRAPHIC" (|GRSWITCH|,|EXPORTNAMEPREFIX|,|GRAPHICEXT|)
#
$!VARSET |FT|=|FE|
$!VARSET |FT|-=|FS|
$!VARSET |FT|+=1
$!VARSET |FL|=|FS|
$!LOOP |FT|
$!LOOP 1
$!IF |FL| < 10
$!VARSET |FILENU| = "00|FL|"
$!CONTINUE
$!ENDIF
$!IF |FL| < 100
$!VARSET |FILENU| = "0|FL|"
$!CONTINUE
$!ENDIF
$!IF |FL| < 1000
$!VARSET |FILENU| = "|FL|"
$!CONTINUE
$!ENDIF
$!ENDLOOP
#
$!RUNMACROFUNCTION "MKANIM" (|DATAFILEPREFIX|,|FILENU|,|GRSWITCH|,|EXPORTNAMEPREFIX|,|GRAPHICEXT|)
#
$!VARSET |FL|+=1
$!ENDLOOP
#
$!QUIT
#################################################
#################################################
$!MACROFUNCTION
  NAME = "initgraphic"
#
$!IF |GRSWITCH| > 0
$!EXPORTSETUP
  EXPORTFORMAT = XWINDOWS
  PALETTE = Color
$!ENDIF
$!IF |GRSWITCH| < 1
$!EXPORTSETUP
  EXPORTFORMAT = RASTERMETAFILE
  EXPORTFNAME = "|EXPORTNAMEPREFIX|.rm"
  BITDUMPREGION = ALLFRAMES
$!ENDIF
#
$!ENDMACROFUNCTION
###################################################
###################################################
$!MACROFUNCTION
  NAME = "mkanim"
$!READDATASET  "|DATAFILEPREFIX||FILENU|.plt"
  RESETSTYLE = NO
  READDATAOPTION = REPLACE
##$!REDRAWALL
$!RUNMACROFUNCTION "mkgraphic" (|GRSWITCH|,|FILENU|,|EXPORTNAMEPREFIX|)
$!ENDMACROFUNCTION
###################################################
###################################################
$!MACROFUNCTION
  NAME = "mkgraphic"
#
$!IF |GRSWITCH| > 0
$!EXPORTSETUP
  EXPORTFNAME = "|EXPORTNAMEPREFIX|.0|FILENU|.|GRAPHICEXT|"
$!EXPORT
$!ENDIF
$!IF |GRSWITCH| < 1
$!EXPORT
  APPEND = YES
$!ENDIF
#
$!ENDMACROFUNCTION
#################################################
#################################################

