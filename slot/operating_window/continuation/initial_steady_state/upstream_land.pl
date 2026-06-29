#!/usr/local/bin/perl -w
# See comments in the entire file, first.
$pi = 4.0 * atan2(1.0, 1.0);
$lastpt = 0.999;		# proportion along for that special last point.
#
# First fillet
#
$n = 50;			# number of equally-spaced points in the arc.
$xr = -0.05;			# x coord of center
$yr = 0.0299;			# y coord of center
$r = 0.002;			# radius of circle
$theta0 = 5.0*$pi/4.0;		# starting angle
$theta1 = 3.0*$pi/2.0;		# ending angle
$x0 = $xr + $r * cos($theta0);
$y0 = $yr + $r * sin($theta0);
$x0 += 1.0 * cos(3.0*$pi/4.0);
$y0 += 1.0 * sin(3.0*$pi/4.0);
print $x0, " ", $y0, "\n";
$x0 = $xr + $r * cos($theta0);
$y0 = $yr + $r * sin($theta0);
print $x0, " ", $y0, "\n";
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta0 + ($i+0.5) * ( $theta1 - $theta0 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr + $r * sin($theta);
    print $x, " ", $y, "\n";
  }
print "-0.05 0.0279\n";
#
# Next fillet
#
$n = 100;			# number of equally-spaced points in the arc.
$xr = 0.048;			# x coord of center
$yr = 0.0299;			# y coord of center
$r = 0.002;			# radius of circle
$theta0 = 3*$pi/2;		# starting angle
$theta1 = 2*$pi;		# ending angle
print "0.048 0.0279\n";
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta0 + ($i+0.5) * ( $theta1 - $theta0 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr + $r * sin($theta);
    print $x, " ", $y, "\n";
  }
$theta = $theta0 + $lastpt * ( $theta1 - $theta0 );
$x = $xr + $r * cos($theta);
$y = $yr + $r * sin($theta);
print $x, " ", $y, "\n";
print "0.05 1.0\n";
