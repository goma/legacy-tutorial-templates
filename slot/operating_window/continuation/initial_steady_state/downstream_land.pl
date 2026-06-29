#!/usr/local/bin/perl -w
# See comments in the entire file, first.
$pi = 4.0 * atan2(1.0, 1.0);
$firstpt = 0.001;		# 
#
# First fillet
#
$n = 100;			# number of equally-spaced points in the arc.
$xr = 0.0799;			# x coord of center
$yr = 0.0299;			# y coord of center
$r = 0.002;			# radius of circle
$theta0 = $pi;			# starting angle
$theta1 = 3.0*$pi/2.0;		# ending angle
print "0.0779 1.0\n";
$theta = $theta0 + $firstpt * ( $theta1 - $theta0 );
$x = $xr + $r * cos($theta);
$y = $yr + $r * sin($theta);
print $x, " ", $y, "\n";
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta0 + ($i+0.5) * ( $theta1 - $theta0 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr + $r * sin($theta);
    print $x, " ", $y, "\n";
  }
print "0.0799 0.0279\n";
#
# Next fillet
#
$n = 50;			# number of equally-spaced points in the arc.
$xr = 0.1779;			# x coord of center
$yr = 0.0299;			# y coord of center
$r = 0.002;			# radius of circle
$theta0 = 3*$pi/2;		# starting angle
$theta1 = 7*$pi/4;		# ending angle
print "0.1779 0.0279\n";
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta0 + ($i+0.5) * ( $theta1 - $theta0 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr + $r * sin($theta);
    print $x, " ", $y, "\n";
  }
$x = $xr + $r * cos($theta1);
$y = $yr + $r * sin($theta1);
print $x, " ", $y, "\n";
$x += 1.0 * cos($pi/4.0);
$y += 1.0 * sin($pi/4.0);
print $x, " ", $y, "\n";
