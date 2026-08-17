warp = 0;

q9 = 3.75;
q9 = pow(bass, q9) / pow(2, q9);
q9 = min(q9, 1.0);

q10 = 6.00;
q10 = pow(mid, q10) / pow(2, q10);
q10 = min(q10, 1.0);

q11 = 3.25;
q11 = pow(treb, q11) / pow(2, q11);
q11 = min(q11, 1.0);

//q4 = q9 + q10 - q9 * q10;
q4 = max(q9, q10);
//q4 = pow(q4, 2) * (3.0 - 2.0 * q4); // smoothstep
q4 = pow(q4, 3) * (q4 * (6.0 * q4 - 15.0) + 10.0); // smootherstep
q4 = (0.4 * (1.0 - q4)) + (0.8 * q4);

q8 = q11;
q8 = pow(q8, 2) * (3.0 - 2.0 * q8); // smoothstep
//q8 = pow(q8, 3) * (q8 * (6.0 * q8 - 15.0) + 10.0); // smootherstep
q8 = (0.3 * (1.0 - q8)) + (0.4 * q8);

q12 = q9;
//q12 = pow(q12, 2) * (3.0 - 2.0 * q12); // smoothstep
q12 = pow(q12, 3) * (q12 * (6.0 * q12 - 15.0) + 10.0); // smootherstep

q13 = q11;
q13 = pow(q13, 2) * (3.0 - 2.0 * q13); // smoothstep
//q13 = pow(q13, 3) * (q13 * (6.0 * q13 - 15.0) + 10.0); // smootherstep
q13 = (0.8 * (1.0 - q13)) + (1.0 * q13);

q14 = 16.0;
q14 = pow(min(treb, bass), q14) / pow(2, q14);
q14 = min(q14, 1.0);
q14 = pow(q14, 2) * (3.0 - 2.0 * q14); // smoothstep
//q14 = pow(q14, 3) * (q14 * (6.0 * q14 - 15.0) + 10.0); // smootherstep

q15 = 2.25;
q15 = pow(min(bass, 1.0), q15) / pow(2, q15);

q16 = 3.75;
q16 = pow(min(treb, 1.0), q16) / pow(2, q16);

q17 = max(q16, q15);

//q18 = 1.00;
//q18 = pow(min(mid_att, 1.0), q18) / pow(2, q18);

q22 = 0.025 * bass_att;
q20 = 0.375 + q22;
q23 = 0.005 * bass_att;
q21 = 0.050 + q23;
