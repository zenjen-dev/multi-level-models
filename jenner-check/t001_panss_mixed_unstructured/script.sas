/* Adapted from "SAS Programs/panss sum total.sas".
   Original script begins with:
     PROC IMPORT OUT=WORK.schizchina DATAFILE="C:\Users\jenarriaza\SAS Files\Data\
     original values schiz\sulferaphane panss rev.sav" DBMS=SPSS REPLACE;
   That external, machine-local SPSS file is replaced below with a small
   synthetic dataset shaped like the columns the script actually keeps
   (SubNo2 groupcd W2PANSSSUM W6PANSSSUM W12PANSSSUM W24PANSSSUM SEXCODE
   YearsILLmonths) so the repeated-measures mixed-model logic below —
   unchanged from the original — has something to run against. */

data multidata;
  input SubNo2 groupcd W2PANSSSUM W6PANSSSUM W12PANSSSUM W24PANSSSUM SEXCODE YearsILLmonths;
  datalines;
1  0 78 74 70 66 1 24
2  0 82 80 77 75 0 41
3  0 75 71 69 64 1 12
4  0 90 85 81 79 1 63
5  0 68 66 65 62 0 8
6  0 88 83 80 77 1 30
7  1 80 72 65 60 0 19
8  1 76 68 61 55 1 45
9  1 84 75 68 62 0 27
10 1 71 63 58 52 1 14
11 1 92 81 73 67 0 55
12 1 79 70 63 58 1 22
13 0 73 70 68 65 0 36
14 1 86 76 69 61 1 9
15 0 81 78 75 72 0 48
16 1 77 67 60 54 1 18
;
run;

proc print data=multidata (obs=151);
run;
*univariate set-up for mixed model;
data unidata;
  set multidata;
  array A(4)W2PANSSSUM--W24PANSSSUM;
  subject +1;
  do time=1 to 4;
        pansstot=A(time);
	output;
  end;
drop W2PANSSSUM--W24PANSSSUM;
run;

data unidata;
  set unidata;

run;

****** Model1 -- Unstructured panss total unstructured model  **********;
proc mixed data=unidata method=ml covtest;
  class SubNo2 groupcd time;
  model pansstot= groupcd time  time*groupcd/solution;
  repeated time /subject=SubNo2 type=un r rcorr;
  lsmeans time*groupcd/diffs;
  ods output diffs=groupcdiffs lsmeans=groupcdlsmeans;
  title 'repeated measures panss total unstructured model ';
run;
