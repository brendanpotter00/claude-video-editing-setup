#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal; using namespace raytracing;
struct Vert { packed_float3 p, n, o; float m; };
struct Mat { float4 color, emit, p, q; };
struct Light { float4 pos, col, dir; };
struct U { float4 camP, camR, camU, camF, sunD, sunC, skyT, skyM, skyB, fogA, fogB, fogC, fogLo, fogHi, m1, m2; };
static uint pcg(thread uint& s){ s = s*747796405u+2891336453u; uint w=((s>>((s>>28u)+4u))^s)*277803737u; return (w>>22u)^w; }
static float rnd(thread uint& s){ return float(pcg(s)>>8)/16777216.0; }
static float h31(float3 p){ p=fract(p*0.1031); p+=dot(p,p.zyx+31.32); return fract((p.x+p.y)*p.z); }
static float vn(float3 p){ float3 i=floor(p),f=fract(p); f=f*f*(3-2*f);
  return mix(mix(mix(h31(i),h31(i+float3(1,0,0)),f.x),mix(h31(i+float3(0,1,0)),h31(i+float3(1,1,0)),f.x),f.y),
             mix(mix(h31(i+float3(0,0,1)),h31(i+float3(1,0,1)),f.x),mix(h31(i+float3(0,1,1)),h31(i+float3(1,1,1)),f.x),f.y),f.z); }
static float fbm(float3 p){ return .5*vn(p)+.27*vn(p*2.03+7.1)+.15*vn(p*4.1+3.3)+.08*vn(p*8.3+1.7); }
static float3 sky(float3 d, constant U& u){ float t=d.y; return t>0? mix(u.skyM.xyz,u.skyT.xyz,pow(saturate(t),.55)) : mix(u.skyM.xyz,u.skyB.xyz,pow(saturate(-t),.5)); }
static float3 basis(float3 n, float3 v){ float s=n.z>=0?1.:-1.; float a=-1/(s+n.z), b=n.x*n.y*a; return v.x*float3(1+s*n.x*n.x*a,s*b,-s*n.x)+v.y*float3(b,s+n.y*n.y*a,-n.y)+v.z*n; }
static float3 cosDir(float3 n, thread uint& s){ float r=sqrt(rnd(s)),a=6.2831853*rnd(s); float x=r*cos(a),y=r*sin(a); return normalize(basis(n,float3(x,y,sqrt(max(0.,1-x*x-y*y))))); }
static float3 ballp(thread uint& s){ float z=2*rnd(s)-1,a=6.2831853*rnd(s),r=sqrt(max(0.,1-z*z)); return float3(r*cos(a),r*sin(a),z); }
static float spot(constant Light& l, float3 fromL){ if(l.dir.w<-1.5) return 1; float c=dot(normalize(fromL),l.dir.xyz); float h=l.dir.w; return smoothstep(h, h+(1-h)*.95, c); }
static float dens(float3 p, constant U& u){
  float n=fbm(p*.33+float3(0,u.m2.x,0)); float k=mix(1.,saturate(n*2.6-.75)*1.7,u.fogC.z);
  float lo=smoothstep(u.fogA.z,u.fogA.w,p.y+(n-.5)*2.2*u.fogC.z); float rr=length(p-u.fogB.xyz);
  float wall=smoothstep(u.fogB.w,u.fogC.x,rr+(n-.5)*7*u.fogC.z);
  return (u.fogA.x + u.fogA.y*lo*(.35+.65*k) + u.fogC.y*wall*(.45+.55*k)); }
