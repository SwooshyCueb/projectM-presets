mov1 = q1;
RotMode = q3;
burst = q10;
copies = q14;
copy = (instance%copies)/copies;
k1 = int(instance/copies)*copies/num_inst;
k1 = int(k1*burst)/burst+k1/burst;

mov1 = mov1 + k1 -copy*q2;//dt
mov1 = mov1 - int(mov1);

RotMode = RotMode - copy*q4;
rota = mov1 * RotMode*q5*2 ;
mov1 = mov1*(1-RotMode) + RotMode*(.5+.025*k1);

mov1 = pow(mov1,.9); //Schneller bei t=0;

Tht = sin(k1*k1*123.2)*(.2 + RotMode*.0);
Phi = k1*1613.3+rota;
v0 = (1.0 + .3*cos(k1*13234.7))*q5;

z0 = q18/q5; //proximity

t0 = .4;
spur = (mov1-t0) * above(mov1-t0,0)*q15 ;
py = spur*sin(copy*6.28);
px = spur*cos(copy*6.28);

fov = z0*2; //kein vol hier, sonst y-skal daneben
ox = (mov1-q19)*v0*sin(Tht) * cos(Phi); //### -.5 bis .5
oy = mov1*v0*(1-mov1)*cos(2*Tht) -.25;
oz = mov1*v0*sin(Tht)*sin(Phi); 

ox = ox +  (k1-.5)*q17 +px; 
oy = oy -py;
oz = oz +py*3;

//flim = below(((ox+oy+oz)*800)%32,q13-.1); //ctrl
//flim = q13/(((ox+oy+oz)*600)%16+1); //ctrl
rad = .025*z0/(oz+z0)*(1-mov1*.5);

x = .5 + fov*ox/(oz+z0);
y = .5 + fov*oy/(oz+z0);
vis = above(mov1,q11)*below(mov1,q12)*above(oz,-z0);

a = vis*.7/sqrt(copies)*(1+above(spur,0));
a2 = 0.;
g = flim;
