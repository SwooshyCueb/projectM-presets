sampler sampler_fc_vos_logo;
float4 texsize_vos_logo;
shader_body
{
  float3 att_skew = lerp(
    float3(q9, q10, q11),
    lerp(
      float3(bass, mid, treb),
      float3(bass_att, mid_att, treb_att),
      lerp(
        rot_rand1[0].yzx,
        rot_rand4[1].xyz,
        rand_frame.wzx
      )
    ),
    lerp(
      rot_rand2[2].zxy,
      rot_rand3[3].zyx,
      rand_frame.yxw
    )
  );
  float time_skew = time / q30;
  time_skew = lerp(time_skew, abs((frac(time_skew) * q30 * 2) - q30), time / 10000);
  float4 rot_skew = float4(
    -lerp(rot_vf1[0][0], rot_uf1[0][0], att_skew.x),
    lerp(rot_f3[3][2], rot_vf1[2][0], att_skew.z),
    lerp(rot_f2[1][1], rot_vf2[3][1], att_skew.x),
    lerp(rot_f4[2][1], rot_uf3[1][0], att_skew.y)
  ) + time_skew;
  float3 att_boost = float3(bass_att, mid_att, treb_att);
  att_boost = pow(att_boost, 2) * (3.0 - 2.0 * att_boost);
  att_boost = lerp(float3(bass_att, mid_att, treb_att), att_boost / pow(q32, 2.5), q14);
  float2 muv = float2(att_boost.x, att_boost.y) * 2.0 + 5.0;
  muv.x = uv.x - ((0.01 * cos(uv.x * muv.x + rot_skew.x)) + (0.01 * cos(uv.y * muv.x + rot_skew.z))) * 0.5 * (att_boost.z);
  muv.y = uv.y + ((0.01 * sin(uv.x * muv.y + rot_skew.y)) - (0.01 * sin(uv.y * muv.y + rot_skew.w))) * 0.5 * (att_boost.x);
  ret = float3(att_boost.x, att_boost.z, att_boost.y) * 0.05;

  ret = tex2D(sampler_pw_main, muv).xyz + GetBlur2(muv).xyz * ret;

  if (ret.x > 0.9) {
    ret.x = 0.0;
  }
  if (ret.y > 0.9) {
    ret.y = 0.0;
  }
  if (ret.z > 0.9) {
    ret.z = 0.0;
  }

  float2 aspect_vos_logo = texsize_vos_logo.xy * min(texsize_vos_logo.z, texsize_vos_logo.w);
  float2 symb_uv = uv * aspect.xy / aspect_vos_logo;
  symb_uv.y = symb_uv.y + q21;
  symb_uv = ((symb_uv - 0.5) / q20) + 0.5;
  float4 symb = tex2D(sampler_fc_vos_logo, symb_uv);
  //ret = lerp(ret, symb, (symb * q13) * (0.5 * bass));
  //ret = lerp(ret, symb, symb * q13);
  //ret = lerp(ret, symb, symb * (0.5 * bass));
  //ret = lerp(ret, symb, pow(symb * (min(0.5, q13) * bass), (max(1.0, 1.02 * bass_att))));
  //ret = lerp(ret, symb, saturate(pow((symb * 0.25) + (q13 * bass), (max(1.0, 1.02 * bass_att)))));
  symb.xyz = lerp(symb.xyz, symb.xyz * _qa.xyz, lum(symb.xyz));
  symb.w = pow((symb * 0.25) + (0.25 * q13 * bass * symb), (max(1.0, 1.02 * bass_att)));
  ret = lerp(ret, symb.xyz, saturate(symb.w * 2.5));
}
