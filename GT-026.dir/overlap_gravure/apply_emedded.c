/*****************************************************************************/
    
int
apply_embedded_bc (
          int ielem,      /* element number */
    	  double x[],     /* Solution vector for the current processor    */
          double dt,      /* current time step size                       */
          double theta,	  /* parameter (0 to 1) to vary time integration
                                   *  ( implicit - 0 to explicit - 1)     */
          double time_value,
          double h_elem_avg,    /* average global element size for PSPG,
                                 * taken constant wrt to Jacobian        */
          double hsquared[DIM],	/* element size information for PSPG         */
          double hh[DIM][DIM],  /* not currently used, but left in just
                                 * in case they're needed later        */
          double dh_dxnode[DIM][MDE],
          double U_norm,	/* global velocity norm for PSPG calcs       */
          double mu_avg,	/* element viscosity for PSPG calculations   */
          double rho_avg,       /* element density for PSPG calculations   */
          double v_avg[DIM],    /* element velocity for PSPG calculations   */
          double dv_dnode[DIM][MDE],
    	  double vcent[DIM],    /* Average element velocity, which is the
                                   centroid velocity for Q2 and the average
                                   of the vertices for Q1. It comes from
                                   the routine "element_velocity." */
          double dvc_dnode[DIM][MDE],
          int oAC,        /* Flag indicating calling function */
          double *gAC,    /* Augmenting condition arrays */
          double **bAC,
          double **cAC,
    	  Exo_DB *exo)
    
    /***************************************************************************
     *
     * apply_embedded_bc():
     *
     *    Calculate the local element contributions for "boundary" conditions
     *    that cut through the mesh (along level set surface).
     *
     **************************************************************************/
{
  double xi[DIM];
  double res, jac, sdet;
  struct LS_Embedded_BC *bcref;
  BOUNDARY_CONDITION_STRUCT *bc;
  struct BC_descriptions *bc_desc;
  /* New vars for overlap AC algorithm */
  int id_side, node, nu, index, iAC=0, ioffset;
  int dof_l[DIM], dof_q[DIM], nunk[DIM][MDE];
  double phi_l[DIM][MDE], phi_q[DIM][MDE];
  int err, status = 0;
    
  int iconn_fptr = exo->elem_ptr[ielem];
  int iconn_sptr = exo->elem_ptr[ielem];
  int np,ip,i,j,a,kdir,r,I,J,v,idiff;
  int edof, vdof, ldof;
  double phi_i, phi_j;
    
  double x_dot[3];
  double lagrange_mult[3] = {0.0, 0.0, 0.0};
  double xi_i[3];
  int eqn, peqn, pvar;
  double wt, penalty;
  int active_bc;
  int pass;
  int ac_lm = FALSE;
  int ipass, num_elem_passes = 1;
  int old_elem_sign;
    
/***************************** EXECUTION BEGINS ******************************/
    
  /* Determine if Lagrange multiplier unknowns are in augmenting conditions */
  if ( Do_Overlap && augc[nAC-1].lm_eb == augc[nAC-1].solid_eb ) ac_lm = 1;
  else if ( Do_Overlap && augc[nAC-1].lm_eb == augc[nAC-1].fluid_eb ) ac_lm = 2;
  else ac_lm = 0;
    
  /* Determine if this is the augmenting condition pass */
  pass = ( (Do_Overlap && oAC >= 0) ? 2 : 1);
    
  /* Bail out fast if there's nothing to do */
  /*if ( (ls == NULL) || (ls->embedded_bc == NULL) ) return(0);*/
    
  old_elem_sign = ls->Elem_Sign;
  if ( ls->XFEM && !ls->Ghost_Integ_Active )
    {
      num_elem_passes = 2;
    }
  else if ( !ls->Ghost_Integ_Active )
    {
      ls->Elem_Sign = 0;
    }
    
  /* on sharp interface */
  ls->on_sharp_surf = 1;
    
  /* conformal integration */
  /*get_subelement_facets( list );*/
  Subgrid_Int.active = FALSE; /* this is for the volume */
    
  if ( ls->SubElemIntegration )
    Subgrid_Int.ip_total = get_subelement_integration_pts ( &Subgrid_Int.s, &Subgrid_Int.wt, &Subgrid_Int.ip_sign, TRUE, 0 );
  else
    Subgrid_Int.ip_total = get_facet_integration_pts ( &Subgrid_Int.s, &Subgrid_Int.wt, exo );
    
#if 0
  print_subgrid_surface_integration_pts ( Subgrid_Int.s, Subgrid_Int.wt, Subgrid_Int.ip_total );
#endif
    
  for ( ip = 0; ip < Subgrid_Int.ip_total; ip++ )
    {
      xi[0] = Subgrid_Int.s[ip][0];
      xi[1] = Subgrid_Int.s[ip][1];
      xi[2] = Subgrid_Int.s[ip][2];
      wt = Subgrid_Int.wt[ip];
      sdet = 1.0;
    
      for ( ipass = 0; ipass < num_elem_passes; ipass++ )
        {
          if ( num_elem_passes == 2 ) ls->Elem_Sign = -1 + 2*ipass;
    
          setup_shop_at_point( ielem, xi, exo );
    
          if ( fv->h3 == 0. )
            {
              fv->h3 = 1.;
              fv->sdet = 1.;
              fv->wt = wt;
            }
          else
            {
              fv->sdet = 1.;
              fv->wt = wt/fv->h3;
            }
    
          load_lsi( ls->Length_Scale );
          load_lsi_derivs();
    
#if 0
          /* debugging */
          {
            FILE *ifp;
            double location[3];
            static double sum;
            if (ip == 0) sum = wt;
            else sum += wt;
            ifp = fopen( "int_pts", "a");
            map_local_coordinates( xi, location );
            fprintf( ifp,"%lf\t%lf\n", location[0], location[1]);
            /*fprintf( ifp,"%d\t%lf\t%lf\t%g\t%g\t%g\n", ip,location[0], location[1],wt,length,sum);*/
            fclose(ifp);
          }
#endif
    
          bcref = ls->embedded_bc;
    
          while (bcref)
            {
              bc = BC_Types + bcref->bc_input_id;
              bc_desc = bc->desc;
    
              if ( ls->XFEM && bc->BC_ID != 0 && ls->Elem_Sign != bc->BC_ID )
                {
                  bcref = bcref->next;
                  continue;
                }
    
              switch (bc->BC_Name) {
    
                case LS_Q_BC:
                  assemble_q_source( bc->BC_Data_Float[0] );
                  break;
                case LS_QLASER_BC:
                    assemble_qlaser_source( bc->u_BC, time_value );
                    break;
                case LS_T_BC:
                  assemble_t_source( bc->BC_Data_Float[0], time_value );
                  break;
                case LS_CONT_T_BC:
                  assemble_cont_t_source( xi );
                  break;
                case LS_CONT_VEL_BC:
                  assemble_cont_vel_source( xi, exo );
                  break;
                case LS_CAPILLARY_BC:
                  assemble_csf_tensor();
                  break;
                case LS_FLOW_PRESSURE_BC:
                  assemble_p_source( bc->BC_Data_Float[0] );
                  break;
                case LS_RECOIL_PRESSURE_BC:
                  assemble_precoil_source( bc->BC_Data_Float );
                  break;
                case LS_U_BC:
                case LS_V_BC:
                case LS_W_BC:
                  assemble_uvw_source( bc->desc->equation, bc->BC_Data_Float[0] );
                  break;
                case LS_EXTV_FLUID_SIC_BC:
                  assemble_interface_extension_velocity_sic( bc->BC_Data_Int[0]  );
                  break;
                case LS_KINEMATIC_BC:
                  assemble_ls_kinematic ( dt, theta );
                  break;
                case LS_CAP_DIV_N_BC:
                  assemble_div_n_source ();
                  break;
                case LS_CAP_DIV_S_N_BC:
                  assemble_div_s_n_source ();
                  break;
                case LS_CAP_CURVE_BC:
                  if( pd->e[R_NORMAL1] ) assemble_curvature_with_normals_source () ;
                  else                   assemble_curvature_source ();
                  break;
    
                case LS_NO_SLIP_BC:
                  {
                    double x_dot[3] = {0.,0.,0.};
    
                    if ( ac_lm == 1)
                      {
                         printf("For LS_LAGRANGE_NO_SLIP, AC Lagrange Multiplier must be on fluid elements.\n");
                         printf("Possibly, you want LAGRANGE_NO_SLIP.\n");
                         EH(-1,"LS_LAGRANGE_NO_SLIP error.");
                      }
                    /* get x_dot:
                     * this may come from the motion of a mesh (slave to SS)
                     * or from the rs motion (if rs is defined)
                     * or zero (otherwise)
                     */
                    if ( ( ls->Evolution == LS_EVOLVE_SLAVE ) && ( ls->init_surf_list->start->type == LS_SURF_SS ) )
                      {
                        struct LS_Surf *ss_surf;
                        struct LS_Surf_Closest_Point *cp;
    
                        ss_surf = closest_surf( ls->init_surf_list, x, exo, fv->x );
                        cp = ss_surf->closest_point;
    
    
                        /* use kitchen sink approach for now at solids location */
                        if ( cp->elem == -1 ) EH(-1,"Invalid element at closest_point");
                        iconn_sptr = exo->elem_ptr[cp->elem];
    
                        setup_shop_at_point( cp->elem, cp->xi, exo );
    
                        for (a=0; a<ei->ielem_dim; a++)
                          {
                            if (  pd->TimeIntegration != STEADY &&  pd->v[MESH_DISPLACEMENT1+a] )
                              {
                                x_dot[a] = (1.+2.*theta) * (fv->x[a] - fv_old->x[a])/dt -
                                           2. * theta * fv_dot->x[a];
                              }
                            else
                              {
                                x_dot[a] = 0.;
                              }
    
                            /* Grab some things for cross-mesh sensitivities */
                            if (pass == 2)
                              {
                                v = MESH_DISPLACEMENT1 + a;
                                dof_q[a] = ei->dof[v];
                                for (j=0; j<dof_q[a]; j++)
                                  {
                                    phi_q[a][j] = bf[v]->phi[j];
                                    nu = lookup_active_dof(v, j, iconn_sptr);
                                    nunk[a][j] = nu;
                                  }
                              }
                          }
    
                        /* Yep, that's all I needed from closest_point.
                         * Now go back to the original element
                         */
                        setup_shop_at_point( ielem, xi, exo );
                      }
                    else if (pd->e[R_SOLID1])
                      {
                        /* need to add x_dot calculation for rs */
                      }
    
                    if ( ac_lm )
                      {
                        if (pass == 1) ioffset = first_overlap_ac(ielem, -1);
                        else if (pass == 2) ioffset = oAC;
                        if (ioffset == -1) EH(-1,"Bad AC index");
                      }
    
                    for ( a=0; a<ei->ielem_dim; a++)
                      {
                        eqn = R_LAGR_MULT1 + a;
    
                        /* forced to P0 for now */
                        /*phi_i = bf[eqn]->phi[i];*/
    
                        /* Fluid Lagrange multiplier residuals */
                        res = wt * (x_dot[a] - fv->v[a]) * sdet * fv->h3;
    
                        if ( ac_lm )
                          {
                            iAC = ioffset + a;
                            if (pass == 1)
                              {
                                augc[iAC].lm_resid += res;
                              }
                            else if (pass == 2)
                              {
                                gAC[iAC] = augc[iAC].lm_resid;
                                /* Sensitivities to fluid velocity */
                                v = VELOCITY1 + a;
                                for ( j=0; j<ei->dof[v]; j++)
                                  {
                                    phi_j = bf[v]->phi[j];
                                    nu = lookup_active_dof(v, j, iconn_fptr);
                                    jac = -wt * phi_j * sdet * fv->h3;
                                    if ( nu >= 0 ) cAC[iAC][nu] += jac;
                                  }
    
                               /* Sensitivities to solid displacement
                                  (cross-mesh terms) */
                                v = MESH_DISPLACEMENT1 + a;
                                for (j=0; j<dof_q[a]; j++)
                                  {
                                    phi_j = phi_q[a][j] * (1.0 + 2.0 * theta) / dt;
                                    jac = wt * phi_j * sdet * fv->h3;
                                    nu = nunk[a][j];
                                    if ( nu >= 0 ) cAC[iAC][nu] += jac;
                                  }
                              }
                          }
                        else
                          {
                            peqn = upd->ep[eqn];
                            /* hard coded to P0 for now */
                            lec->R[peqn][0] += res;
    
                            /* Sensitivities to fluid velocity */
                            v = VELOCITY1 + a;
                            pvar = upd->vp[v];
                            for ( j=0; j<ei->dof[v]; j++)
                              {
                                phi_j = bf[v]->phi[j];
                                jac = -wt * phi_j * sdet * fv->h3;
                                lec->J[peqn][pvar][0][j] += jac;
                              }
                          }
                      }
                  }
                  break;
    
                case BAAIJENS_FLUID_SOLID_BC:
                  {
                    if ( ac_lm == 0 )
                      {
                        /* local lagrange multiplier */
                        for (a=0; a<ei->ielem_dim; a++)
                          {
                            lagrange_mult[a] = fv->lm[a];
                          }
                      }
                    else
                      {
                        if ( ac_lm == 1 )
                          {
                            /* get solid-lagrange multiplier:
                             */
                            struct LS_Surf *ss_surf;
                            struct LS_Surf_Closest_Point *cp;
    
                            ss_surf = closest_surf( ls->init_surf_list, x, exo, fv->x );
                            cp = ss_surf->closest_point;
    
                            /* use kitchen sink approach for now at solids location */
                            if ( cp->elem == -1 ) EH(-1,"Invalid element at closest_point");
    
                            /* Associate the correct AC number with this point */
                            id_side = cp->elem_side;
                            ioffset = first_overlap_ac(cp->elem, id_side);
                            if (ioffset == -1) EH(-1,"Bad AC index");
                          }
                        else if ( ac_lm == 2)
                          {
                            ioffset = first_overlap_ac(ielem, -1);
                            if (ioffset == -1) EH(-1,"Bad AC index");
                          }
    
                        for (a=0; a<ei->ielem_dim; a++)
                          {
                            iAC = ioffset + a;
                            lagrange_mult[a] = augc[iAC].lm_value;
                            dof_l[a] = 1;
                            phi_l[a][0] = 1.0;
                          }
                      }
    
                    for ( a=0; a<ei->ielem_dim; a++)
                      {
                        eqn = R_MOMENTUM1 + a;
                        peqn = upd->ep[eqn];
    
                        for(i=0; i<ei->dof[eqn]; i++)
                          {
                            phi_i = bf[eqn]->phi[i];
    
                            res = -wt * phi_i * lagrange_mult[a] * sdet * fv->h3;
                            if (pass == 1) lec->R[peqn][i] += res;
    
                            if ( ac_lm == 0 && af->Assemble_Jacobian )
                              {
                                v = LAGR_MULT1 + a;
                                pvar = upd->vp[v];
    
                                for (j = 0; j < ei->dof[v]; j++)
                                  {
                                    phi_j = bf[v]->phi[j];
    
                                    jac = -wt * phi_i * phi_j * sdet * fv->h3;
                                    lec->J[peqn][pvar][i][j] += jac;
                                  }
                              }
                            else if (pass == 2)
                              {
                                /* Sensitivities to solid Lagrange multiplier
                                   (cross-mesh term) */
                                v = LAGR_MULT1 + a;
                                iAC = ioffset + a;
                                nu = lookup_active_dof(eqn, i, iconn_fptr);
    
                                for (j = 0; j < dof_l[a]; j++)
                                  {
                                    jac = -wt * phi_i * phi_l[a][j] * sdet * fv->h3;
                                    if ( nu >= 0 ) bAC[iAC][nu] += jac;
                                  }
                              }
                          }
                      }
                  }
                  break;
    	  case FLUID_SOLID_CONTACT_BC:
    	    {
    
                    if (ac_lm)
                      {
                        if ( (ls->Evolution == LS_EVOLVE_SLAVE)
                        && (ls->init_surf_list->start->type == LS_SURF_SS) )
                          {
                            struct LS_Surf *ss_surf;
                            struct LS_Surf_Closest_Point *cp;
                            ss_surf = closest_surf( ls->init_surf_list, x, exo, fv->x );
                            cp = ss_surf->closest_point;
                            if ( cp->elem == -1 ) EH(-1,"Invalid element at closest_point");
    
                            /* Associate correct AC number with this point */
                            iconn_sptr = exo->elem_ptr[cp->elem];
                            id_side = cp->elem_side;
                            ioffset = first_overlap_ac(cp->elem, id_side);
                            if (ioffset == -1) EH(-1,"Bad AC index");
    
                            for (a=0; a<pd->Num_Dim; a++)
                              {
                                lagrange_mult[a] = augc[ioffset+a].lm_value;
                              }
                          }
                        else
                          {
                            EH(-1, "Level set must be slave SS for this BC!");
                          }
                      }
                    else
                      {
                        for (a=0; a<pd->Num_Dim; a++)
                          {
                            lagrange_mult[a] = fv->lm[a];
                          }
                      }
    
                    for ( a=0; a<ei->ielem_dim; a++)
                      {
                        eqn = R_MOMENTUM1 + a;
                        peqn = upd->ep[eqn];
    
                        for(i=0; i<ei->dof[eqn]; i++)
                          {
                            phi_i = bf[eqn]->phi[i];
    
                            res = wt * phi_i * lagrange_mult[a] * sdet * fv->h3;
                            if (pass == 1) lec->R[peqn][i] -= res;
    
                            if ( af->Assemble_Jacobian )
                              {
                                v = LAGR_MULT1 + a;
                                pvar = upd->vp[v];
                                ldof = ( (ac_lm) ? 1 : ei->dof[v]);
    
                                for ( j=0; j<ldof; j++)
                                  {
                                    phi_j = ( (ac_lm) ? 1.0 : bf[v]->phi[j]);
                                    jac = wt * phi_i * phi_j * sdet * fv->h3;
    
                                    if (ac_lm && pass == 2)
                                      {
                                        iAC = ioffset + a;
                                        nu = lookup_active_dof(eqn, i, iconn_fptr);
                                        if ( nu >= 0 ) bAC[iAC][nu] -= jac;
                                      }
                                    else if (!ac_lm && pass == 1)
                                      {
                                        lec->J[peqn][pvar][i][j] -= jac;
                                      }
                                  }
                              }
                          }
                      }
                  }
                  break;
    
    
              } /* switch over BC_NAME */
    
              bcref = bcref->next;
            } /* while (bcref) */
    
          /* equation path dependence terms */
#ifdef COUPLED_FILL
          if( pd->e[R_FILL] && ipass == 0)
    	    {
    	      if(  tran->Fill_Equation == FILL_EQN_EIKONAL )
    		{
    		  assemble_fill_path_dependence();
    		}
    	    }
          if( pd->e[R_MOMENTUM1] )
            {
              err = assemble_momentum_path_dependence(theta, dt, h_elem_avg);
              EH( err, "assemble_momentum_path_dependence");
            }
          if( pd->e[R_PRESSURE] )
            {
    	       err = assemble_continuity_path_dependence(
                 time_value, theta, dt,
                 h_elem_avg, hsquared, hh, dh_dxnode,
                 U_norm, mu_avg, rho_avg, v_avg, dv_dnode);
               EH( err, "assemble_continuity_path_dependence");
            }
    	  if( pd->e[R_ENERGY] )
    	    {
    	      assemble_energy_path_dependence(
    	        time_value, theta, dt,
    		hsquared, hh, dh_dxnode,
    		vcent, dvc_dnode);
    	    }
#endif
    
        }
    
    } /* loop over gauss points on facet */
    
  /* leave the place as tidy as it was before you came */
  ls->Elem_Sign = old_elem_sign;
  ls->on_sharp_surf = 0;
    
  return(status);
} /* END of routine apply_embedded_bc */  }
                      }
    
                    for ( a=0; a<ei->ielem_dim; a++)
                      {
                        eqn = R_MOMENTUM1 + a;
                        peqn = upd->ep[eqn];
    
                        for(i=0; i<ei->dof[eqn]; i++)
                          {
                            phi_i = bf[eqn]->phi[i];
    
                            res = wt * phi_i * lagrange_mult[a] * sdet * fv->h3;
                            if (pass == 1) lec->R[peqn][i] -= res;
    
                            if ( af->Assemble_Jacobian )
                              {
                                v = LAGR_MULT1 + a;
                                pvar = upd->vp[v];
                                ldof = ( (ac_lm) ? 1 : ei->dof[v]);
    
                                for ( j=0; j<ldof; j++)
                                  {
                                    phi_j = ( (ac_lm) ? 1.0 : bf[v]->phi[j]);
                                    jac = wt * phi_i * phi_j * sdet * fv->h3;
    
                                    if (ac_lm && pass == 2)
                                      {
                                        iAC = ioffset + a;
                                        nu = lookup_active_dof(eqn, i, iconn_fptr);
                                        if ( nu >= 0 ) bAC[iAC][nu] -= jac;
                                      }
                                    else if (!ac_lm && pass == 1)
                                      {
                                        lec->J[peqn][pvar][i][j] -= jac;
                                      }
                                  }
                              }
                          }
                      }
                  }
                  break;
    
    
              } /* switch over BC_NAME */
    
              bcref = bcref->next;
            } /* while (bcref) */
    
          /* equation path dependence terms */