struct Srf { float3 c; float3 n; float rough; float metal; };
static Srf surf(constant Mat& m, float3 o, float3 n, float3 ng){
  Srf s; s.c=m.color.xyz; s.n=n; s.rough=m.p.x; s.metal=m.p.y; int t=int(m.p.z+.5); float k=m.p.w;
  if(t==1){ float3 q=o*k; float g=fbm(float3(q.x*9,q.y*9,q.z*1.1)); float r=sin((q.x*7+q.y*5+g*7)*3.); s.c*=.80+.30*g+.05*r; s.rough=saturate(s.rough+.15*(g-.5)); s.n=normalize(n+.05*float3(g-.5,0,g-.5)); }
  else if(t==2){ float a=atan2(o.z,o.x); float v=o.y*46*k; float rib=sin(a*34+ (fmod(floor(v/3.14159),2.)<1?0.:1.57)); float row=sin(v*2.); s.c*=.80+.14*rib+.10*row; float3 tn=normalize(float3(-o.z,0,o.x)+1e-4); s.n=normalize(n+tn*cos(a*34)*.35+float3(0,cos(v*2.)*.3,0)); s.rough=.95; }
  else if(t==3){ float g=fbm(o*6*k), f=vn(o*48*k); float st=vn(float3(o.x*.8,o.y*14*k,o.z*.8)); s.c*=.70+.34*g+.12*f+.18*(st-.5); s.n=normalize(n+.16*(float3(vn(o*30*k),vn(o*30*k+9.),vn(o*30*k+19.))-.5)); }
  else if(t==4){ float g=fbm(o*3*k), f=vn(o*70*k); s.c*=.62+.45*g+.3*f; s.n=normalize(n+.7*(float3(vn(o*60*k),vn(o*60*k+9.),vn(o*60*k+19.))-.5)); s.rough=1; }
  else if(t==5){ float a=atan2(o.z,o.x)/6.2831853+.5; float ry=o.y/k; float row=floor(ry); float cx=a*40+ (fmod(abs(row),2.)<1?0.:.5); float id=h31(float3(floor(cx),row,3)); float2 f=float2(fract(cx),fract(ry)); float e=min(min(f.x,1-f.x)*1.7,min(f.y,1-f.y)); float mo=smoothstep(.05,.12,e); s.c*=mix(.52,.80+.34*id,mo); float3 tn=normalize(float3(-o.z,0,o.x)+1e-4); if(e<.12) s.n=normalize(n+ (f.y<.12?-.6:(f.y>.88?.6:0.))*float3(0,1,0)+ (f.x<.08?-.6:(f.x>.92?.6:0.))*tn); }
  else if(t==6){ float g=vn(float3(o.x*3,o.y*90,o.z*3)); s.rough=saturate(s.rough+.16*(g-.5)); s.c*=.9+.2*g; }
  return s; }
