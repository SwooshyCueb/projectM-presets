sampler sampler_fc_vos_logo;
float4 texsize_vos_logo;
shader_body
{
  float3 vals_min = float3(min(bass_att, bass), min(mid_att, mid), min(treb_att, treb));
  float3 vals_max = float3(max(bass_att, bass), max(mid_att, mid), max(treb_att, treb));
  float3 vals_diff = vals_max - vals_min;

  float time_loop = abs(time - 5000);
  float time_loop0 = time_loop - 2500;

  float4 rot_skew02 = float4(
    rot_d1[0][0],
    rot_d1[1][0],
    rot_d2[1][0],
    rot_d2[0][0]
  );

  float4 rot_skew03 = float4(
    rot_d3[0][0],
    rot_d3[1][0],
    rot_d4[1][0],
    rot_d4[0][0]
  );

  float4 rot_skew04 = lerp(rot_skew02, rot_skew03, saturate(vals_diff.y - 1.0));

  float3 att_boost = vals_max;
  float3 att_boost_ss = pow(att_boost, 2) * (3.0 - 2.0 * att_boost);
  att_boost = lerp(att_boost, att_boost_ss
   / pow(q32, 1.5), q14);

  float4 rot_skew = float4(
    frac(time_loop / 24.0) * 24.0 - 12.0,
    frac(time_loop / 17.0) * 17.0 - 08.5,
    frac(time_loop / 13.0) * 13.0 - 06.5,
    frac(time_loop / 29.0) * 29.0 - 14.5
  );

  rot_skew.x = rot_skew.x * max(vals_diff.x, 1.0);
  rot_skew.y = rot_skew.y * max(vals_diff.z, 1.0);

  float2 muv = att_boost.xy * 2.0 + 5.0;
  float4 tuv = float4(
    cos(uv.x * muv.x + rot_skew.x),
    sin(uv.x * muv.y + rot_skew.y),
    cos(uv.y * muv.x + rot_skew.z),
    cos(uv.y * muv.y + rot_skew.w)
  );
  tuv = tuv + rot_skew04;
  tuv = tuv * 0.01;
  muv.x = - (tuv.x + tuv.z);
  muv.y =   (tuv.y - tuv.w);
  muv = uv + muv * 0.5 * att_boost.zx;

  //ret = att_boost.xzy * 0.05;
  ret.x = att_boost.y * 0.075;
  ret.y = att_boost.z * 0.005;
  ret.z = att_boost.x * 0.1;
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
  symb.xyz = lerp(symb.xyz, symb.xyz * _qa.xyz, lum(symb.xyz));
  symb.w = pow((symb * 0.25) + (0.25 * q13 * bass * symb), (max(1.0, 1.02 * bass_att)));
  //ret = 0;
  ret = lerp(ret, symb.xyz, saturate(symb.w * 2.5));
}
