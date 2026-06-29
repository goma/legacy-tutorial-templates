#!/usr/local/bin/perl -w

# ARC (Amazingly Robust Continuation) v 1.0
#
# Author: Matt Hopkins
#         Multiphase Transport Processes, Org. 9114
#         Sandia National Labs
#
# Last Update: May 11 (cosmetic)
#

print '='x79, "\n";
print "  Welcome to A.R.C.\n";
print '='x79, "\n";
 
# The @params list hold the keyword names for initial values.  The
# same name, with a _END at the end is used for the ending values.
# The @start_vals and @end_vals lists hold those values.  $eval_shift
# is the first shift to use.  $eval_base is the default shift to use,
# in case the last eigenvalue was too negative.
# $max_steps_per_segment is the maximum number of steps to take before
# a forced remesh.

# Parameter settings for a slot coater continuation run.
@params =     ("VACUUM_VAL");
@start_vals = (      -11444);
@end_vals =   (      -20000);
$eval_shift = -400.0;
$eval_base = -100.0;
$max_steps_per_segment = 20;

# Parameter settings for a slot coater hunting run.
# @params =     ("VACUUM_VAL", "WEBSPEED_VAL");
# @start_vals = (      -11444,           50.0);
# @end_vals =   (      -10664,           60.0);
# $eval_shift = -400.0;
# $eval_base = -100.0;
# $max_steps_per_segment = 20;

# Parameter settings for the Rayleigh-Benard run.
# @params =     ("TEMP_VAL");
# @start_vals = (     500.0);
# @end_vals =   (    2000.0);
# $eval_shift = -10.0;
# $eval_base = -1.0;
# $max_steps_per_segment = 1000;

# Parameter values for the lid-driven-cavity run.
# @params =     ("SPEED_VAL");
# @start_vals = (        1.0);
# @end_vals =   (    10000.0);
# $eval_shift = -50.0;
# $eval_base = -20.0;
# $max_steps_per_segment = 1000;

# If this is on, then the code will skip the continuation run itself,
# create all the information it needs to do LSA (hopefully...), and
# jump to that point.
#
$EVALS_ONLY = 1;

# If this is on, then the code will skip the LSA runs.  If you want a
# run to find the solution, but not perform any stabiltiy analysis,
# set this to non-zero.
#
$CONTINUATION_ONLY = 0;

# Usage: my_system cmd_str
#
# Description: Runs cmd_str in the default shell.  Catches the return
#   code and tries to determine what went wrong (if anyting).  Return
#   value: none b/c it dies here if it is a bad result.
sub my_system($)
  {
    my ($sys_cmd) = @_;
    
    print "Running: $sys_cmd\n";
    $rc = 0xffff & system($sys_cmd);
    if(!$rc)
      {
	return;
      }
    elsif($rc == 0xff00)
      {
	print "Command failed: $sys_cmd: $!\n";
	exit -1;
      }
    else
      {
	print "Quitting on: $sys_cmd\n";
	exit -1;
      }
  }

# Usage: find_and_replace filename, find_str, repl_str;
#
# Description: Replaces all occurances of the string find_str in the
#   file filename with the string repl_str, and saves the result
#   back to the file filename.  Returns the number of replacements
#   made.  Useful to die if 0 find_str strings were found.
#
sub find_and_replace($$$)
  {
    my ($fname, $find_str, $repl_str) = @_;

    $num_replacements = 0;
    @new_contents = ();

    open(F_IN, $fname) || die "Could not open $fname for reading.\n";
    @old_contents = <F_IN>;	# Read in all lines.
    while($new_line = shift @old_contents) # for each line ...
      {
	$num_replacements += ($new_line =~ s/$find_str/$repl_str/g);
	push @new_contents, $new_line; # Save updated line.
      }
    close F_IN;

    open(F_OUT, ">$fname") || die "Could not open fname for writing.\n";
    print F_OUT @new_contents;	# Write out all lines.
    close F_OUT;

    return $num_replacements;
  }