kernel void trace(instance_acceleration_structure as [[buffer(0)]], const device Vert* V [[buffer(1)]], constant Mat* M [[buffer(2)]], constant Light* LT [[buffer(3)]], constant U& u [[buffer(4)]],
  device float4* acc [[buffer(5)]], device float4* feat [[buffer(6)]], device float* alp [[buffer(8)]], uint2 id [[thread_position_in_grid]]){
  uint w=uint(u.m1.z), H=uint(u.m1.w); uint px=id.y*w+id.x; int nl=int(u.m1.x+.5);
  intersector<triangle_data,instancing> I; intersector<triangle_data,instancing> SH; SH.accept_any_intersection(true);
  for(int k=0;k<4;k++){
    uint s=(px*1973u+9277u)*(uint(u.m1.y)+uint(k)+1u)*26699u^0x5bd1e995u; pcg(s); pcg(s);
    float2 j=float2(rnd(s)+rnd(s)-1,rnd(s)+rnd(s)-1)*.75+.5;
    float2 ndc=float2((id.x+j.x)/u.m1.z*2-1, 1-(id.y+j.y)/u.m1.w*2-u.sunC.w);
    float3 d=normalize(u.camF.xyz+u.camR.xyz*ndc.x*u.camR.w*u.camU.w+u.camU.xyz*ndc.y*u.camR.w);
    float ft=u.camF.w/dot(d,u.camF.xyz); float3 fp=u.camP.xyz+d*ft; float lr=sqrt(rnd(s))*u.camP.w, la=6.2831853*rnd(s);
    float3 o=u.camP.xyz+u.camR.xyz*lr*cos(la)+u.camU.xyz*lr*sin(la); d=normalize(fp-o);
    float3 L=0, Tp=1; bool specB=true; int real=0; float3 f0a=0; float fdep=80; float3 fn=0;
    for(int b=0;b<9;b++){
      ray r; r.origin=o; r.direction=d; r.min_distance=1e-3; r.max_distance=300;
      auto h=I.intersect(r,as,3); bool hit=h.type!=intersection_type::none; if(b==0&&hit) alp[px]+=1; float t=hit?h.distance:300;
      { // fog on camera rays (and a cheap version on the rest)
        if(real==0){
          float tm=min(t,70.); const int N=22; float dt=tm/N; float tr=1; float3 in=0; float jt=rnd(s);
          for(int i=0;i<N;i++){ float a=(i+jt)/N; float tt=tm*a*a; float ds=tm*(2*a)/N; float3 p=o+d*tt; float de=dens(p,u); if(tt<u.fogC.w) de*=.0; 
            float3 e=mix(u.fogLo.xyz,u.fogHi.xyz,smoothstep(u.fogA.w,u.fogA.z+4,p.y)); float3 le=0, sp=0;
            for(int q=0;q<nl;q++){ if(LT[q].col.w<=0) continue; float3 v=p-LT[q].pos.xyz; float r2=dot(v,v); float at= LT[q].dir.w<-1.5? 1/(r2+.10) : 1/(sqrt(r2)*3.+.6); float3 c=LT[q].col.xyz*LT[q].col.w*spot(LT[q],v)*at*.08; if(LT[q].dir.w<-1.5) le+=c; else sp+=c; }
            float od=de*ds; float a1=1-exp(-od); in+=tr*(e*a1+le*(a1+ds*.012)+sp*(a1*.35+ds*.22)); tr*=1-a1; if(tr<.01) break; }
          L+=Tp*in; Tp*=tr; (void)dt;
        } else { float tr=exp(-min(t,60.)*u.fogA.x*.6); L+=Tp*u.fogHi.xyz*(1-tr); Tp*=tr; }
      }
      if(!hit){ float3 c=sky(d,u); if(real==0&&u.skyT.w>.5) c=0; else L+=Tp*c; if(b==0){ f0a=c; } break; }
      uint base=(h.instance_id==0?0u:uint(u.m2.w))+h.primitive_id; base*=3; float2 bc=h.triangle_barycentric_coord; float3 bw=float3(1-bc.x-bc.y,bc.x,bc.y);
      float3 p0=V[base].p,p1=V[base+1].p,p2=V[base+2].p; float3 n=normalize(float3(V[base].n)*bw.x+float3(V[base+1].n)*bw.y+float3(V[base+2].n)*bw.z);
      float3 ob=float3(V[base].o)*bw.x+float3(V[base+1].o)*bw.y+float3(V[base+2].o)*bw.z; float3 ng=normalize(cross(p1-p0,p2-p0)); float3 P=o+d*t;
      if(dot(ng,d)>0) ng=-ng; if(dot(n,ng)<0) n=-n;
      constant Mat& m=M[int(V[base].m+.5)];
      if(m.q.y>.5){ float fr=.04+.96*pow(1-abs(dot(d,n)),5.); if(rnd(s)<fr){ o=P+ng*1e-3; d=reflect(d,n); specB=true; real++; } else { Tp*=m.color.xyz; o=P-ng*1e-3; } continue; }
      Srf sf=surf(m,ob,n,ng); n=sf.n; if(dot(n,d)>-.02) n=normalize(n-d*(dot(n,d)+.02));
      if(b==0||(real==0)){ f0a=sf.c+m.emit.xyz; fdep=t; fn=n; }
      if(any(m.emit.xyz>0)){ L+=Tp*m.emit.xyz*(real==0?1.:.6); if(real>0) break; }
      float3 F0=mix(float3(.04*m.q.x),sf.c,sf.metal); float a=max(.02,sf.rough*sf.rough); float3 v=-d; float nv=max(.02,dot(n,v)); float3 dif=sf.c*(1-sf.metal)/3.14159265;
      auto direct=[&](float3 l, float3 rad){ float nll=dot(n,l); if(nll<=0||dot(ng,l)<=0) return float3(0); float3 hh=normalize(l+v); float nh=max(0.,dot(n,hh)),vh=max(0.,dot(v,hh)); float aa=max(a,.05); aa*=aa; float D=aa/(3.14159*pow(nh*nh*(aa-1)+1,2.)); float kk=(sf.rough+1)*(sf.rough+1)/8; float G=(nll/(nll*(1-kk)+kk))*(nv/(nv*(1-kk)+kk)); float3 F=F0+(1-F0)*pow(1-vh,5.); return (dif*(1-F)+D*G*F/(4*nll*nv))*rad*nll; };
      float3 po=P+ng*2e-3; float cl=real==0?1e3:4.;
      if(any(u.sunC.xyz>0)){ float3 l=normalize(u.sunD.xyz+ballp(s)*u.sunD.w); float3 c=direct(l,u.sunC.xyz); if(any(c>0)){ ray q; q.origin=po; q.direction=l; q.min_distance=1e-3; q.max_distance=200; if(SH.intersect(q,as,1).type==intersection_type::none) L+=Tp*min(c,cl); } }
      if(nl>0){ int i=min(nl-1,int(rnd(s)*nl)); float3 lp=LT[i].pos.xyz+ballp(s)*LT[i].pos.w; float3 dl=lp-po; float r2=dot(dl,dl),rl=sqrt(r2); float3 l=dl/rl; float3 c=direct(l,LT[i].col.xyz*spot(LT[i],-dl)/(r2+.02)*nl); if(any(c>0)){ ray q; q.origin=po; q.direction=l; q.min_distance=1e-3; q.max_distance=rl-2e-3; if(SH.intersect(q,as,1).type==intersection_type::none) L+=Tp*min(c,cl); } }
      real++; if(real>=5) break;
      float3 F=F0+(1-F0)*pow(1-nv,5.); float ps=clamp(max(F.x,max(F.y,F.z)),.05,.95); if(sf.metal>.5) ps=.95;
      if(rnd(s)<ps){ float r1=rnd(s),r2=rnd(s); float ct=sqrt((1-r1)/(1+(a*a-1)*r1)),st=sqrt(1-ct*ct); float3 hh=normalize(basis(n,float3(st*cos(6.2831853*r2),st*sin(6.2831853*r2),ct))); d=reflect(d,hh); if(dot(d,ng)<=0) break; Tp*=F/ps; specB=true; }
      else { d=cosDir(n,s); if(dot(d,ng)<=0) break; Tp*=sf.c*(1-sf.metal)*(1-F)/(1-ps); specB=false; }
      o=po; if(real>2){ float q=min(.95,max(Tp.x,max(Tp.y,Tp.z))); if(rnd(s)>q) break; Tp/=q; }
    }
    if(any(isnan(L))||any(isinf(L))) L=0; acc[px]+=float4(min(L,20.),1); feat[px]+=float4(normalize(fn+1e-5)*.5+dot(f0a,float3(.3,.6,.1)), fdep);
  } }
