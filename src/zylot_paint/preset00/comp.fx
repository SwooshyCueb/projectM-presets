shader_body
{
  ret = tex2D(sampler_main,uv).xyz;
  float3 blur1 = GetBlur2(uv);
  ret *= (.6+.3*sin(uv.x*10+time));
  blur1 = lum(blur1);
  float3 ret2 = tex2D(sampler_main,uv).xyz;
  ret = lerp(blur1,ret,pow(ret,.05+(mid_att)*.03));
  
   float2 uv1 = uv-.5;
   float3 ret1 = tex2D(sampler_main, uv) + GetBlur1(uv)*0;
    
   float2 hor = float2 (.001,0);
   float2 ver = float2 (0,.001);
   float dx = GetPixel (uv-hor) - GetPixel (uv+hor);
   float dy = GetPixel (uv-ver) - GetPixel (uv+ver);    
   float2 dz = float2 (dx,dy);

   uv1 = uv1*0+.5*cos(uv1*1.5+1.6) - 3*dz;
   float dots = saturate(.01/length(uv1));

   ret1 = 0.3*lum(ret1)+dots*ret*(4+(bass+mid)+treb_att);
   ret = ret1;    
}
