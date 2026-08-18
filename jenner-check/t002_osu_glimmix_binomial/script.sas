/* Adapted from "SAS Programs/osu r6 all sub num diff bin.sas".
   Original script begins with:
     PROC IMPORT OUT=WORK.autismchina DATAFILE="C:\Users\jenarriaza\SAS Files\
     Data\OSU r6 all sub_ageclass.sav" DBMS=SPSS REPLACE;
   That external, machine-local SPSS file is replaced below with a small
   synthetic dataset shaped like the columns the script keeps (SUBNUM
   DRUGCODEN ageclass numberdiffv1mb numberdiffv2mb numberdiffv3mb
   Baselinenumber) so the binomial-link GLIMMIX logic below — unchanged
   from the original — has something to run against. */

data multidata;
  input SUBNUM DRUGCODEN ageclass numberdiffv1mb numberdiffv2mb numberdiffv3mb Baselinenumber;
  datalines;
1  0 1 0 0 1 0
2  0 1 1 0 0 1
3  0 0 0 1 1 0
4  0 0 1 0 1 1
5  0 1 0 0 0 0
6  0 0 1 1 1 1
7  1 1 0 1 0 0
8  1 0 1 1 1 0
9  1 1 0 0 1 1
10 1 0 1 1 1 1
11 1 1 0 1 1 0
12 1 0 1 0 1 1
13 0 1 1 0 0 0
14 1 0 0 1 0 1
15 0 0 0 1 0 0
16 1 1 1 1 1 1
;
run;

proc print data=multidata (obs=92);
run;
*univariate set-up for mixed model;
data unidata;
  set multidata;
  array A(3)numberdiffv1mb--numberdiffv3mb;
  subject +1;
  do time=1 to 3;
        osunumdiff=A(time);
	output;
  end;
drop numberdiffv1mb--numberdiffv3mb;
run;

data unidata;
  set unidata;

run;


****** Model1 --  osu  diff -measure model,  **********;
proc glimmix data=unidata method=laplace;
  class SUBNUM DRUGCODEN time;
  model osunumdiff = Baselinenumber DRUGCODEN time  time*DRUGCODEN/solution dist=binomial link=logit /*indication of BINOMIAL
distribution, transform goes in this statement */;
  random intercept /subject=SUBNUM type=ar(1);
  lsmeans time*DRUGCODEN/diffs;
ods output diffs=drugdiffs lsmeans=druglsmeans;
  title 'repeated measuresop osu num diff model baseline cov and ageclass';
run;
