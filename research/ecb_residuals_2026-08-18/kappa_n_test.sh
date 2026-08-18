#!/bin/zsh
# kappa_n_test.sh -- A5 authorized scratch test (register 1.-60): replace the frozen
# h_pac_n_nm employment expectation with the analytical kappa form (the ib/ih machinery),
# measure against the R1-exact benchmark. au_pac.mod NOT modified; scratch copy only.
set -e
cd /Users/davidstephan/Documents/AUSPAC/dynare
cp au_pac.mod au_pac_KPN_SCRATCH.mod
python3 - <<'EOF'
import re
p='au_pac_KPN_SCRATCH.mod'
s=open(p).read()
old=re.search(r'\tpac_expectation_pac_n_nm =  h_pac_n_nm_constant[^\n]*\n', s).group(0)
new=("\tpac_expectation_pac_n_nm =  kappa_pac_n*( (a_n_y*(yhat_nm_dem(-1)/w_qn_nm) "
     "+ a_n_i*i_gap(-1) + a_n_pi*pi_au_gap(-1) + a_n_u*u_gap(-1) + a_n_pop*dln_pop_bar(-1) "
     "+ a_n_rw*(ln_rw_level(-1)/100))/(1-rho_n_aux) - n_hat(-1) );   "
     "// KPN SCRATCH: analytical kappa form (ib/ih machinery) in place of the frozen h-vector\n")
s=s.replace(old,new)
# declare + assign kappa_pac_n next to kappa_pac_ib
s=s.replace("\tkappa_pac_ib\n","\tkappa_pac_ib\n\tkappa_pac_n\n")
s=s.replace("kappa_pac_ib = b0_ib*(1-rho_ib_aux)/(1-(1-b0_ib)*beta_pac*rho_ib_aux);",
            "kappa_pac_ib = b0_ib*(1-rho_ib_aux)/(1-(1-b0_ib)*beta_pac*rho_ib_aux);"
            "\nkappa_pac_n = b0_n*(1-rho_n_aux)/(1-(1-b0_n)*beta_pac*rho_n_aux);   // KPN SCRATCH")
open(p,'w').write(s)
print("scratch mod written")
EOF
diff <(grep -c "" au_pac.mod) <(grep -c "" au_pac_KPN_SCRATCH.mod) || true
