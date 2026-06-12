/* Retain-based approach for insurance coverage gap/overlap episode analysis */
/* Mike Rhoades / SUGI29 method: retain latest coverage date to handle overlaps */
/* Source: utl-Identifying-Gaps-and-Overlaps-insurance-coverage-among-multiple-plan-types-episode-analysis.sas */

%LET FirstDateOfInterest = '01JAN2002'D;
%LET LastDateOfInterest  = '31DEC2002'D;

Data Have(LABEL =
    "Insurance coverage data. One record for each reported period of coverage.");

    INFORMAT PersID 3. PlanType $9.
             PlanStart PlanEnd YYMMDD10.;

    FORMAT PlanStart PlanEnd MMDDYY5.;

    INPUT PersID PlanType PlanStart PlanEnd;

CARDS4;
1 Medicare 2002-01-01 2002-12-31
2 Medicaid 2002-01-01 2002-01-31
2 Medicaid 2002-09-01 2002-11-30
3 Private  2002-01-01 2002-12-31
3 Medicare 2002-10-01 2002-12-31
4 Military 2002-07-01 2002-12-31
5 Private  2002-01-01 2002-10-31
5 Private  2002-10-01 2002-11-30
5 Private  2002-12-01 2002-12-31
6 Private  2002-01-01 2002-08-22
6 Medicaid 2002-11-01 2002-12-31
7 Military 2002-01-01 2002-02-15
7 Private  2002-02-01 2002-06-30
7 Medicaid 2002-09-01 2002-11-30
7 Private  2002-12-15 2002-12-31
7 Private  2002-12-17 2002-12-31
;;;;
run;

DATA want
     (KEEP = PersID DaysCovered DaysUncovered);
     set have;
     by persID;

     RETAIN DaysCovered LatestCoverageDate;

    /* Beginning-of-person processing */
    IF FIRST.PersID THEN DO;
       DaysCovered = 0;
       LatestCoverageDate = .;
    END;

    /* Coverage record processing */
    IF PlanStart > LatestCoverageDate THEN DO;
       DaysCovered = DaysCovered +  (PlanEnd - PlanStart + 1);
    END;

    /* Add additional days since LatestCoverageDate if there are some */
    ELSE IF PlanEnd > LatestCoverageDate THEN DO;
         DaysCovered = DaysCovered +  (PlanEnd - (LatestCoverageDate + 1) + 1);
    END;

    LatestCoverageDate =
    MAX(LatestCoverageDate, PlanEnd);

    /* End-of-record processing */
    IF LAST.PersID THEN DO;
       DaysUncovered = (&LastDateOfInterest - &FirstDateOfInterest + 1) - DaysCovered;
       OUTPUT;
    end;

run;

proc print data=want noobs;
  title "Insurance Coverage Summary: Days Covered and Uncovered per Person (2002)";
run;
