sampler sampler_fc_vos_logo_heart;
float4 texsize_vos_logo_heart;
shader_body
{
  float4 tint_color = lerp(_qa, _qb, q12);
  ret = tex2D(sampler_main, uv).xyz;
  float3 blur1 = GetBlur2(uv);
  ret *= 0.6;
  ret = lerp(ret, tint_color.xyz, tint_color.w);
  blur1 = lum(blur1);
  ret = lerp(blur1, ret, pow(ret, 0.05 + mid_att * 0.03));

  float2 uv1 = (uv - 0.5) * aspect.xy * 1.5;
  float3 ret1 = tex2D(sampler_main, uv);

  float2 hor = float2(0.001, 0.0);
  float2 ver = float2(0.0, 0.001);
  float dx = GetPixel(uv - hor) - GetPixel(uv + hor);
  float dy = GetPixel(uv - ver) - GetPixel(uv + ver);
  float2 dz = float2(dx, dy);

  uv1 = 0.5 * cos(uv1 * 1.5 + q32) - 3.0 * dz;
  //uv1.y = (uv1.y - 0.005) - (bass_att * 0.005) - (bass_att * 0.025);
  //uv1.x = (uv1.x + 0.105) + (bass_att * 0.025);
  uv1.y = uv1.y - 0.05;
  uv1.x = uv1.x + 0.15;
  float dots = saturate(0.01 / length(uv1));

  ret1 = 0.3 * lum(ret1) + dots * ret * (4.0 + min(((bass + mid) + treb_att) / 2.0, 6.0));

  float2 aspect_vos_logo_heart = texsize_vos_logo_heart.xy * min(texsize_vos_logo_heart.z, texsize_vos_logo_heart.w);
  float2 symb_uv = uv * aspect.xy / aspect_vos_logo_heart;
  symb_uv.y = symb_uv.y + q21;
  symb_uv = ((symb_uv - 0.5) / q20) + 0.5;
  float3 symb = tex2D(sampler_fc_vos_logo_heart, symb_uv).xyz;
  ret1 = lerp(ret1, symb, saturate(symb * q15));

  ret = ret1;
}
