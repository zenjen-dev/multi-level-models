/* Adapted from "SAS Programs/matrics composite diff ar.sas".
   Original script begins with:
     PROC IMPORT OUT=WORK.schizchina DATAFILE="C:\Users\jenarriaza\SAS Files\
     Data\sulforaphane matrics compos diff.sav" DBMS=SPSS REPLACE;
   That external, machine-local SPSS file is replaced below with a small
   synthetic dataset shaped like the columns the script keeps (SubNo2
   groupcd YearsILLmonths SEXCODE MATRICSCOMPOSITEW12W2DIFF/W24W2DIFF
   matricsovcompsitew2) so the three chained AR(1)-covariance mixed models
   below (baseline covariate only, then + SEXCODE interaction, then +
   YearsILLmonths) -- unchanged from the original -- have something to
   run against. */

data multidata;
  input SubNo2 groupcd YearsILLmonths SEXCODE MATRICSCOMPOSITEW12W2DIFF MATRICSCOMPOSITEW24W2DIFF matricsovcompsitew2;
  datalines;
1  0 24 1  3  5 34
2  0 41 0  1  2 38
3  0 12 1  4  6 31
4  0 63 1  0  1 36
5  0 8  0  5  7 40
6  0 30 1  2  3 35
7  1 19 0  6  9 29
8  1 45 1  4  7 32
9  1 27 0  7 10 27
10 1 14 1  5  8 30
11 1 55 0  8 12 26
12 1 22 1  6  9 28
13 0 36 0  2  4 37
14 1 9  1  9 13 25
15 0 48 0  1  3 39
16 1 18 1  7 11 27
;
run;

proc print data=multidata (obs=120);
run;
*univariate set-up for mixed model;
data unidata;
  set multidata;
  array A(2)MATRICSCOMPOSITEW12W2DIFF--MATRICSCOMPOSITEW24W2DIFF;
  subject +1;
  do time=1 to 2;
        compdiff=A(time);
	output;
  end;
drop MATRICSCOMPOSITEW12W2DIFF--MATRICSCOMPOSITEW24W2DIFF ;
run;

data unidata;
  set unidata;

run;

****** Model1 --  bh comidff total  diff with bas cov,  **********;
proc mixed data=unidata method=ml;
  class  SubNo2 groupcd time;
  model compdiff= matricsovcompsitew2 groupcd time  time*groupcd/solution;
  repeated time /subject=SubNo2 type=ar(1) r rcorr;
  lsmeans time*groupcd/diffs;
  ods output diffs=groupcdiffs lsmeans=groupcdlsmeans;
  title 'repeated measure   matrics comp diff baseline cov ';
run;
title;

****** Model1 --  matrics comp diff with sex with bas cov  model,  **********;
proc mixed data=unidata method=ml;
  class  SubNo2 groupcd time SEXCODE;
  model compdiff= matricsovcompsitew2 groupcd time SEXCODE  groupcd*SEXCODE  time*groupcd SEXCODE*time*groupcd/solution;
  repeated time /subject=SubNo2 type=ar(1) r rcorr;
  lsmeans time*groupcd/diffs;
  lsmeans  SEXCODE*time*groupcd/diffs;
    ods output diffs=groupcdiffs lsmeans=groupcdlsmeans;
  title 'repeated measure matric comp diff with sex with bas cov';
run;
title;


****** Model1 matrics   comp diff  with bas cov and years of ill cov -- ,  **********;
proc mixed data=unidata method=ml covtest;
  class SubNo2 groupcd time;
  model compdiff= matricsovcompsitew2 YearsILLmonths groupcd time  time*groupcd/solution;
  repeated time /subject=SubNo2 type=ar(1) r rcorr;
  lsmeans time*groupcd/diffs;
	ods output diffs=groupcdiffs lsmeans=groupcdlsmeans;
  title 'repeated measures matrcis comp diff with bas cov and years ill cov';
run;
title;
