shader_body
{
  float tint_amount1_min = 0.2;
  float tint_amount1_max = 0.6;
  float tint_amount1 = (tint_amount1_min * (1.0 - q9)) + (tint_amount1_max * q9);
  float3 tint_color1 = float3(0.428,0.163,0.518);
  float tint_amount2 = 0.3;
  float3 tint_color2 = float3(0.620,0.780,0.655);
  float3 tint_color = saturate((bass*.5 - _qa) / (_qb - _qa));
  tint_color = pow(tint_color, 3) * (tint_color * (6.0 * tint_color - 15.0) + 10.0);
  tint_color = lerp(_qa, _qb, q10);
  ret = tex2D(sampler_main,uv).xyz;
  float3 blur1 = GetBlur2(uv);
  ret *= 0.6;
  ret = lerp(ret, tint_color, 0.6);
  blur1 = lum(blur1);
  ret = lerp(blur1,ret,pow(ret,.05+(mid_att)*.03));
  float2 uv1 = uv-.5;
  float3 ret1 = tex2D(sampler_main, uv) + GetBlur1(uv)*0;
  float2 hor = float2 (.001,0);
  float2 ver = float2 (0,.001);
  float dx = GetPixel (uv-hor) - GetPixel (uv+hor);
  float dy = GetPixel (uv-ver) - GetPixel (uv+ver);
  float2 dz = float2 (dx,dy);
  uv1 = uv1*0+0.5*cos(uv1*1.5+1.6) - 3*dz;
  float dots = saturate(.01/length(uv1));
  ret1 = 0.3*lum(ret1)+dots*ret*(6+(bass+mid)+treb_att);
  ret = ret1;
}
