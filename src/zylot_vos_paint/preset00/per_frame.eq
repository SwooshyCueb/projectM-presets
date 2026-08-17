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
q4 = (0.4 * (1.0 - q4)) + (0.6 * q4);

q8 = q11;
//q8 = pow(q8, 2) * (3.0 - 2.0 * q8); // smoothstep
q8 = pow(q8, 3) * (q8 * (6.0 * q8 - 15.0) + 10.0); // smootherstep
q8 = (0.2 * (1.0 - q8)) + (0.4 * q8);

q12 = q9;
//q12 = pow(q12, 2) * (3.0 - 2.0 * q12); // smoothstep
q12 = pow(q12, 3) * (q12 * (6.0 * q12 - 15.0) + 10.0); // smootherstep

q13 = q11;
q13 = pow(q13, 2) * (3.0 - 2.0 * q13); // smoothstep
//q13 = pow(q13, 3) * (q13 * (6.0 * q13 - 15.0) + 10.0); // smootherstep
q13 = (0.8 * (1.0 - q13)) + (1.0 * q13);

q14 = 12.0;
q14 = pow(min(treb, bass), q14) / pow(2, q14);
q14 = min(q14, 1.0);
q14 = pow(q14, 2) * (3.0 - 2.0 * q14); // smoothstep
//q14 = pow(q14, 3) * (q14 * (6.0 * q14 - 15.0) + 10.0); // smootherstep

q15 = 1.5;
q15 = pow(max(max(bass_att, bass), treb_att), q15) / pow(2, q15);
q15 = min(q15, 1.0);
//q15 = q15 + q11 - q15 * q11;
//q15 = max(q15, q11);

q16 = 2.0;
q16 = pow(min(bass, 1.0), q16) / pow(2, q16);

q20 = 2.25;
q20 = pow(max(bass_att, bass), q20) / pow(2, q20);
q20 = min(q20, 1.0);
//q20 = pow(q20, 2) * (3.0 - 2.0 * q20); // smoothstep
//q20 = pow(q20, 3) * (q20 * (6.0 * q20 - 15.0) + 10.0); // smootherstep
q21 = 0.225 + 0.005 * q20;
q20 = 0.250 + 0.050 * q20;

