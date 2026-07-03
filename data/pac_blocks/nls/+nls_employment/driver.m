%
% Status : main Dynare file
%
% Warning : this file is generated automatically by Dynare
%           from model file (.mod)

clearvars -global
clear_persistent_variables(fileparts(which('dynare')), false)
tic0 = tic;
% Define global variables.
global M_ options_ oo_ estim_params_ bayestopt_ dataset_ dataset_info estimation_info
options_ = [];
M_.fname = 'nls_employment';
M_.dynare_version = '7.0';
oo_.dynare_version = '7.0';
options_.dynare_version = '7.0';
%
% Some global variables initialization
%
global_initialization;
M_.exo_names = cell(7,1);
M_.exo_names_tex = cell(7,1);
M_.exo_names_long = cell(7,1);
M_.exo_names(1) = {'e_zn'};
M_.exo_names_tex(1) = {'e\_zn'};
M_.exo_names_long(1) = {'e_zn'};
M_.exo_names(2) = {'e_xn'};
M_.exo_names_tex(2) = {'e\_xn'};
M_.exo_names_long(2) = {'e_xn'};
M_.exo_names(3) = {'pvgap'};
M_.exo_names_tex(3) = {'pvgap'};
M_.exo_names_long(3) = {'pvgap'};
M_.exo_names(4) = {'dq'};
M_.exo_names_tex(4) = {'dq'};
M_.exo_names_long(4) = {'dq'};
M_.exo_names(5) = {'d20q2'};
M_.exo_names_tex(5) = {'d20q2'};
M_.exo_names_long(5) = {'d20q2'};
M_.exo_names(6) = {'d20q3'};
M_.exo_names_tex(6) = {'d20q3'};
M_.exo_names_long(6) = {'d20q3'};
M_.exo_names(7) = {'cst'};
M_.exo_names_tex(7) = {'cst'};
M_.exo_names_long(7) = {'cst'};
M_.endo_names = cell(9,1);
M_.endo_names_tex = cell(9,1);
M_.endo_names_long = cell(9,1);
M_.endo_names(1) = {'zn'};
M_.endo_names_tex(1) = {'zn'};
M_.endo_names_long(1) = {'zn'};
M_.endo_names(2) = {'xn'};
M_.endo_names_tex(2) = {'xn'};
M_.endo_names_long(2) = {'xn'};
M_.endo_names(3) = {'AUX_DIFF_11'};
M_.endo_names_tex(3) = {'AUX\_DIFF\_11'};
M_.endo_names_long(3) = {'AUX_DIFF_11'};
M_.endo_names(4) = {'AUX_DIFF_LAG_9'};
M_.endo_names_tex(4) = {'AUX\_DIFF\_LAG\_9'};
M_.endo_names_long(4) = {'AUX_DIFF_LAG_9'};
M_.endo_names(5) = {'AUX_DIFF_20'};
M_.endo_names_tex(5) = {'AUX\_DIFF\_20'};
M_.endo_names_long(5) = {'AUX_DIFF_20'};
M_.endo_names(6) = {'AUX_DIFF_LAG_23'};
M_.endo_names_tex(6) = {'AUX\_DIFF\_LAG\_23'};
M_.endo_names_long(6) = {'AUX_DIFF_LAG_23'};
M_.endo_names(7) = {'AUX_DIFF_LAG_32'};
M_.endo_names_tex(7) = {'AUX\_DIFF\_LAG\_32'};
M_.endo_names_long(7) = {'AUX_DIFF_LAG_32'};
M_.endo_names(8) = {'AUX_DIFF_LAG_38'};
M_.endo_names_tex(8) = {'AUX\_DIFF\_LAG\_38'};
M_.endo_names_long(8) = {'AUX_DIFF_LAG_38'};
M_.endo_names(9) = {'pac_expectation_pac_n'};
M_.endo_names_tex(9) = {'pac\_expectation\_pac\_n'};
M_.endo_names_long(9) = {'pac_expectation_pac_n'};
M_.endo_partitions = struct();
M_.param_names = cell(15,1);
M_.param_names_tex = cell(15,1);
M_.param_names_long = cell(15,1);
M_.param_names(1) = {'b0_n'};
M_.param_names_tex(1) = {'b0\_n'};
M_.param_names_long(1) = {'b0_n'};
M_.param_names(2) = {'b1_n'};
M_.param_names_tex(2) = {'b1\_n'};
M_.param_names_long(2) = {'b1_n'};
M_.param_names(3) = {'b2_n'};
M_.param_names_tex(3) = {'b2\_n'};
M_.param_names_long(3) = {'b2_n'};
M_.param_names(4) = {'b3_n'};
M_.param_names_tex(4) = {'b3\_n'};
M_.param_names_long(4) = {'b3_n'};
M_.param_names(5) = {'b4_n'};
M_.param_names_tex(5) = {'b4\_n'};
M_.param_names_long(5) = {'b4_n'};
M_.param_names(6) = {'g2_n'};
M_.param_names_tex(6) = {'g2\_n'};
M_.param_names_long(6) = {'g2_n'};
M_.param_names(7) = {'g3_n'};
M_.param_names_tex(7) = {'g3\_n'};
M_.param_names_long(7) = {'g3_n'};
M_.param_names(8) = {'c0_n'};
M_.param_names_tex(8) = {'c0\_n'};
M_.param_names_long(8) = {'c0_n'};
M_.param_names(9) = {'cpv_n'};
M_.param_names_tex(9) = {'cpv\_n'};
M_.param_names_long(9) = {'cpv_n'};
M_.param_names(10) = {'rho_xn'};
M_.param_names_tex(10) = {'rho\_xn'};
M_.param_names_long(10) = {'rho_xn'};
M_.param_names(11) = {'cc_xn'};
M_.param_names_tex(11) = {'cc\_xn'};
M_.param_names_long(11) = {'cc_xn'};
M_.param_names(12) = {'beta_pac'};
M_.param_names_tex(12) = {'beta\_pac'};
M_.param_names_long(12) = {'beta_pac'};
M_.param_names(13) = {'pac_n_pac_growth_neutrality_correction'};
M_.param_names_tex(13) = {'pac\_n\_pac\_growth\_neutrality\_correction'};
M_.param_names_long(13) = {'pac_n_pac_growth_neutrality_correction'};
M_.param_names(14) = {'h_pac_n_constant'};
M_.param_names_tex(14) = {'h\_pac\_n\_constant'};
M_.param_names_long(14) = {'h_pac_n_constant'};
M_.param_names(15) = {'h_pac_n_var_AUX_DIFF_11_lag_1'};
M_.param_names_tex(15) = {'h\_pac\_n\_var\_AUX\_DIFF\_11\_lag\_1'};
M_.param_names_long(15) = {'h_pac_n_var_AUX_DIFF_11_lag_1'};
M_.param_partitions = struct();
M_.exo_det_nbr = 0;
M_.exo_nbr = 7;
M_.endo_nbr = 9;
M_.param_nbr = 15;
M_.orig_endo_nbr = 2;
M_.aux_vars(1).endo_index = 3;
M_.aux_vars(1).type = 8;
M_.aux_vars(1).orig_index = 2;
M_.aux_vars(1).orig_lead_lag = 0;
M_.aux_vars(1).orig_expr = 'diff(xn)';
M_.aux_vars(2).endo_index = 4;
M_.aux_vars(2).type = 9;
M_.aux_vars(2).orig_index = 3;
M_.aux_vars(2).orig_lead_lag = -1;
M_.aux_vars(2).orig_expr = 'diff(xn(-1))';
M_.aux_vars(3).endo_index = 5;
M_.aux_vars(3).type = 8;
M_.aux_vars(3).orig_index = 1;
M_.aux_vars(3).orig_lead_lag = 0;
M_.aux_vars(3).orig_expr = 'diff(zn)';
M_.aux_vars(4).endo_index = 6;
M_.aux_vars(4).type = 9;
M_.aux_vars(4).orig_index = 5;
M_.aux_vars(4).orig_lead_lag = -1;
M_.aux_vars(4).orig_expr = 'diff(zn(-1))';
M_.aux_vars(5).endo_index = 7;
M_.aux_vars(5).type = 9;
M_.aux_vars(5).orig_index = 6;
M_.aux_vars(5).orig_lead_lag = -1;
M_.aux_vars(5).orig_expr = 'diff(zn(-2))';
M_.aux_vars(6).endo_index = 8;
M_.aux_vars(6).type = 9;
M_.aux_vars(6).orig_index = 7;
M_.aux_vars(6).orig_lead_lag = -1;
M_.aux_vars(6).orig_expr = 'diff(zn(-3))';
M_.aux_vars(7).endo_index = 9;
M_.aux_vars(7).type = 12;
M_.aux_vars(7).orig_expr = 'AUX_DIFF_LAG_9*pac_n_pac_growth_neutrality_correction+h_pac_n_constant+AUX_DIFF_11(-1)*h_pac_n_var_AUX_DIFF_11_lag_1';
M_.heterogeneity_aggregates = {
};
M_.var.aux_n.model_name = 'aux_n';
M_.var.aux_n.structural = false;
M_.var.aux_n.eqtags = {'eq_xn'; };
M_.var.aux_n.eqn = [1 ];
M_.var.aux_n.lhs = [3 ];
M_.var.aux_n.max_lag = [1 ];
M_.var.aux_n.diff = [true ];
M_.var.aux_n.nonstationary = M_.var.aux_n.diff;
M_.var.aux_n.orig_diff_var = [2 ];
M_.var.aux_n.rhs.vars_at_eq{1}.var = [4 ];
M_.var.aux_n.rhs.vars_at_eq{1}.lag = [0 ];
M_.pac.pac_n.auxiliary_model_name = 'aux_n';
M_.pac.pac_n.discount_index = 12;
M_.pac.pac_n.growth_str = 'diff(xn(-1))';
M_.pac.pac_n.growth_linear_comb(1).exo_id = 0;
M_.pac.pac_n.growth_linear_comb(1).endo_id = 4;
M_.pac.pac_n.growth_linear_comb(1).lag = 0;
M_.pac.pac_n.growth_linear_comb(1).param_id = 0;
M_.pac.pac_n.growth_linear_comb(1).constant = 1;
M_.pac.pac_n.h_param_indices = [14 15 ];
M_.pac.pac_n.aux_id = 9;
M_.pac.pac_n.eq_name = 'eq_pac_n';
M_.pac.pac_n.growth_neutrality_param_index = 13;
M_.pac.pac_n.auxiliary_model_type = 'var';
M_.pac.pac_n.kind = '';
M_.pac.pac_n.lhs_var = 5;
M_.pac.pac_n.ec.params = 1;
M_.pac.pac_n.ec.vars = [2 1 ];
M_.pac.pac_n.ec.istarget = [true false ];
M_.pac.pac_n.ec.scale = [1 -1 ];
M_.pac.pac_n.ec.isendo = [true true ];
M_.pac.pac_n.ar.params = [2 3 4 ];
M_.pac.pac_n.ar.vars = [6 7 8 ];
M_.pac.pac_n.ar.lags = [0 0 0 ];
M_.pac.pac_n.max_lag = 3;
M_.pac.pac_n.additive.params = [NaN 8 7 6 5 9 ];
M_.pac.pac_n.additive.vars = [1 7 6 5 4 3 ];
M_.pac.pac_n.additive.isendo = [false false false false false false ];
M_.pac.pac_n.additive.lags = [0 0 0 0 0 0 ];
M_.pac.pac_n.additive.scaling_factor = [1 1 1 1 1 1 ];
M_.database = {};
M_.Sigma_e = zeros(7, 7);
M_.Correlation_matrix = eye(7, 7);
M_.Skew_e = zeros(0, 4);
M_.H = 0;
M_.Correlation_matrix_ME = 1;
M_.sigma_e_is_diagonal = true;
M_.det_shocks = struct([]);
M_.surprise_shocks = struct([]);
M_.learnt_shocks = struct([]);
M_.learnt_endval = struct([]);
M_.shock_paths = struct([]);
M_.heteroskedastic_shocks.Qvalue_orig = struct([]);
M_.heteroskedastic_shocks.Qscale_orig = struct([]);
M_.matched_irfs = {};
M_.matched_irfs_weights = {};
M_.perfect_foresight_controlled_paths = struct([]);
options_.linear = false;
options_.block = false;
options_.bytecode = false;
options_.use_dll = false;
options_.ramsey_policy = false;
options_.discretionary_policy = false;
M_.nonzero_hessian_eqs = [];
M_.hessian_eq_zero = isempty(M_.nonzero_hessian_eqs);
M_.eq_nbr = 9;
M_.ramsey_orig_eq_nbr = 0;
M_.ramsey_orig_endo_nbr = 0;
M_.set_auxiliary_variables = exist(['./+' M_.fname '/set_auxiliary_variables.m'], 'file') == 2;
M_.epilogue_names = {};
M_.epilogue_var_list_ = {};
M_.orig_maximum_endo_lag = 3;
M_.orig_maximum_endo_lead = 0;
M_.orig_maximum_exo_lag = 0;
M_.orig_maximum_exo_lead = 0;
M_.orig_maximum_exo_det_lag = 0;
M_.orig_maximum_exo_det_lead = 0;
M_.orig_maximum_lag = 3;
M_.orig_maximum_lead = 0;
M_.orig_maximum_lag_with_diffs_expanded = 4;
M_.lead_lag_incidence = [
 1 7;
 2 8;
 3 9;
 0 10;
 4 11;
 5 12;
 6 13;
 0 14;
 0 15;]';
