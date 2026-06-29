#!/usr/local/bin/perl -w
# See comments in the entire file, first.
$pi = 4.0 * atan2(1.0, 1.0);
$firstpt = 0.001;		# 
#
# First fillet
#
$n = 50;			# number of equally-spaced points in the arc.
$xr = -0.105;			# x coord of center
$yr = 0.035;			# y coord of center
$r = 0.005;			# radius of circle
$theta0 = 0.0;			# starting angle
$theta1 = $pi/2.0;		# ending angle
#
# Point at inflow plane
#
$xl = -0.1;
$yl = 2.03;
print $xl, " ", $yl, "\n";
#
# That special first point
#
$theta = $theta0 + $firstpt * ( $theta1 - $theta0 );
$x = $xr + $r * cos($theta);
$y = $yr - $r * sin($theta);
print $x, " ", $y, "\n";
#
# Fillet at slot
#
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta0 + ($i+0.5) * ( $theta1 - $theta0 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr - $r * sin($theta);
    print $x, " ", $y, "\n";
  }
#print "0.0799 0.0279\n";
#
# A few points along the flat
#
$yf = 0.03;
$xf0 = -0.105;
$xf1 = -0.496498962;
$s1 = 0.02;
$s2 = 0.1;
$s3 = 0.5;
$s4 = 0.9;
$s5 = 0.98;
print $xf0, " ", $yf, "\n";
$xf = $xf0 + $s1 * ($xf1 - $xf0);
print $xf, " ", $yf, "\n";
$xf = $xf0 + $s2 * ($xf1 - $xf0);
print $xf, " ", $yf, "\n";
$xf = $xf0 + $s3 * ($xf1 - $xf0);
print $xf, " ", $yf, "\n";
$xf = $xf0 + $s4 * ($xf1 - $xf0);
print $xf, " ", $yf, "\n";
$xf = $xf0 + $s5 * ($xf1 - $xf0);
print $xf, " ", $yf, "\n";
print $xf1, " ", $yf, "\n";
#
# Fillet at far downstream end of flat
#
$n = 250;			# number of equally-spaced points in the arc.
$xr = $xf1;			# x coord of center
$yr = 0.035;			# y coord of center
$r = 0.005;			# radius of circle
#$theta1 = $pi/2;		# starting angle
$theta2 = 8*$pi/9;		# ending angle
#print "0.1779 0.0279\n";
for($i = 0; $i < $n; $i++)
  {
    $theta = $theta1 + ($i+0.5) * ( $theta2 - $theta1 ) / $n;
    $x = $xr + $r * cos($theta);
    $y = $yr - $r * sin($theta);
    print $x, " ", $y, "\n";
  }
$x2 = $xr + $r * cos($theta2);
$y2 = $yr - $r * sin($theta2);
$x3 = -1.227940469;
$y3 = 2.03;
print $x2, " ", $y2, "\n";
#
# A few points along the far (angled) downstream die side
#
$x = $x2 + $s1 * ($x3 - $x2);
$y = $y2 + $s1 * ($y3 - $y2);
print $x, " ", $y, "\n";
$x = $x2 + $s2 * ($x3 - $x2);
$y = $y2 + $s2 * ($y3 - $y2);
print $x, " ", $y, "\n";
$x = $x2 + $s3 * ($x3 - $x2);
$y = $y2 + $s3 * ($y3 - $y2);
print $x, " ", $y, "\n";
$x = $x2 + $s4 * ($x3 - $x2);
$y = $y2 + $s4 * ($y3 - $y2);
print $x, " ", $y, "\n";
$x = $x2 + $s5 * ($x3 - $x2);
$y = $y2 + $s5 * ($y3 - $y2);
print $x, " ", $y, "\n";
print $x3, " ", $y3, "\n";
