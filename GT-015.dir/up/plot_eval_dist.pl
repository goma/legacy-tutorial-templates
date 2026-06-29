#!/usr/local/bin/perl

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

#    print "slices are '@slice_times'\n";

    close PIPE_OUT;
    return ($num_slices, @slice_times);
  }

sub get_start_vals()
  {
    open(F,"start_vals.out") || die "Could not find start_vals.out.\n";
    @start_val_list = split /[\n ]/, <F>;
    close(F);
#    print "\@start_val_list = @start_val_list\n";
    return (scalar(@start_val_list), @start_val_list);
  }

#
# Regular execution begins here.
#
if(!$ARGV[0] || $ARGV[1])
  {
    print "\nUsage: plot_eval_dist.pl basename\n\n";
    exit -1;
  }

$problem_name = $ARGV[0];

($num_start_vals, @start_val_list) = get_start_vals;
$output_number = 0;
#print "Found $num_start_vals separate mesh output file(s).\n";
for($mesh_number = 0; $mesh_number < $num_start_vals; $mesh_number++)
  {
    $start_val = $start_val_list[$mesh_number];
    $cont_fname = "$problem_name-cont-out-$start_val.exoII";
    print "Reading from $cont_fname.\n";
    ($num_slices, @slice_times) = get_time_slices $cont_fname;
    print "Found $num_slices slice(s).\n";
    for($i = 1; $i <= $num_slices; $i++)
      {
	$ts = $slice_times[$i-1];
	if(! -e "$problem_name-stab-$ts.out")
	  {
	    print "Could not open $problem_name-stab-$ts.out, skipping Goma result.\n";
	  }
	else
	  {
	    $fname = sprintf("evalue_dist_%03d.plt",$output_number);
	    open(F_OUT, ">$fname") || die "Could not open $fname for writing.\n";
	    $num_eigenvalues = 0;
	    open(F, "$problem_name-stab-$ts.out") || die "Could not open $problem_name-stab-$ts.out for reading.\n";
	    @lines = <F>;
	    close F;
	    while($l = shift @lines)
	      {
		if($l =~ /converged eigenvalues/)
		  {
		    ($num_eigenvalues = $l ) =~ s/Found ([\d]+) .*/$1/s;
#		    print "There are $num_eigenvalues eigenvalues at slice $i.\n";
		    last;
		  }
	      }
	    next if !$num_eigenvalues;
	    while($l = shift @lines)
	      {
		if($l =~ /RES$/)
		  {
		    for($j = 0; $j < $num_eigenvalues; $j++)
		      {
			$l = shift @lines;
			$l =~ s/^\s*([\+-]?[\d\.e\+-]+) ([\+-]?[\d\.e\+-]+).*/$1 $2/s;
#			print "Local step $i, parameter $ts, Goma says the leading evalue is $l";
			if(!$l)
			  {
#			    print F_OUT "0 0\n";
			  }
			else
			  {
			    print F_OUT "$l\n";
			  }
		      }
		  }
	      }
	    close F_OUT;
	    $output_number++;
	  }
      }
  }