#ifdef COUPLED_FILL
          if( pd->e[R_FILL] && ipass == 0)
    	    {
    	      if(  tran->Fill_Equation == FILL_EQN_EIKONAL )
    		{
    		  assemble_fill_path_dependence();
    		}
    	    }
          if( pd->e[R_MOMENTUM1] )
            {
              err = assemble_momentum_path_dependence(theta, dt, h_elem_avg);
              EH( err, "assemble_momentum_path_dependence");
            }
          if( pd->e[R_PRESSURE] )
            {
    	       err = assemble_continuity_path_dependence(
                 time_value, theta, dt,
                 h_elem_avg, hsquared, hh, dh_dxnode,
                 U_norm, mu_avg, rho_avg, v_avg, dv_dnode);
               EH( err, "assemble_continuity_path_dependence");
            }
    	  if( pd->e[R_ENERGY] )
    	    {
    	      assemble_energy_path_dependence(
    	        time_value, theta, dt,
    		hsquared, hh, dh_dxnode,
    		vcent, dvc_dnode);
    	    }
#endif
    
        }
    
    } /* loop over gauss points on facet */
    
  /* leave the place as tidy as it was before you came */
  ls->Elem_Sign = old_elem_sign;
  ls->on_sharp_surf = 0;
    
  return(status);
} /* END of routine apply_embedded_bc */

