warp = 0;
q9 = samples;
q11 = 2;
q10 = pow(bass, q11);
q10 = q10/pow(2, q11);
monitor = q10;
q10 = min(q10, 1.0);
// smoothstep
//q10 = pow(q10, 2) * (3.0 - 2.0 * q10);
// smootherstep
q10 = pow(q10, 3) * (q10 * (6.0 * q10 - 15.0) + 10.0);
q12 = max(bass, mid);
