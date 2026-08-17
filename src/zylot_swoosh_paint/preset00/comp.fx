sampler sampler_fc_swooshzone_symbol;
float4 texsize_swooshzone_symbol;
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
  float dots = saturate(0.01 / length(uv1));

  ret1 = 0.3 * lum(ret1) + dots * ret * (5.0 + min(((bass + mid) + treb_att) / 3.5, 5.0));

  float2 aspect_swooshzone_symbol = texsize_swooshzone_symbol.xy * min(texsize_swooshzone_symbol.z, texsize_swooshzone_symbol.w);
  float2 symb_uv = uv * aspect.xy / aspect_swooshzone_symbol;
  symb_uv.y = symb_uv.y + q21;
  symb_uv = ((symb_uv - 0.5) / q20) + 0.5;
  float3 symb = tex2D(sampler_fc_swooshzone_symbol, symb_uv).xyz;
  float symb_bias = 3.0;
  symb_bias = pow(mid_att, symb_bias) / pow(2, symb_bias);
  symb_bias = min(-q15, 0.0) * 1.5 * (abs(q12) + abs(tint_color.w)) * abs(symb_bias);
  float3 ret2 = lerp(ret1, symb, symb_bias);
  symb_bias = min(symb_bias + 1.0, 0.0);
  ret1 = lerp(ret1, ret2, saturate(symb * 10000000));
  ret1 = lerp(ret1, symb, saturate(saturate(symb * max((max(1.0, q13) * bass), 0.0))) + symb_bias);

  ret = ret1;
}
