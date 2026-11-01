function L = t0f_legs()
% t0f_legs -- the six live deflators' leg weights, read from the compiled parameters: {name, residual, w}.
global M_
p = @(n) M_.params(strcmp(M_.param_names, n));
L = {'M_NE','res_AU_PI_M_NE',1-p('au_pmne_rho')-p('au_pmne_alpha'); 'M_E','res_AU_PI_M_E',1-p('au_pme_rho')-p('au_pme_alpha'); ...
     'IB','res_AU_PI_IB',1-p('au_rho_pib')-p('au_alpha_pib')-p('au_beta_pib_m'); 'IH','res_AU_PI_IH',1-p('au_rho_pih')-p('au_alpha_pih')-p('au_beta_pih_m'); ...
     'X','res_AU_PI_X',1-p('au_rho_px')-p('au_alpha_px'); 'G','res_AU_PI_G',1-p('au_rho_pg')-p('au_alpha_pg')};
end
