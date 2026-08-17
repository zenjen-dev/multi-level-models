/* Adapted from "SAS Programs/rbs dis over60 persev diff ageclass.sas".
   Original script begins with:
     PROC IMPORT OUT=WORK.autismchina DATAFILE="C:\Users\jenarriaza\SAS Files\
     Data\RBS  r4 60iq_ageclass.sav" DBMS=SPSS REPLACE;
   That external, machine-local SPSS file is replaced below with a small
   synthetic dataset shaped like the columns the script keeps (SUBNUM
   DRUGCODEN Totalbaselineperseverativebehavi/1/2 Perseverativebehaviortotalbaseli
   IIDscoire ageclass) so the three-way ageclass*time*DRUGCODEN interaction
   model below (with its baseline covariate and repeated LSMEANS requests)
   -- unchanged from the original -- has something to run against. */

data multidata;
  input SUBNUM DRUGCODEN Totalbaselineperseverativebehavi Totalbaselineperseverativebehav1 Totalbaselineperseverativebehav2 Perseverativebehaviortotalbaseli IIDscoire ageclass;
  datalines;
1  0 5 4 3 6 41 0
2  0 6 5 4 7 38 1
3  0 4 3 3 5 44 0
4  0 7 6 5 8 39 1
5  0 5 4 4 6 42 0
6  0 6 5 4 7 37 1
7  1 5 3 1 6 45 0
8  1 6 3 1 7 40 1
9  1 4 2 1 5 43 0
10 1 7 4 2 8 36 1
11 1 5 2 1 6 46 0
12 1 6 3 2 7 39 1
13 0 4 4 3 5 41 0
14 1 5 2 0 6 44 1
15 0 6 5 5 7 40 0
16 1 4 2 1 5 38 1
;
run;

proc print data=multidata (obs=45);
run;
*univariate set-up for mixed model;
data unidata;
  set multidata;
  array A(3)Totalbaselineperseverativebehavi--Totalbaselineperseverativebehav2;
  subject +1;
  do time=1 to 3;
        rbspersdiff=A(time);
	output;
  end;
drop Totalbaselineperseverativebehavi--Totalbaselineperseverativebehav2;
run;

data unidata;
  set unidata;

run;



****** Model1 -- Unstructured rbs diff -measure model,  **********;
proc mixed data=unidata method=ml covtest;
  class SUBNUM DRUGCODEN time ageclass;
  model rbspersdiff= Perseverativebehaviortotalbaseli DRUGCODEN time  ageclass time*DRUGCODEN ageclass*DRUGCODEN ageclass*time*DRUGCODEN/solution;
  repeated time /subject=SUBNUM type=un r rcorr;
  lsmeans time*DRUGCODEN/diffs;
  lsmeans time*DRUGCODEN/diffs;
  lsmeans ageclass*DRUGCODEN*time/diffs;
    ods output diffs=drugdiffs lsmeans=druglsmeans;
  title 'repeated measures rbs over60 perserverative behaviors with baseline & ageclass';
run;
