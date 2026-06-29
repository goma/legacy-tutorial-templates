#!/usr/local/bin/perl -w
# See comments in the entire file, first.
$pi = 4.0 * atan2(1.0, 1.0);
$lastpt = 0.999;		# proportion along for that special last point.
#
# Main body of round upstream die
#
$n = 100;			# number of equally-spaced points in the arc.
$xr = 0.1;			# x coord of center
$yr = 8.03;			# y coord of center
$r = 8.0;			# radius of circle
$theta0 = 0.848062079;		# starting angle
$theta1 = 1.570170936;		# ending angle
$x0 = $xr + $r * cos($theta0);
$y0 = $yr - $r * sin($theta0);
#$x0 += 1.0 * cos(3.0*$pi/4.0);
#$y0 += 1.0 * sin(3.0*$pi/4.0);
print $x0, " ", $y0, "\n";
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta0 + ($i+0.5) * ( $theta1 - $theta0 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr - $r * sin($theta);
    print $x, " ", $y, "\n";
  }
#print "-0.05 0.0279\n";
#
# Transition point
#
$x0 = $xr + $r * cos($theta1);
$y0 = $yr - $r * sin($theta1);
print $x0, " ", $y0, "\n";
#
# Fillet at slot
#
$n = 50;			# number of equally-spaced points in the arc.
$xr = 0.105;			# x coord of center
$yr = 0.0350015635;		# y coord of center
$r = 0.005;			# radius of circle
#$theta0 = 3*$pi/2;		# starting angle
$theta2 = $pi;			# ending angle
#print "0.048 0.0279\n";
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta1 + ($i+0.5) * ( $theta2 - $theta1 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr - $r * sin($theta);
    print $x, " ", $y, "\n";
  }
#
# That special last point
#
$theta = $theta1 + $lastpt * ( $theta2 - $theta1 );
$x = $xr + $r * cos($theta);
$y = $yr + $r * sin($theta);
print $x, " ", $y, "\n";
#
# Point at inflow plane
#
$xl = 0.1;
$yl = 2.03;
print $xl, " ", $yl, "\n";
