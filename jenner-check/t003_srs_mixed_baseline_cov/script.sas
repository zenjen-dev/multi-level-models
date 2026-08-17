/* Adapted from "SAS Programs/srs r4 communion diff baseline.sas".
   Original script begins with:
     PROC IMPORT OUT=WORK.autismchina DATAFILE="C:\Users\jenarriaza\SAS Files\
     Data\SRS-2 r4 noid-ageclass r2.sav" DBMS=SPSS REPLACE;
   That external, machine-local SPSS file is replaced below with a small
   synthetic dataset shaped like the columns the script keeps (SUBNUM
   DRUGCODEN SRS2CommuniondiffV1MBAS/V2MBAS/V3MBAS BASELINESRS2Communion)
   so the baseline-covariate mixed-model logic below — unchanged from the
   original — has something to run against. */

data multidata;
  input SUBNUM DRUGCODEN SRS2CommuniondiffV1MBAS SRS2CommuniondiffV2MBAS SRS2CommuniondiffV3MBAS BASELINESRS2Communion;
  datalines;
1  0 -2  -3  -5  18
2  0 -1   0  -2  22
3  0 -4  -6  -8  15
4  0  0  -1  -3  20
5  0 -3  -4  -6  17
6  0 -1  -2  -2  19
7  1 -6  -9 -12  16
8  1 -5  -8 -10  21
9  1 -3  -6  -9  14
10 1 -7 -10 -13  23
11 1 -2  -5  -7  18
12 1 -4  -7 -11  20
13 0  1   0  -1  24
14 1 -5  -9 -12  15
15 0 -2  -3  -3  19
16 1 -6  -8 -10  17
;
run;

proc print data=multidata (obs=92);
run;
*univariate set-up for mixed model;
data unidata;
  set multidata;
  array A(3)SRS2CommuniondiffV1MBAS--SRS2CommuniondiffV3MBAS;
  subject +1;
  do time=1 to 3;
        srscommudiff=A(time);
	output;
  end;
drop SRS2CommuniondiffV1MBAS--SRS2CommuniondiffV3MBAS;
run;

data unidata;
  set unidata;

run;


****** Model1 -- Unstructured srs  diff -measure model,  **********;
proc mixed data=unidata method=ml covtest;
  class SUBNUM DRUGCODEN time;
  model srscommudiff= BASELINESRS2Communion DRUGCODEN time  time*DRUGCODEN/solution;
  repeated time /subject=SUBNUM type=un r rcorr;
  lsmeans time*DRUGCODEN/diffs;
    ods output diffs=drugdiffs lsmeans=druglsmeans;
  title 'repeated measuresop  srs communion diff  unstructured model baseline  cov';
run;