M_.nstatic = 3;
M_.nfwrd   = 0;
M_.npred   = 6;
M_.nboth   = 0;
M_.nsfwrd   = 0;
M_.nspred   = 6;
M_.ndynamic   = 6;
M_.dynamic_tmp_nbr = [0; 0; 0; 0; ];
M_.equations_tags = {
  1 , 'name' , 'eq_xn' ;
  2 , 'name' , 'eq_pac_n' ;
};
M_.mapping.zn.eqidx = [2 5 6 7 8 ];
M_.mapping.xn.eqidx = [1 2 3 4 9 ];
M_.mapping.e_zn.eqidx = [2 ];
M_.mapping.e_xn.eqidx = [1 ];
M_.mapping.pvgap.eqidx = [2 ];
M_.mapping.dq.eqidx = [2 ];
M_.mapping.d20q2.eqidx = [2 ];
M_.mapping.d20q3.eqidx = [2 ];
M_.mapping.cst.eqidx = [2 ];
M_.mapping.pac_expectation_pac_n.eqidx = [2 9 ];
M_.static_and_dynamic_models_differ = false;
M_.has_external_function = false;
M_.block_structure.time_recursive = true;
M_.block_structure.block(1).Simulation_Type = 1;
M_.block_structure.block(1).endo_nbr = 9;
M_.block_structure.block(1).mfs = 9;
M_.block_structure.block(1).equation = [ 4 6 7 8 9 2 1 5 3];
M_.block_structure.block(1).variable = [ 4 6 7 8 9 5 3 1 2];
M_.block_structure.block(1).is_linear = true;
M_.block_structure.block(1).bytecode_jacob_cols_to_sparse = [2 3 6 7 8 9 10 11 12 13 14 15 16 17 18 ];
M_.block_structure.block(1).g1_sparse_rowval = int32([]);
M_.block_structure.block(1).g1_sparse_colval = int32([]);
M_.block_structure.block(1).g1_sparse_colptr = int32([]);
M_.block_structure.variable_reordered = [ 4 6 7 8 9 5 3 1 2];
M_.block_structure.equation_reordered = [ 4 6 7 8 9 2 1 5 3];
M_.block_structure.incidence(1).lead_lag = -1;
M_.block_structure.incidence(1).sparse_IM = [
 2 1;
 2 2;
 3 2;
 4 3;
 5 1;
 6 5;
 7 6;
 8 7;
 9 3;
];
M_.block_structure.incidence(2).lead_lag = 0;
M_.block_structure.incidence(2).sparse_IM = [
 1 3;
 1 4;
 2 5;
 2 6;
 2 7;
 2 8;
 2 9;
 3 2;
 3 3;
 4 4;
 5 1;
 5 5;
 6 6;
 7 7;
 8 8;
 9 4;
 9 9;
];
M_.block_structure.dyn_tmp_nbr = 0;
M_.maximum_lag = 1;
M_.maximum_lead = 0;
M_.maximum_endo_lag = 1;
M_.maximum_endo_lead = 0;
[~, ~, M_.state_var] = set_state_space(struct(), M_);
oo_.steady_state = zeros(9, 1);
M_.maximum_exo_lag = 0;
M_.maximum_exo_lead = 0;
oo_.exo_steady_state = zeros(7, 1);
M_.params = NaN(15, 1);
M_.endo_trends = struct('deflator', cell(9, 1), 'log_deflator', cell(9, 1), 'growth_factor', cell(9, 1), 'log_growth_factor', cell(9, 1));
M_.dynamic_g1_sparse_rowval = int32([2 5 2 3 4 9 6 7 8 5 3 1 3 1 4 9 2 5 2 6 2 7 2 8 2 9 2 1 2 2 2 2 2 ]);
M_.dynamic_g1_sparse_colval = int32([1 1 2 2 3 3 5 6 7 10 11 12 12 13 13 13 14 14 15 15 16 16 17 17 18 18 28 29 30 31 32 33 34 ]);
M_.dynamic_g1_sparse_colptr = int32([1 3 5 7 7 8 9 10 10 10 11 12 14 17 19 21 23 25 27 27 27 27 27 27 27 27 27 27 28 29 30 31 32 33 34 ]);
M_.dynamic_g2_sparse_indices = int32([]);
M_.lhs = {
'AUX_DIFF_11'; 
'AUX_DIFF_20'; 
'AUX_DIFF_11'; 
'AUX_DIFF_LAG_9'; 
'AUX_DIFF_20'; 
'AUX_DIFF_LAG_23'; 
'AUX_DIFF_LAG_32'; 
'AUX_DIFF_LAG_38'; 
'pac_expectation_pac_n'; 
};
M_.dynamic_mcp_equations_reordering = [1; 2; 3; 4; 5; 6; 7; 8; 9; ];
M_.static_tmp_nbr = [0; 0; 0; 0; ];
M_.static_g1_sparse_rowval = int32([2 2 1 3 4 9 1 4 9 2 5 6 2 6 7 2 7 8 2 8 2 9 ]);
M_.static_g1_sparse_colval = int32([1 2 3 3 3 3 4 4 4 5 5 5 6 6 6 7 7 7 8 8 9 9 ]);
M_.static_g1_sparse_colptr = int32([1 2 3 7 10 13 16 19 21 23 ]);
M_.static_mcp_equations_reordering = [1; 2; 3; 4; 5; 6; 7; 8; 9; ];
M_.params(1) = 0.5034;
b0_n = M_.params(1);
M_.params(2) = 0.2391;
b1_n = M_.params(2);
M_.params(3) = 0.0025;
b2_n = M_.params(3);
M_.params(4) = 0.0234;
b3_n = M_.params(4);
M_.params(5) = (-0.0236);
b4_n = M_.params(5);
M_.params(6) = (-4.4373);
g2_n = M_.params(6);
M_.params(7) = 1.8749;
g3_n = M_.params(7);
M_.params(8) = 0.0052;
c0_n = M_.params(8);
M_.params(9) = 1.0;
cpv_n = M_.params(9);
M_.params(10) = 0.0;
rho_xn = M_.params(10);
M_.params(11) = 0.0;
cc_xn = M_.params(11);
M_.params(12) = 0.98;
beta_pac = M_.params(12);


oo_.time = toc(tic0);
disp(['Total computing time : ' dynsec2hms(oo_.time) ]);
if ~exist([M_.dname filesep 'Output'],'dir')
    mkdir(M_.dname,'Output');
end
save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'oo_', 'M_', 'options_');
if exist('estim_params_', 'var') == 1
  save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'estim_params_', '-append');
end
if exist('bayestopt_', 'var') == 1
  save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'bayestopt_', '-append');
end
if exist('dataset_', 'var') == 1
  save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'dataset_', '-append');
end
if exist('estimation_info', 'var') == 1
  save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'estimation_info', '-append');
end
if exist('dataset_info', 'var') == 1
  save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'dataset_info', '-append');
end
if exist('oo_recursive_', 'var') == 1
  save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'oo_recursive_', '-append');
end
if exist('options_mom_', 'var') == 1
  save([M_.dname filesep 'Output' filesep 'nls_employment_results.mat'], 'options_mom_', '-append');
end
disp('Note: 1 warning(s) encountered in the preprocessor')
if ~isempty(lastwarn)
  disp('Note: warning(s) encountered in MATLAB/Octave code')
end
