/* Adapted from "SAS Programs/cgi-I tot glm.sas".
   Original script begins with:
     PROC IMPORT OUT=WORK.autismchina DATAFILE="C:\Users\jenarriaza\SAS Files\
     Data\cgi\OSU r6cr2 all sub.sav" DBMS=SPSS REPLACE;
   That external, machine-local SPSS file is replaced below with a small
   synthetic dataset shaped like the columns the script keeps (SUBNUM
   DRUGCODEN degreeofimprovementV1/V2/V3 IIDscoire) so the GLIMMIX logic
   below (explicit per-effect DDF, a subject-level UN random intercept
   plus a separate _residual_ random statement, and an ilink LSMeans
   display) — unchanged from the original — has something to run against. */

data multidata;
  input SUBNUM DRUGCODEN degreeofimprovementV1 degreeofimprovementV2 degreeofimprovementV3 IIDscoire;
  datalines;
1  0 3 3 2 42
2  0 4 3 3 38
3  0 3 2 2 45
4  0 4 4 3 40
5  0 3 3 3 41
6  0 4 3 2 39
7  1 3 2 1 44
8  1 4 2 1 37
9  1 3 1 1 46
10 1 4 3 1 36
11 1 3 2 2 43
12 1 4 2 1 39
13 0 4 4 4 40
14 1 3 1 1 45
15 0 3 3 3 42
16 1 4 2 2 38
;
run;

proc print data=multidata (obs=100);
run;
*univariate set-up for mixed model;
data unidata;
  set multidata;
  array A(3)degreeofimprovementV1--degreeofimprovementV3;
  subject +1;
  do time=1 to 3;
        cgimprovetotdiff=A(time);
	output;
  end;
drop degreeofimprovementV1--degreeofimprovementV3;
run;

data unidata;
  set unidata;

run;


****** Model1 generalized mixed - unstructured total -measure model  **********;

proc glimmix data=unidata;
  class SUBNUM DRUGCODEN time ;
    /*distribution lognormal transform/DF syntax indicated in MODEL line */
  model cgimprovetotdiff = DRUGCODEN time  time*DRUGCODEN / ddf=89,89,89 solution;
  random intercept / subject=SUBNUM type=un;
  random _residual_;
  lsmeans time*DRUGCODEN/diffs ilink;
    ods output diffs=drugdiffs lsmeans=druglsmeans;
  title 'repeated CGI-Improvement total unstructured model no cov';
run;
