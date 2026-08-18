/* Adapted from "SAS Programs/matrics reasonps diff with sitecode.sas".
   Original script begins with:
     PROC IMPORT OUT=WORK.schizchina DATAFILE="C:\Users\jenarriaza\SAS Files\
     Data\ovschiz\sulforaphane matrics  reasonips diff r1.sav" DBMS=SPSS REPLACE;
   That external, machine-local SPSS file is replaced below with a small
   synthetic multi-site dataset shaped like the columns the script keeps
   (SubNo2 groupcd YearsILLmonths sitecode MATRICSREASONPSW12W2DIFF
   MATRICSREASONPSW24W2DIFF W2MCCBReasoningandProblem) so the two-model
   mixed-model logic below (group*time, then site*group*time) — unchanged
   from the original — has something to run against. */

data multidata;
  input SubNo2 groupcd YearsILLmonths sitecode MATRICSREASONPSW12W2DIFF MATRICSREASONPSW24W2DIFF W2MCCBReasoningandProblem;
  datalines;
1  0 24 1  3  5 38
2  0 41 1  1  2 42
3  0 12 2  4  6 35
4  0 63 2  0  1 40
5  0 8  1  5  7 44
6  0 30 2  2  3 39
7  1 19 1  6  9 33
8  1 45 1  4  7 36
9  1 27 2  7 10 31
10 1 14 2  5  8 34
11 1 55 1  8 12 30
12 1 22 2  6  9 32
13 0 36 1  2  4 41
14 1 9  2  9 13 29
15 0 48 1  1  3 43
16 1 18 2  7 11 31
;
run;

proc print data=multidata (obs=151);
run;
*univariate set-up for mixed model;
data unidata;
  set multidata;
  array A(2)MATRICSREASONPSW12W2DIFF--MATRICSREASONPSW24W2DIFF;
  subject +1;
  do time=1 to 2;
        reasonpsdiff=A(time);
	output;
  end;
drop  MATRICSREASONPSW12W2DIFF--MATRICSREASONPSW24W2DIFF;
run;

data unidata;
  set unidata;

run;

****** Model1 -- Unstructured matrics reasonps total  diff with bas cov,  **********;
proc mixed data=unidata method=ml;
  class  SubNo2 groupcd time;
  model reasonpsdiff = W2MCCBReasoningandProblem  groupcd time  time*groupcd/solution;
  repeated time /subject=SubNo2 type=un r rcorr;
  lsmeans time*groupcd/diffs;
  ods output diffs=groupcdiffs lsmeans=groupcdlsmeans;
  title 'repeated measure   matrics reasonps diff  with baseline cov ';
run;
title;

****** Model1 -- Unstructur  matrics reasonps diff with site  codee with bas cov  model,  **********;
proc mixed data=unidata method=ml;
  class  SubNo2 groupcd time sitecode;
  model reasonpsdiff = W2MCCBReasoningandProblem groupcd time sitecode  groupcd*sitecode  time*groupcd sitecode*time*groupcd/solution;
  repeated time /subject=SubNo2 type=un r rcorr;
  lsmeans time*groupcd/diffs;
  lsmeans  sitecode*time*groupcd/diffs;
    ods output diffs=groupcdiffs lsmeans=groupcdlsmeans;
  title 'repeated measure matric reasonps diff with site code with bas cov';
run;
title;
