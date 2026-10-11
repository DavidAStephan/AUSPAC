function run_gate_g1_iso()
% runs the G1 diagnostic script in its OWN workspace (it is a script and would overwrite the caller's variables), with Dynare's globals.
global M_ options_ oo_ estim_params_ bayestopt_ dataset_ dataset_info estimation_info %#ok<NUSED>
pilot_gate_g1;
end
