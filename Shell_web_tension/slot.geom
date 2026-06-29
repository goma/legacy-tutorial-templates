# slot.geom:  Geometry file for simplified tensioned web/slot coater.

# NOTES:
#	1. All angles in degrees, lengths in mm.
#	2. Cartesian origin on web at midplane of slot.
#	3. GD data tables will be required for land loci.

# ----------------------------------------------------------------------------
# --- INPUT dimension table (make any changes here) ---

# UPSTREAM (right) die:
# Radius of die curvature:		{curve_radius = 8.0}
# Land height above web:   		{land_height_U = 0.03}
# Slot height above land:  		{slot_height_U = 2.0}
# Slot width (between dies):		{slot_width = 0.2}
# Web contact line x-position:		{clx_U = 0.4}
# Web contact line angle:		{dcl_theta = 55.7}
# Radius of die rounds/fillets:		{round_radius = 0.005}

# DOWNSTREAM (left) die:
# Land height above web:   		{land_height_D = land_height_U}
# Slot height above land:  		{slot_height_D = slot_height_U}
# Land length (along bottom):		{land_length = 0.4}
# Angle of back side (from vertical)	{alpha_1 = 20}
# Die contact line distance from lip:   {clpos_D = 0.004201037}

# WEB (moving substrate):
# Initial y-position			{web_init_y = 0.0}
# Thickness				{web_thk = 0.1}
# Upstream length (to upstream die lip) {web_length_U = 5.0}
# Length of web CL slip region		{slip_length = 0.004}
# Downstream length (from downstream die lip)
#					{web_length_D = 5.0}
# Downstream film thickness		{film_height = 0.012}

# MESH PROPERTIES:
# Nominal element sizes:
# Teeny (near die lips & contact lines)	{el_tny = 0.0025}
# Teeny2 (for upstream meniscus)	{el_tny2 = 0.0021}
# Teeny3 (for downstream separation line)	{el_tny3 = 0.001}
# Small (on downstream film thickness)	{el_sml = 0.003}
# Small2 (on downstream film thickness)	{el_sml2 = 0.004}
# Medium (at bottom of slot)		{el_med = 0.005}
# Big (start of flat film length)	{el_big = 0.007}
# Large (slot inlet & upstream web)	{el_lrg = 0.020}
# Huge (far end of flat film length)	{el_hug = 0.035}
# On slip region only:			{el_slp = 0.002}

# MATERIAL PROPERTIES:
#--NOTE TO SELF:  Check these units!!!!
# Density [g/mm^3]			{density = 9.3e-4}
# Viscosity [g/mm-s]			{viscosity = 3.8}
# Surface tension [dyn/mm]		{surface_tension = 60.0}
# Navier slip coefficient		{beta = 0.001}
# Web bending stiffness			{web_E = 160.0}

# OPERATING PARAMETERS:
# Web speed [mm/s]			{webspeed = -2500.0}
# Upstream idler tension [Pa]		{web_tension = 3.8e+8}
# Upstream angle (from horizontal)	{web_angle_U = 3.0}
# Upstream angle at remesh step 	{web_angle_U_at_remesh = 0.0 }
# Downstream angle (from horizontal)	{web_angle_D = 2.5}
# Downstream angle at remesh		{web_angle_D_at_remesh = 0.0  }



# END OF INPUT DIMENSION TABLE
# ----------------------------------------------------------------------------

# Intermediate calculations:

