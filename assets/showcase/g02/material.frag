#version 330
in vec3 fragPosition; in vec3 fragNormal; in vec4 fragColor;
uniform float sceneTime; uniform float materialMetallic; uniform float materialRoughness;
uniform vec3 materialColor; uniform vec3 cameraPosition;
out vec4 finalColor;
void main() {
 vec3 N=normalize(fragNormal), V=normalize(cameraPosition-fragPosition);
 vec3 L=normalize(vec3(0.48+0.12*sin(sceneTime*0.4),0.82,0.42)), H=normalize(V+L);
 float ndl=max(dot(N,L),0.0), ndv=max(dot(N,V),0.0);
 float rough=clamp(materialRoughness,0.045,1.0);
 float exponent=mix(220.0,3.0,rough*rough);
 float spec=pow(max(dot(N,H),0.0),exponent)*(1.0-0.72*rough);
 vec3 f0=mix(vec3(0.04),materialColor,materialMetallic);
 float fresnel=pow(1.0-ndv,5.0);
 vec3 diffuse=materialColor*(1.0-materialMetallic)*(0.16+0.72*ndl);
 vec3 specular=f0*(0.18+1.8*spec+0.7*fresnel);
 vec3 fill=vec3(0.08,0.13,0.23)*materialColor;
 vec3 color=diffuse+specular+fill;
 color+=vec3(0.06,0.45,0.62)*pow(1.0-ndv,2.6)*(0.15+0.55*materialMetallic);
 color=color/(color+vec3(0.85));
 finalColor=vec4(pow(max(color,vec3(0.0)),vec3(1.0/2.2)),1.0);
}
