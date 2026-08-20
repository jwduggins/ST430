/*
Authored By: Jonathan W. Duggins
Authored On: 2025-03-17
Authored To: ST 430 Lecture 19 Matrix Operations

Change Logs: 

Modified By: JWD
Modified On: 2025-10-30
Modified To: 1. Update for new lecture sequence/content
             2. Rename to Lecture 17
             
             
*/

/*Eigensystem exploration in SAS*/

ods listing;
proc iml; *Interactive Matrix Language;
  *Create a 4x3 matrix containing my data;
  x = {1 9 -1,
       2 8 -2,
       4 7 -3,
       9 8 6};
  print x;

  *center the columns by subtracting off the mean;
    *the : operator calulates the average and by
     putting it in the "row" position, it applies
     the operator across all rows. Hence, we get
     the column mean;
  xc = x - x[:,];
  print xc;

  *To scale, we need to divide each column by the
   square root of its corrected sum of squares, CSS.;
    **Just like : does the mean, ## does sum of
      squares. Since ## is applied to the centered
      data, it is the CSS. Otherwise you get USS.;
  xs = xc/sqrt(xc[##,]);
  print xs;

  *Now, time to create X'X using the standardized X;
  xtx = t(xs)*xs;
  print xtx; *Note, ones on the diagonal!;

  *invert the matrix using the sweep algorithm;
  inv = sweep(xtx);
  print inv;

  *extract the VIFs;
  vif = vecdiag(inv);
  print vif;

  *compute eigenvalues and vectors;
  call svd(U, svals, v, xs);
  lambda = svals#svals;
  print svals lambda v;

  *compute condition indices;
  ci = sqrt(lambda[1]/lambda);
  print ci;

  *compute variance decomposition proportions;
  pi = (v#v)/lambda/t(vif);
  print pi;

  /*
  Note, the off diagonal values are a little off, due to
  some rounding issues when computing the pi. We can see
  this since one of the pi values is above 1!

  However, this illustrates the process and allows for a
  more detailed level of control/inspection than depending
  on a PROC to do it for you!
  */
quit;