static float3 tone(float3 c){ // soft filmic curve that keeps hue
  float3 x=max(c,0.); float pk=max(x.x,max(x.y,x.z)); if(pk<1e-6) return 0; float np=pk*(2.35*pk+.10)/(pk*(2.15*pk+.72)+.16); float3 r=x/pk*np; float des=1-1/(.18*max(0.,pk-1.2)+1); return mix(r,float3(np),des); }
kernel void resolve(constant U& u [[buffer(4)]], const device float4* acc [[buffer(5)]], const device float4* feat [[buffer(6)]], device uchar4* out [[buffer(7)]], const device float* alp [[buffer(8)]], uint2 id [[thread_position_in_grid]]){
  int w=int(u.m1.z),h=int(u.m1.w); int2 c=int2(id); uint px=id.y*w+id.x; float4 a0=acc[px]; float3 c0=a0.xyz/a0.w; float4 f0=feat[px]/a0.w; float3 sum=0; float ws=0; float l0=log(1+dot(c0,float3(.33)));
  for(int y=-3;y<=3;y++) for(int x=-3;x<=3;x++){ int2 q=clamp(c+int2(x,y),int2(0),int2(w-1,h-1)); uint i=q.y*w+q.x; float4 a=acc[i]; float3 ci=a.xyz/a.w; float4 f=feat[i]/a.w; float li=log(1+dot(ci,float3(.33)));
    float wt=exp(-float(x*x+y*y)/5.0 - dot(f.xyz-f0.xyz,f.xyz-f0.xyz)*500 - abs(f.w-f0.w)/(.03*f0.w+.01) - (li-l0)*(li-l0)*900); sum+=ci*wt; ws+=wt; }
  float al=u.skyT.w>.5?alp[px]/a0.w:1.; float3 col=sum/ws*u.m2.z/max(al,.05); float2 uv=(float2(id)+.5)/float2(w,h)-.5; if(u.skyT.w<.5) col*=1-.45*smoothstep(.35,.85,length(uv*float2(.85,1)));
  col=tone(col); col=select(1.055*pow(col,1/2.4)-.055,col*12.92,col<.0031308); out[px]=uchar4(uchar3(saturate(col+(h31(float3(id.x,id.y,1.))-.5)/160)*255+.5),uchar(al*255+.5)); }
