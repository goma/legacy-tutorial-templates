#!/usr/local/bin/perl

if(!$ARGV[0])
  {
    print "\nUsage: gplot_goma.pl basename {low {high}}\n\n";
    exit -1;
  }
elsif(substr($ARGV[0], 0, 2) eq "-h")
  {
    print "\nSee the Goma tutorial documentation.\n\n";
    exit -1;
  }

$low_val = -200.0;
$high_val = 5.0;
if($ARGV[1])
  {
    $low_val = $ARGV[1];
    if($ARGV[2])
      {
	$high_val = $ARGV[2];
      }
  }

$problem_name = $ARGV[0];

open(F, "findevals.pl $problem_name |") || die "Could not pipe.\n";
open(G, ">evals.dat") || die "Could not write to evals.dat.\n";
while($l = <F>)
  {
    if($l =~ /Goma says/)
      {
	if($l =~ s/.*parameter\s([\d\.D+-]+).*is\s([-\+]?[\d\.e]+[\+-]?[\d]+).*/$1 $2/)
	  {
	    print G $l;
	  }
      }
  }
close F;
close G;
open(G, "| gnuplot -persist");
print G "plot [:] [$low_val:$high_val] \"evals.dat\" w lp\n";
print G "quit\n";
close G;