# Usage: get_num_slices exodusII_filename
#
# Description: Runs ncdump -h on the file exodus_filename, and
#   searches for the "time_step ..." line that contains the number of
#   slices in the exodus II file.  Then it skips down to the
#   "time_whole ..." line and reads in the actual times.  Return
#   values: this returns the number of time slices, and a list
#   containing the times for those slices.
#
sub get_time_slices($)
  {
    my ($fname) = @_;

    open(PIPE_OUT, "ncdump $fname |") || die "Could not pipe from ncdump\n"; 
    $num_slices = -1;
    while(<PIPE_OUT>)		# Keep reading until we match.
      {
	if (/.*\((\d+) currently\)/) # We found the # slices string.
	  {
	    $num_slices = $1;	# Get it.
	    last;
	  }
      }
    # Want at least one slice...
    ($num_slices > -1) || die "Bad exodusII file: $fname\n"; 

    @slice_times = ();
    while($l = <PIPE_OUT>)	# Keep reading until we match.
      {
	if ($l =~ /time_whole =/) # Start pulling off times here.
	  {
	    while($l !~ /;/)	# Until we hit the last line...
	      {
		$l =~ s/,[^\d\.-]+$//; # Remove last , if it is there.
		push @slice_times, (split /,/, $l); # Divvy up the times.
		$l = <PIPE_OUT>; # Get next line.
	      }
	    push @slice_times, (split /,/, $l);	# Divvy up the last line.
	    map { s/[^\d\.-]//g; } @slice_times; # Remove crap.
	    last;		# All done.
	  }
      }
    close PIPE_OUT;

    return ($num_slices, @slice_times);
  }


# Usage: print_eigenvalue_info ts
#
# Description: Searches the output file from the LSA run for the
#   specified time stamp ts, and extracts the leading eigenvalue (and
#   its imaginary part).  Spits this out.  Return value: The leading
#   eigenvalue (real part).
#
sub print_eigenvalue_info($)
  {
    my ($ts) = @_;

    $fname = "$problem_name-stab-$ts.out";
    open(F, $fname) || die "Could not open $fname for reading.\n";
    @lines = <F>;		# Read all lines.
    close F;
    while($l = shift @lines)	# Keep look until we match.
      {
# There are two ways we can extract leading real parts.  Goma
# will report the eigenvalue of largest real part.
# Depending on the shift you supplied, this may, or may not, be a
# trustworthy eigenvalue.  If you want the goma-reported eigenvalue,
# use this first block.  If you want the eigenvalue that was "most
# converged" a.k.a. the one closest to the shift a.k.a. the first one
# in the list, then use the second block.
	if($l =~ /Leading Eigenvalue/) # match this
	  {
	    # Wow, get the real part:
	    $l =~ s/[^=]*=\s*([-]?[\d\.e]+[\+-][\d]+).*/$1/s;
	    $eval = $l;
 	    print "Local step $i, parameter $ts, Goma says the leading evalue is $eval\n";
	    last;		# All done.
	  }
# 	if($l =~ /RES$/)	# Match this.
# 	  {
#	    $l = shift @lines;	# Next line, please.
#	    # wow, get the real part:
# 	    $l =~ s/^\s*([\+-]?[\d\.e\+-]+).*/$1/s;
#	    $eval = $l;
# 	    print "Local step $i, parameter $ts, Goma says the leading evalue is $eval\n";
#	    last;		# All done.
# 	  }
      }
    if(!defined $eval)		# If we didn't match in the output,
      {
	return 0;		# Return a zero eigenvalue.
      }
    return $eval;
  }

# Usage: evaluate_stability_run
#
# Description: Checks the error output file (.err) for keywords that
#   indicate the Newton iterations didn't converge.  If this happened,
#   then you can't really trust the eigensystem it tries to solve.
#   Return value: 0 if the Newton iterations failed to converge, 1
#   o/w.
#
sub evaluate_stability_run()
  {
    $err_fname = "$problem_name-stab-$ts.err";
    open(F, $err_fname) || die "Could not open $err_fname\n";
    while(<F>)			# Keep looking for match.
      {
	last if /Failure: could not converge/;
      }
    # If we made it to the end, then we didn't match...
    $convergence = eof(F);
    close F;
    return $convergence;
  }

# Usage: find_def_grad
#
# Description: Checks the error output file (.err) in the continuation
#   run for the keywords indicating that a deformation gradient error
#   occured.  We want to remesh/remap at this point.  Return value: 1
#   if the deformation gradient happened, 0 o/w.
#
sub find_def_grad()
  {
    $err_fname = "$problem_name-cont-$start_val.err";
    open(F, $err_fname) || die "Could not open $err_fname.\n";
    $def_grad_result = 1;
    while(<F>)			# Keep looking for match.
      {
	last if /Deformation Gradient/;
      }
    # If we made it to the end, then we didn't match.
    $def_grad_result = 0 if eof(F);
    close F;
    return $def_grad_result;
  }

# Usage: evaluate_continuation_run
#
# Description: Checkes the output files (.err and .out) for keywords
#   indicating that something went wrong with the continuation run.
#   Return value: 1 if things went OK, 0 o/w. 
#
sub evaluate_continuation_run($$)
  {
    my ($err_fname, $out_fname) = @_;

    print "Checking for successful continuation run ... ";

    $found_def_grad = 0;
    open(F, $err_fname) || die "Could not open $err_fname.\n";
    while(<F>)			# Keep looking for match.
      {
	if(/Deformation Gradient/)
	  {			
	    $found_def_grad = 1; # Found it.
	    last;
	  }
      }
    close F;

    open(F, $out_fname) || die "Could not open $out_fname.\n";
    while(<F>)			# Keep looking for match.
      {
	last if /Did not converge/; # Found it.
      }
    $newton_converged = eof(F);
    close(F);

    # If we found a problem, give some (hopefully) useful information
    # about what most likely happened...
    ($newton_converged && !$found_def_grad)
      ? print "OK.\n\n"	: print "Uh-oh!\n\n";

    if(!$newton_converged)
      {
	print "Failed on too many consecutive Newton solves.  The step size was\n";
	print "recuded 5 consecutive times without a successful Newton\n";
	print "convergence.  This may indicate that you have just approached the\n";
	print "boundary of stable solutions in your parameter space.  Our work\n";
	print "is done here.\n\n";
      }
    if($found_def_grad)
      {
	print "Failed on a deformation gradient.  One of two things probably\n";
	print "happened.  We may have failed at the beginning of a fresh\n";
	print "continuation/huting run.  This means that the initial files you\n";
	print "supplied were not consistent (the -base.exoII and -cont-in.exoII\n";
	print "files, along with the input parameters in -cont-base.input).  The\n";
	print "other thing that may have happened is a deformation gradient,\n";
	print "followed by a remesh/remap step, followed by another deformation\n";
	print "gradient.  This latter problem usually indicates a more serious\n";
	print "failure.  You may have just approached the boundary of stable\n";
	print "solutions in your parameter space.  Our work is done here.\n\n";
      }
  }

# Usage: correct_eval_shift
#
# Description: Manipulates the last found eigenvalue to get a good
#   guess for the next shift.  Filter out "bad" choices.
#
sub correct_eval_shift($)
  {
    my ($eval_shift) = @_;
    
    $eval_shift = ($eval_shift > -1000.0 ? $eval_shift : $eval_base);
    $eval_shift = ($eval_shift < 10.0 ? $eval_shift : 0.0);
    return $eval_shift;
  }

# Usage: extract_slice n, fin_name, fout_name
#
# Description: Goes into the fin_name exodus II file, extracts step
#   number n, and saves that in an exodus II file named fout_name.
#   Return value: none.
#
sub extract_slice($$$)
  {
    my($num, $fin_name, $fout_name) = @_;
    $algebra_pipe_cmd = "| algebra $fin_name $fout_name > tmp.algebra.out 2>\&1";
    print "Piping to: $algebra_pipe_cmd\n";
    open(PIPE_IN, $algebra_pipe_cmd) || die "Could not pipe to algebra.\n";
    print PIPE_IN "step $num\n";
    print PIPE_IN "save all\n";
    print PIPE_IN "exit\n";
    close PIPE_IN;
  }

# Usage: setup_continuation_run
#
# Description: Sets up the input files for a continuation run.  It
#   starts by making fresh copies *-cont-base.input and *-base.geom.
#   It then replaces the keywords in each of those with the
#   appropriate numerical values.  $ratio_completed refers to the ratio
#   completed on ONLY this mesh, not the global continuation
#   problem.  Return value: none.
#
sub setup_continuation_run($)
  {
    ($ratio_completed) = @_;
    local $i;
    local $n;
    
    # Copy the files.
    my_system "cp $problem_name-base.geom $problem_name.geom";
    my_system "cp $problem_name-cont-base.input $problem_name-cont.input";

    # Set the maximum number of steps.
    $n = find_and_replace("$problem_name-cont.input", "MAX_STEPS", $max_steps_per_segment);
    print "Replaced $n instance(s) of MAX_STEPS in $problem_name-cont-base.input\n";

    # For each parameters that needs to be substituted...
    for($i = 0; $i < $num_params; $i++)
      {
	$param_name = $params[$i];
	$end_param_name = "$param_name\_END";
	$start_val = $start_vals[$i];
	$end_val = $end_vals[$i];
	# Get the starting value for this run.
	$start_val += ($end_val - $start_val) * $ratio_completed;
	# Update our global list.
	$start_vals[$i] = $start_val;
	
	# Replace the ending values first, becase BLAH matches in
	# BLAH_END, but not the other way around.
	print "Replacing $end_param_name with $end_val, found ";
	$n = find_and_replace("$problem_name.geom", $end_param_name, $end_val);
	print "$n in $problem_name-base.geom, and ";
	$n = find_and_replace("$problem_name-cont.input", $end_param_name, $end_val);
	print "$n in $problem_name-cont-base.input.\n";

	# Replace the starting values.
	print "Replacing $param_name with $start_val, found ";
	$n = find_and_replace("$problem_name.geom", $param_name, $start_val);
	print "$n in $problem_name-base.geom, and ";
	$n = find_and_replace("$problem_name-cont.input", $param_name, $start_val);
	print "$n in $problem_name-cont-base.input.\n";
      }
    # Save this for the file name creation.
    $start_val = $start_vals[0];
    # Let the user know what's going on.
    print "At the end of setup_continuation_run,\n";
    print "\t\@params     = @params\n";
    print "\t\@start_vals = @start_vals\n";
    print "\t\@end_vals   = @end_vals\n";
  }

# Usage: setup_stability_run
#
# Description: Sets up the input files for a stability run.  It starts
#   by making fresh copies *-stab-base.input and *-base.geom.  It then
#   replaces the keywords in each of those with the appropriate
#   numerical values.  The $total_ratio_completed parameter is global.  Return
#   value: none.  See setup_continuation_run for most comments.
#
sub setup_stability_run($)
  {
    ($total_ratio_completed) = @_;
    local $i;
    local $n;
    
    my_system "cp $problem_name-base.geom $problem_name.geom";
    my_system "cp $problem_name-stab-base.input $problem_name-stab.input"; 

    for($i = 0; $i < $num_params; $i++)
      {
	$param_name = $params[$i];
	$end_param_name = "$param_name\_END";
	$start_val = $orig_start_vals[$i];
	$end_val = $end_vals[$i];
	# Now start_val (for file names) is global.
	$start_val = $total_ratio_completed * ($end_val - $start_val) + $start_val;
	
	print "Replacing $end_param_name with $end_val, found ";
	$n = find_and_replace("$problem_name.geom", $end_param_name, $end_val);
	print "$n in $problem_name.geom, and ";
	$n = find_and_replace("$problem_name-stab.input", $end_param_name, $end_val);
	print "$n in $problem_name-stab.input.\n";
	
	print "Replacing $param_name with $start_val, found ";
	$n = find_and_replace("$problem_name.geom", $param_name, $start_val);
	print "$n in $problem_name.geom, and ";
	$n = find_and_replace("$problem_name-stab.input", $param_name, $start_val);
	print "$n in $problem_name-stab.input.\n";
      }
  }

# Usage: remesh_and_remap
#
# Description: This takes the last exodus II output, remeshes it
#   through cubit, and then remaps the solution through mapvar.  This
#   is done after a deformation gradient error or as a forced remesh.
#   Return value: none. 
#
sub remesh_and_remap()
  {
    # Copy the last output file to the remesh input file.
    my_system "cp $problem_name-cont-out.exoII remesh-in.exoII";
    # Cubit it.
    my_system "cubit -nojournal -batch -nographics remesh.jou > tmp.cubit.out 2>\&1";
    # Take the old solution, and copy it to the mapvar input file.
    # Remap.g was generated in cubit via remesh.jou.
    my_system "cp $problem_name-cont-out.exoII remap.e";
    # Mapvar it.
    $mapvar_pipe_cmd = "| mapvar -a remap > tmp.mapvar.out 2>\&1";
    print "Piping to: $mapvar_pipe_cmd\n";
    open(PIPE_IN, $mapvar_pipe_cmd) || die "Could not pipe to mapvar.\n";
    print PIPE_IN "def 2\n";
    print PIPE_IN "run\n";
    print PIPE_IN "exit\n";
    close PIPE_IN;
    # Copy the new exodus file to be both the input FEM file (mesh
    # info) and the read_exoII_file file (to read the initial guess).
    my_system "cp remap.int $problem_name-cont-in.exoII";
    my_system "cp remap.int $problem_name.exoII";
  }

# Usage: save_start_vals
#
# Description: Write the starting parameter value for each of a
#   sequence of runs in a continution run.  The sequence comes about
#   b/c the problem went through a sequence of remesh/remap steps.
#   Return value: none.
#
sub save_start_vals()
  {
    open(F, ">start_vals.out") || die "Could not open start_vals.out.\n";
    print F join ' ', @start_val_list, "\n";
    close(F)
  }

# Usage: set_continuation_toggle
#
# Description: After the first continuation or hunting run, this
#   inspects the output (.err) file to see which type we just ran.  If
#   it is continuation, then the time stamps of the exodus II slices
#   are the parameter's value itself.  If it is a hunting run, then they
#   are percentages along the route.  Return value: 1 if continuation,
#   0 o/w.
sub set_continuation_toggle()
  {
    $fname = "$problem_name-cont-$start_val.err";
    open(F, $fname) || die "Could not open $fname\n";
    while(<F>)			# keep looking for match.
      {
	last if /Order Hunting/;
      }
    # If we made it to end of file, there there was no match.
    $cont_val = eof(F);
    close F;
    return $cont_val;
  }

# Usage: hit_max_steps
#
# Description: Searches the .err file for the keywords indicating that
#   the maximum number of allowable steps in this particular run were
#   reached.  This is used to force a remesh every MAX_STEPS steps.
#   Return value: 1 if max steps were reached, 0 o/w.
#
sub hit_max_steps()
  {
    $fname = "$problem_name-cont-$start_val.err";
    open(F, $fname) || die "Could not open $fname\n";
    $max_step_val = 1;
    while(<F>)			# Keep looking for match.
      {
	last if /Failed to reach end/;
      }
    # If we get to end of file, then there was no match.
    $max_step_val = 0 if eof(F);
    close(F);
    return $max_step_val;
  }

#
# BEGINNING OF EXECUTION IS HERE.
#
if(!$ARGV[0] || $ARGV[1])
  {
    print "\nUsage: arc.pl basename\n\n";
    exit -1;
  }
elsif(substr($ARGV[0], 0, 2) eq "-h" || 
      substr($ARGV[0], 0, 2) eq "-help" )
  {
    print "\nSee the Goma tutorial documentation.\n\n";
    exit -1;
  }

$problem_name = $ARGV[0];	# Grab the problem name.

# You must recopy a new starting file at the beginning of the
# continuation run.  This is the part that I most often forget to
# update, so it is now mandatory.  (It is mv'ed after the run is
# complete.) 
if(! -e "$problem_name-cont-in.exoII")
  {
    print "You must supply a starting $problem_name-cont-in.exoII corresponding to the correct starting values.\n";
    exit -1;
  }

@orig_start_vals = @start_vals;
$orig_first_start_val = $start_vals[0];
$orig_first_end_val = $end_vals[0];
$num_params = scalar(@params);
$goma_done = 0;
$total_ratio_completed = 0.0;
$ratio_completed = 0.0;
$iteration_number = 0;

# If we want to run LSA on a previous continuation run, then jump to
# there.  I had goto's, but it seemed better to do this then introduce
# another set of braces...
goto LSA_INIT if ($EVALS_ONLY);

# Get the initial mesh.
my_system "cp $problem_name-base.exoII $problem_name.exoII";
while(!$goma_done)
  {
    print '-'x79, "\n";
    $iteration_number++;
    # Set up the continuation run (generate correct .geom and .input
    # files, etc.).  This also modifies the @start_vals to indicate
    # those for the next attempt.
    #
    setup_continuation_run $ratio_completed;

    # Goma it.
    my_system "goma -a -i $problem_name-cont.input -se $problem_name-cont-$start_val.err -so $problem_name-cont-$start_val.out";
    # Move the *-cont-in.exoII file away.  If you don't do this, then
    # it is very easy to accidentally use a different (wrong)
    # *-cont-in.exoII file.
    my_system "mv $problem_name-cont-in.exoII $problem_name-cont-in-$start_val.exoII";
    # For the first segment, figure out what kind of run we're doing.
    # This matters b/c the time step names in the exodusII files are
    # either parameter values (continuation) or ratios along the path
    # (hunting). 
    if($iteration_number == 1)
      {
	$continuation_run = set_continuation_toggle;
	if($continuation_run)
	  {
	    print "Found a continuation run (as opposed to a hunting run).\n";
	  }
	else
	  {
	    print "Found a hunting run (as opposed to a continuation run).\n";
	  }
      }
    my_system "cp $problem_name-cont-out.exoII $problem_name-cont-out-$start_val.exoII";

    # Get the slices from the output file for this segment.
    ($num_slices, @slice_times) = get_time_slices "$problem_name-cont-out.exoII";

    # If we did MAX_STEPS steps, then force the remesh/remap, and
    # start again.
    if(hit_max_steps)
      {
	print "Hit maximum number of steps per segment.  Performing a remesh/remap.\n";
	remesh_and_remap;
      }
    # If we def grad'ed, then remesh/remap and start again.
    elsif(find_def_grad)
      {
	# ... unless we hit 2 consecutive def grad errors.  If this
	# happens, then we can't go any further.
	if(!$num_slices)
	  {
	    $goma_done = 1;	# We end up here when we def grad twice in a row.
	  }
	else
	  {
	    print "Goma def-grad'ed.  Trying a remesh/remap.\n";
	    remesh_and_remap;
	  }
      }
    # Otherwise we just plain done.  In a good way.
    else
      {
	$goma_done = 1;
      }

    # As long as we actually generated more slices (no double def grad)...
    if($num_slices)
      {
	# Save the starting value for that segment
	push @start_val_list, $start_vals[0];
	# Figure out how far we made it.
	$last_ts = $slice_times[$num_slices-1];
	$ratio_completed = $last_ts;
	# Convert this to a ratio if we were in a continuation run.
	if($continuation_run)
	  {
	    $ratio_completed = ($ratio_completed - $start_val) / ($end_val - $start_val);
	  }
	# Get total (global) ratio completed.
	$total_ratio_completed = ($end_val - $start_val) * $ratio_completed + $start_val;
	# Because of this next line, the first parameter must actually
	# change.  This is also done in Goma, so I'm not adding an
	# extra problem that wasn't already there.  Unfortunately, it
	# is the first parameter in the BC_list struct stuff, so you
	# can't even say which of your parameters is "it".  If I want
	# to do something essentially constant, I try to just make a
	# very very small change, or remove it completely.
	$total_ratio_completed = ($total_ratio_completed - $orig_first_start_val) /
	  ($orig_first_end_val - $orig_first_start_val);
      }
  }
# See how we did.
evaluate_continuation_run("$problem_name-cont-$start_val.err",
			  "$problem_name-cont-$start_val.out");
# How many remeshings did it take?
$number_meshes = scalar(@start_val_list);

# We need to save these numbers so that the other scripts can track
# down the correct files.  You can manually recreate the
# start_vals.out file from *-cont-out-*.exoII files if you want.
save_start_vals;

# If we only wanted the continuation run, we're done.
exit if $CONTINUATION_ONLY;

# Otherwise, jump to the start of LSA.
goto LSA_START;

# If we only wanted LSA performed, then we jump from the beginning to
# here.  We need to recreate a bunch of information to start LSA that
# would have been create for us if we got here via a continuation run.
LSA_INIT:
print "Skipping the continuation run.  Going straight to LSA.\n";
# Get the starting values for each segment.
open(F,"start_vals.out") || die "Could not open start_vals.out.\n";
@start_val_list = (split /[\n ]/, <F>);
close F;
# How many remeshings was that?
$number_meshes = scalar(@start_val_list);
print "There should be $number_meshes mesh(es) at @start_val_list\n";
# Grab the very last output exodus II file to figure out how it all
# ended...   Oh, the humanity!
$start_val = $start_val_list[$number_meshes-1];
evaluate_continuation_run("$problem_name-cont-$start_val.err",
			  "$problem_name-cont-$start_val.out");
# What kind of run was it (continuation vs. hunting)?
$continuation_run = set_continuation_toggle;
if($continuation_run)
  {
    print "Found a continuation run (as opposed to a hunting run).\n";
  }
else
  {
    print "Found a hunting run (as opposed to a continuation run).\n";
  }

LSA_START:
# Now comes the tricky part.  We have $number_runs separate
# .exoII/.out/.err runs (corresponding to how many remap/remesh-ings we
# did).  We want to go through each one, skipping the first slice of
# all but the first run (sinces that should be the same as the last
# slice of the previous run).  Perform LSA on each of these slices.
#
print '-'x79, "\n";
print "It required $number_meshes mesh(es) to complete the continuation run (as well as I could).\n";
print "Proceeding with LSA on each slice of each mesh.\n";
# Get the same starting exoII file for our geometry as before.  If you
# want to LSA from the middle of a continuation run, then this should
# be the remesh/remap output file.
my_system "cp $problem_name-base.exoII $problem_name.exoII";
# For each remeshing segment...
for($mesh_number = 0; $mesh_number < $number_meshes; $mesh_number++)
  {
    # Find the right .exoII file with these solutions in it.
    $start_val = $start_val_list[$mesh_number];
    $cont_fname = "$problem_name-cont-out-$start_val.exoII";
    ($num_slices, @slice_times) = get_time_slices $cont_fname;
    print "Found $num_slices solution slice(s) at: ", join ' ', @slice_times, "\n";

    # After the first mesh, bring in the correct FEM file.
    if($mesh_number)
      {
	my_system "cp $problem_name-cont-in-$start_val.exoII $problem_name.exoII";
      }

    # Run LSA on each solution slice...
    for($i = 1; $i <= $num_slices; $i++)
      {
	print '-'x79, "\n";
	# This is the local time stamp from the .exoII file.
	$local_ts = $slice_times[$i-1];
	# We want to translate this into a global time stamp.  It
	# seems best to do this in terms of a physical quantity
	# instead of a global ratio.  We default to using the first
	# parameter's range as the global time stamp.  This is already
	# done for us if it was a continuation (single parameter) run.
	if($continuation_run)
	  {
	    $ts = $local_ts;
	  }
	else
	  {
	    $ts = $local_ts * ($orig_first_end_val - $start_val_list[$mesh_number]) +
	      $start_val_list[$mesh_number];
	  }
	
	$total_ratio_completed = ($ts - $orig_first_start_val) /
	  ($orig_first_end_val - $orig_first_start_val);
	$total_ratio_completed = abs($total_ratio_completed); # for -0.0...
	print sprintf "Ratio along hunting/continuation line: %4.2f%%\n", 100*$total_ratio_completed;

	# Now a choice is made.  Do we want to rerun the first slice
        # or not?  It should be the same as the end of the last slice,
        # and we only store one eigenvalue (for graphing purposes), so
        # we don't really need to save this.  But it might be nice to
        # just confirm that nothing went crazy over the remesh.
        # Change from $i to/from $i-1 depending on what you want.
	if(-e "$problem_name-stab-$ts.out" &&
#	  $i-1)
	  $i)
	  {
	    print "Found $problem_name-stab-$ts.out, skipping.\n";
	    $eval_shift = print_eigenvalue_info $ts;
	    $eval_shift = correct_eval_shift $eval_shift;
	    next;
	  }
	
	# Grab this solution.
	extract_slice $i, $cont_fname, "$problem_name-stab-in.exoII";
	
	# Set up the input files.
	setup_stability_run $total_ratio_completed;
	print "Using an eigenshift of $eval_shift\n";
	# Replace the shift to use.
	find_and_replace("$problem_name-stab.input", "E_SHIFT", $eval_shift);
	# Goma it.
	my_system "goma -a -i $problem_name-stab.input -se $problem_name-stab-$ts.err -so $problem_name-stab-$ts.out";
	# Get rid of these relatively huge files, if they are there.
	# This is useful if you want to see the eigenvalue problem
	# being solved, or check the solution externally.
	# my_system "rm -f LSA_jac_coo.out LSA_mass_coo.out";
	# Check the run.
	$run_ok = evaluate_stability_run;
	my_system "cp $problem_name-stab-out.exoII $problem_name-stab-$ts.exoII";
	
	if($run_ok)
	  {
	    # Print info and update the eigenvalue shift.
	    $eval_shift = print_eigenvalue_info $ts;
	    $eval_shift = correct_eval_shift $eval_shift;
	    
	    # This next chunk is useful for external verification at
	    # every step.  It requires (at a minimum) some conversion
	    # routines. 

# 	    if(! -e "LSA_jac_coo.out")
# 	      {
# 		print "There is no LSA_jac_coo.out or LSA_mass_coo.out files.\n";
# 		print "You need to recompile with OUTPUT_LSA_ANYWAYS = 1 in rf_solve.c.\n";
# 		exit -1;
# 	      }
#	    
# 	    my_system "coo2csc < LSA_jac_coo.out 2> tmp.coo2cscJ.out | tr D e > jac-$ts.csc";
# 	    my_system "coo2csc < LSA_mass_coo.out 2> tmp.coo2cscM.out | tr D e > mass-$ts.csc";

	  }
	else
	  {
	    # Print a warning if the eigensolver's steady state didn't converge...
	    print "LSA run didn't converge, analysis may be incorrect.\n";
	    my_system "cp $problem_name-stab-$ts.out $problem_name-stab-$ts-failed.out";
	  }
      }
    print '-'x79, "\n";
  }
exit;
		      