# These are geometric parameters for Cubit...
# Z-dimension for meshing		{zz = 1.0}
# Half of Z-dimension			{zz2 = 0.5 * zz}
# Half of slot width			{width2 = 0.5*slot_width}
# Upstream web end x-position		{x1 = width2 + web_length_U}
# DCL starting x-position		{x2 = clx_U}
# Upstream side of slot			{x3 = width2}
# Downstream side of slot		{x4 = -width2}
# Downstream CL starting x-position	{x5 = x4 - land_length}
# Downstream lip x-position		{x6 = x4 - land_length}
# Downstream meniscus circle radius	{dm_rad = land_height_D - film_height}
# Start of flat region			{x7 = x5 - dm_rad}
# Sine of side angle alpha1		{sin_a1 = sind(alpha_1)}
# Cosine of side angle alpha1		{cos_a1 = cosd(alpha_1)}
# Tangent of side angle alpha1		{tan_a1 = sin_a1 / cos_a1}
# Top of downstream die x-position	{x8 = x6 - slot_height_D * tan_a1}
# Downstream web end x-position		{x9 = x4 - web_length_D}
# Web/fluid contact plane y-position	{y0 = web_init_y}
# Downstream film surface y-position	{y1 = y0 + film_height}
# Downstream land y-position		{y2 = y0 + land_height_D}
# Upstream land y-position		{y3 = y0 + land_height_U}
# Inflow plane height			{y7 = y3 + slot_height_U}
# Center of upstream die circle		{y9 = land_height_U + curve_radius}
# Initial die brick length		{Ubx = x3 - x9}
# Initial die brick height		{Uby = slot_height_D}
# Initial die brick center X		{Ubdx = 0.5 * (x3 + x9)}
# Initial die brick center Y		{Ubdy = y3 + 0.5 * slot_height_U}
# Die/round radius difference		{d_rad = curve_radius - round_radius}
# Sine of round angle			{sin_round = round_radius / d_rad}
# Cosine of round angle			{cos_round = sqrt(1.0 - sin_round * sin_round)}
# Upstream round center X-position	{Urx1 = x3 + round_radius}
# Upstream round center Y-position	{Ury1 = y9 - d_rad * cos_round}
# Upstream round bottom X-position	{Urx2 = x3 + curve_radius * sin_round}
# Upstream round bottom Y-position	{Ury2 = y9 - curve_radius * cos_round}
# Left round center X-position		{Lrx = x4 - round_radius}
# Left round center Y-position		{Lry = y2 + round_radius}
# Slope of downstream die side		{D_slope = -cos_a1 / sin_a1}
# Y-intercept of parallel line		{D_yint = y2 - D_slope * x6 + round_radius / sin_a1}
# Downstream round center Y-position	{Dry1 = y2 + round_radius}
# Downstream round center X-position	{Drx1 = (Dry1 - D_yint) / D_slope}
# Downstream round side X-position	{Drx2 = Drx1 - round_radius * cos_a1}
# Downstream round side Y-position	{Dry2 = Dry1 - round_radius * sin_a1}
# Web brick length			{Wx = x1 - x9}
# Web brick height			{Wy = web_thk}
# Web brick center X			{Wdx = 0.5 * (x1 + x9)}
# Web brick center Y			{Wdy = -0.5 * web_thk}
# Downstream die CL X-position		{Dclx = x6 - clpos_D * sin_a1}
# Downstream die CL Y-position		{Dcly = y2 + clpos_D * cos_a1}
# DS Curve circle center Y		{Dcvc_y = (Dcly - y1 * cos_a1) / (1.0 - cos_a1)}
# DS Curve circle radius		{Dcvc_r = Dcvc_y - y1}
# DS Curve circle center X		{Dcvc_x = Dclx - Dcvc_r * sin_a1} 
# Downstream flat brick length		{DFBx = Dcvc_x - x9}
# Downstream flat brick height		{DFBy = y7 - y1}
# Downstream flat brick center X	{DFBdx = 0.5 * (Dcvc_x + x9)}
# Downstream flat brick center Y	{DFBdy = 0.5 * (y7 + y1)}
# Downstream bead brick length		{BDx = x2 - x9}
# Downstream bead brick height		{BDy = (y2 - y0) + 0.2 * (y7 - y2)}
# Downstream bead center X		{BDdx = 0.5 * (x2 + x9)}
# Downstream bead center Y		{BDdy = 0.5 * BDy - y0}
# Upstream die CL X-position		{Uclx = clx_U}
# Upstream die CL X-displacement	{Ucldx = Uclx - x3}
# Upstream die CL Y-position		{Ucly = y9 - sqrt(curve_radius * curve_radius - Ucldx * Ucldx)}
# Tangent of dynamic contact angle	{tan_dca = sind(dcl_theta) / cosd(dcl_theta)}
# Web dynamic CL x-displacement		{Wcldx = (Ucly - y0) / tan_dca}
# Web dynamic CL x-position		{Wclx = Uclx - Wcldx}
# End of dynamic CL slip region		{Wclsx = Wclx - slip_length}
# Target length of curve at DS die CL	{curve_target = 0.01}
# Angular displacement for target	{curve_angle_disp = 57.295779513 * curve_target / Dcvc_r} 
# X-displacement for target length	{target_dx = Dcvc_r * sind(alpha_1 - curve_angle_disp)}

# These are needed to match fully-developed inflow to film outflow:
# Outflow rate [mm^2/s]			{outflow = -webspeed * film_height}
# Inverse of slot half-width		{gh = 1.0 / width2}
# Average inflow speed			{u_avg = outflow / slot_width}
# Peak inflow speed (Hagen-Poiesuille)	{u_max = 1.5 * u_avg}
# GD_PARAB BC coefficients:		{gd_c0 = u_max}
#					{gd_c1 = 0.0}
#					{gd_c2 = -u_max * gh * gh}

# These are to set the downstream web angle:
# Sine of angle				{sin_td = sind(web_angle_D)}
# Cosine of angle			{cos_td = cosd(web_angle_D)}
# Sine of angle	at remesh		{sin_td_at_remesh = sind(web_angle_D_at_remesh)}
# Cosine of angle at remesh		{cos_td_at_remesh = cosd(web_angle_D_at_remesh)}
# Distance from pivot			{lp = x6 - x9}
# Idler X-position			{xd = x6 - lp * cos_td}
# Idler Y-position			{yd = y0 + lp * sin_td}
# PLANE_BC coefficients:		{gdp_cx = cos_td}
#					{gdp_cy = -sin_td}
#					{gdp_cc = yd * sin_td - xd * cos_td}
#
# Another way from PRS
#
#                                    {yold_1 = 0}           {xold_1 = -lp+x6}
#                                    {yold_2 = film_height} {xold_2 = -lp+x6}
#
#     {ynew_1 = yold_1 + lp*sin_td} {xnew_1 = xold_1 + (lp-lp*cos_td)}
#     {ynew_2 = yold_2 + (lp*sin_td-yold_2*sin_td)} {xnew_2 = xold_2 + (lp-lp*cos_td + yold_2*sin_td)}
#
#     /* update x_old_1 and y_old_1 if there has been a remesh */ 
#     {xold_1 = xold_1 + (lp-lp*cos_td_at_remesh)}
#     {yold_1 = yold_1 + lp*sin_td_at_remesh}
#     {downstream_idler_x_displ = xnew_1 - xold_1}
#     {downstream_idler_y_displ = ynew_1 - yold_1}


$ Film outflow plane coefficients
$
$   {b50=(xnew_2-xnew_1)/(ynew_1-ynew_2)}
$   {d50=-xnew_1-b50*ynew_1} 
$   {a50=1}
$

$Upstream angle calculations
#      {upstream_idler_y_displacement = web_length_U*sind(web_angle_U-web_angle_U_at_remesh)} 

