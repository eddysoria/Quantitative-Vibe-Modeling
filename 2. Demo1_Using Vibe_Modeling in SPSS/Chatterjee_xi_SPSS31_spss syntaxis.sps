* Chatterjee's xi (temperature_c -> energy_kwh) in native SPSS syntax.
* No Python needed. Works in IBM SPSS Statistics 31.
* Reference: Chatterjee (2021), JASA 116(536), 2009-2022.
* HOW TO RUN: open the dataset, open this file in a NEW syntax window,
* press Ctrl+A and then Run > All.
* Your original dataset is not modified: the work is done on a copy.

SET RNG=MT MTINDEX=2026.

DATASET NAME xi_original WINDOW=ASIS.
DATASET COPY xi_work.
DATASET ACTIVATE xi_work WINDOW=ASIS.

* 1. Keep complete pairs only.
SELECT IF NOT MISSING(temperature_c) AND NOT MISSING(energy_kwh).
EXECUTE.

* 2. Ranks.
*    r_i  = #{j : y_j <= y_i}  -> rank with TIES=HIGH.
*    l_i  = #{j : y_j >= y_i}  -> n - (rank with TIES=LOW) + 1.
RANK VARIABLES=energy_kwh (A) /RANK INTO xi_r /TIES=HIGH /PRINT=NO.
RANK VARIABLES=energy_kwh (A) /RANK INTO xi_ylow /TIES=LOW /PRINT=NO.
RANK VARIABLES=temperature_c (A) /RANK INTO xi_xhigh /TIES=HIGH /PRINT=NO.
RANK VARIABLES=temperature_c (A) /RANK INTO xi_xlow /TIES=LOW /PRINT=NO.

AGGREGATE /OUTFILE=* MODE=ADDVARIABLES /xi_n=N.
COMPUTE xi_l = xi_n - xi_ylow + 1.
COMPUTE xi_lt = xi_l * (xi_n - xi_l).
COMPUTE xi_ytie = (xi_r > xi_ylow).
COMPUTE xi_xtie = (xi_xhigh > xi_xlow).
* Random key to break ties in X.
COMPUTE xi_u = RV.UNIFORM(0,1).
EXECUTE.

* 3. Order by X (ties broken at random) and sum |r_(i+1) - r_i|.
SORT CASES BY temperature_c (A) xi_u (A).
COMPUTE xi_d = 0.
IF ($CASENUM > 1) xi_d = ABS(xi_r - LAG(xi_r)).
EXECUTE.

* 4. Terms of the null variance with ties in Y (Chatterjee, Thm 2.2).
SORT CASES BY xi_r (A).
COMPUTE xi_k = $CASENUM.
COMPUTE xi_v = xi_r.
IF ($CASENUM > 1) xi_v = LAG(xi_v) + xi_r.
COMPUTE xi_ta = (2*xi_n - 2*xi_k + 1) * xi_r**2.
COMPUTE xi_tb = (xi_v + (xi_n - xi_k) * xi_r)**2.
COMPUTE xi_tc = (2*xi_n - 2*xi_k + 1) * xi_r.
EXECUTE.

AGGREGATE /OUTFILE=* MODE=ADDVARIABLES
  /xi_sumd=SUM(xi_d) /xi_den=SUM(xi_lt)
  /xi_suma=SUM(xi_ta) /xi_sumb=SUM(xi_tb) /xi_sumc=SUM(xi_tc)
  /xi_anyy=MAX(xi_ytie) /xi_anyx=MAX(xi_xtie).

* 5. xi, standard error under H0 and one-sided p-value.
COMPUTE xi = 1 - xi_n * xi_sumd / (2 * xi_den).
DO IF (xi_anyy = 0).
  COMPUTE xi_se = SQRT(2 / (5 * xi_n)).
ELSE.
  COMPUTE xi_var = (xi_suma/xi_n**4 - 2*xi_sumb/xi_n**5 + (xi_sumc/xi_n**3)**2)
                   / (xi_den/xi_n**3)**2.
  COMPUTE xi_se = SQRT(xi_var / xi_n).
END IF.
COMPUTE xi_p = CDF.NORMAL(-xi / xi_se, 0, 1).
EXECUTE.

FORMATS xi_n (F8.0) xi xi_se (F10.6) xi_p (E12.4) xi_anyx xi_anyy (F1.0).
VARIABLE LABELS xi_n 'N validos'
  /xi 'xi de Chatterjee (temperature_c -> energy_kwh)'
  /xi_se 'Error tipico bajo H0'
  /xi_p 'p unilateral asintotico'
  /xi_anyx 'Empates en X (1=si)'
  /xi_anyy 'Empates en Y (1=si)'.

TEMPORARY.
SELECT IF ($CASENUM = 1).
SUMMARIZE /TABLES=xi_n xi xi_se xi_p xi_anyx xi_anyy
  /FORMAT=LIST NOCASENUM NOTOTAL
  /TITLE='Coeficiente de correlacion de Chatterjee (xi)'
  /CELLS=NONE.

* 6. Back to your original dataset.
DATASET ACTIVATE xi_original WINDOW=ASIS.
DATASET CLOSE xi_work.
