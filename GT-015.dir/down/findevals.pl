#!/usr/local/bin/perl

$do_goma = 1;
# I've disabled this for the time being.  I will re-compare
# vs. linearstab at a later date.  It just takes way too long to run
# linearstab on the systems from the 10,000-unknown linearstab.
#
$do_linearstab = 0;

sub get_time_slices($)
  {
    my ($fname) = @_;
    
    open(PIPE_OUT, "ncdump $fname |") || die "Could not pipe from ncdump\n"; 
    $num_slices = -1;
    while(<PIPE_OUT>)
      {
	if (/.*\((\d+) currently\)/)
	  {
	    $num_slices = $1;
	    last;
	  }
      }
    $num_slices > -1 || die "Bad exodusII file: $fname\n";

#    print "Found $num_slices slices\n";

    @slice_times = ();
    while($l = <PIPE_OUT>)
      {
	if ($l =~ /time_whole =/) # start pulling off times here.
	  {
	    while($l !~ /;/)	# until we hit the last line...
	      {
		$l =~ s/,[^\d-\.]+$//; # remove last , if it is there.
		push @slice_times, (split /,/, $l); # divvy up the times.
		$l = <PIPE_OUT>;
	      }
	    push @slice_times, (split /,/, $l);	# divvy up the last line
	    map { s/[^\d\.-]//g; } @slice_times; # remove crap.
	    last;		# all done
	  }
      }
    scalar(@slice_times) > 0 || die "Bad time slices: $fname\n";

#    Print "slices are '@slice_times'\n";

    close PIPE_OUT;
    return ($num_slices, @slice_times);
  }

sub get_start_vals()
  {
    open(F,"start_vals.out") || die "Could not find start_vals.out.\n";
    @start_val_list = split /[\n ]/, <F>;
    close(F);
    print "\@start_val_list = @start_val_list\n";
    return (scalar(@start_val_list), @start_val_list);
  }

#
# Regular execution begins here.
#
if(!$ARGV[0] || $ARGV[1])
  {
    print "\nUsage: findevals.pl basename\n\n";
    exit -1;
  }

$problem_name = $ARGV[0];

($num_start_vals, @start_val_list) = get_start_vals;
print "Found $num_start_vals separate mesh output file(s).\n";
for($mesh_number = 0; $mesh_number < $num_start_vals; $mesh_number++)
  {
    $start_val = $start_val_list[$mesh_number];
    $cont_fname = "$problem_name-cont-out-$start_val.exoII";
    print "Reading from $cont_fname.\n";
    ($num_slices, @slice_times) = get_time_slices $cont_fname;
    print "Found $num_slices base mesh(es).\n";
    for($i = 1; $i <= $num_slices; $i++)
      {
	$ts = $slice_times[$i-1];
	if($do_goma)
	  {
	    if(! -e "$problem_name-stab-$ts.out")
	      {
		print "Could not open $problem_name-stab-$ts.out, skipping Goma result.\n";
	      }
	    else
	      {
		open(F, "$problem_name-stab-$ts.out") || die "Could not open $problem_name-stab-$ts.out for reading.\n";
		@lines = <F>;
		close F;
		while($l = shift @lines)
		  {
# 		    if($l =~ /Leading Eigenvalue/)
# 		      {
# 			$l =~ s/[^=]*=\s*([-]?[\d\.e]+[\+-][\d]+).*/$1/s;
# 			$eval = $l;
# 			print "Local step $i, parameter $ts, Goma says the leading evalue is $eval\n";
# 			last;
# 		      }
		    if($l =~ /RES$/)
		      {
 			$l = shift @lines;
 			$l =~ s/^\s*([\+-]?[\d\.e\+-]+).*/$1/;
 			print "Local step $i, parameter $ts, Goma says the leading evalue is $l";
 			if($i == 1)
 			  {
 			    $eval_shift = $l/2.0;
 			  }
 		      }
		  }
	      }
	  }
	
	if($do_linearstab)
	  {
	    if(! -e "jac-$ts.csc")
	      {
		print "Could not find jac-$ts.csc.\n";
		next;
	      }
	    
	    # $lstab_cmd = "linearstab -fj1 jac-$ts.csc -fb1 mass-$ts.csc -b > lstab-$ts.out";
	    # $lstab_cmd = "linearstab -fj1 jac-$ts.csc -fb1 mass-$ts.csc -a30 -e10 -s-40.0 -t1.0e-16 -b > lstab-$ts.out";
	    # $lstab_cmd = "linearstab -fj1 jac-$ts.csc -fb1 mass-$ts.csc -a30 -e10 -t1.0e-16 -b -s-1.0 > lstab-$ts.out";
	    $lstab_cmd = "linearstab -fj1 jac-$ts.csc -fb1 mass-$ts.csc -a30 -e10 -t1.0e-16 -b -s$eval_shift > lstab-$ts.out";
	    if(! -e "lstab-$ts.out")
	      {
		print "Running: $lstab_cmd\n";
		system $lstab_cmd;
	      }
	    open(F, "lstab-$ts.out") || die "Could not open lstab-$ts.out for reading.\n";
	    @lines = <F>;
	    close F;
	    while($l = shift @lines)
	      {
		if($l =~ s/Row\s+1:\s+([\d\.D+-]+)\s+([\d\.D+-]+)\s+//)
		  {
		    print "Step $i, parameter $ts, linearstab says $1 + $2i\n";
		    ($eval_shift = $1) =~ s/D/e/;
		    $eval_shift /= 2.0;
		    last;
		  }
	      }
	    
	  }
      }
  }
