struct U {
uRes: vec2<f32>,
uTime: f32,
uLoop: f32,
uTravel: f32,
uLevel: f32,
uLow: f32,
uMid: f32,
uHigh: f32,
uDrone: f32,
uPad: f32,
uTexture: f32,
uPhrase: f32,
uHits: f32,
uCue: f32,
uKeys: f32,
uMic: f32,
uEnergy: f32,
uSpace: f32,
uTone: f32,
uSize: f32,
uHue: f32,
uCalm: f32,
uPull: f32,
uArcMid: f32,
uArcWide: f32,
uVar: f32,
uBands: array<f32, 16>,
uKind: array<vec3<f32>, 5>,
uOwn: array<f32, 8>,
uWorld: f32,
uStand: vec4<f32>,
uBend: vec3<f32>,
uTones: array<vec3<f32>, 3>,
uToned: f32,
uMistFrom: f32,
uEdge: f32,
uTouch: vec4<f32>,
uMist: vec4<f32>,
}
var<private> CHDAY: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> CHOWN: f32;
var<private> CHWET: f32;
var<private> CHLOW: f32;
var<private> CHGEM: f32;
var<private> CHDULL: f32;
var<private> CHOP: f32;
var<private> CHHIGH: f32;
var<private> CHOPEN: f32;
var<private> CHCELL: f32;
var<private> CHUP: f32;
var<private> CHSL: f32;
var<private> CHBALL: f32;
var<private> CHUED: bool;
var<private> CHFILL: bool;
var<private> CHDUST: vec3<f32>;
var<private> CHMOVED: bool;
var<private> CHM: i32;
var<private> chG: f32;
var<private> CHSP: f32;
var<private> CHW: f32;
var<private> CHOS: f32;
var<private> CHWIDE: vec3<f32>;
var<private> chGeo: bool;
var<private> chKey: vec3<f32>;
var<private> chFar: vec3<f32>;
var<private> chFarC: vec3<f32>;
var<private> chKeyC: vec3<f32>;
var<private> chA: array<vec3<f32>, 10>;
var<private> chB: array<vec3<f32>, 10>;
var<private> chX: array<vec3<f32>, 10>;
var<private> chC: array<vec4<f32>, 10>;
var<private> chW: array<vec4<f32>, 10>;
var<private> chK: array<vec2<f32>, 10>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e779 = (*p);
(*p) = fract((_e779 * vec2<f32>(105.354f, 406.228f)));
let _e782 = (*p);
let _e783 = (*p);
let _e786 = (*p);
(*p) = (_e786 + vec2(dot(_e782, (_e783 + vec2<f32>(47.04f, 47.04f)))));
let _e790 = (*p)[0u];
let _e792 = (*p)[1u];
return fract((_e790 * _e792));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e779 = (*c);
let _e787 = (*c)[2u];
let _e791 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e779.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e791)) * _e787);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e781 = (*c_1);
let _e786 = (*c_1);
let _e792 = (*c_1)[2u];
let _e794 = (*c_1)[1u];
let _e797 = mix(vec4<f32>(_e781.z, _e781.y, -1f, 0.6666667f), vec4<f32>(_e786.y, _e786.z, 0f, -0.33333334f), vec4(step(_e792, _e794)));
q = _e797;
let _e800 = (*c_1)[0u];
let _e805 = (*c_1)[0u];
let _e810 = q[0u];
let _e811 = (*c_1)[0u];
r = mix(vec4<f32>(_e797.x, _e797.y, _e797.w, _e800), vec4<f32>(_e805, _e797.y, _e797.z, _e797.x), vec4(step(_e810, _e811)));
let _e816 = r[0u];
let _e818 = r[3u];
let _e820 = r[1u];
let _e822 = (_e816 - min(_e818, _e820));
let _e824 = r[2u];
let _e825 = r[3u];
let _e826 = r[1u];
let _e833 = r[0u];
let _e836 = r[0u];
return vec3<f32>(abs((_e824 + ((_e825 - _e826) / ((6f * _e822) + 0.000001f)))), (_e822 / (_e833 + 0.000001f)), _e836);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_12772_: bool;
let _e783 = given.uCalm;
let _e784 = (_e783 <= 0f);
phi_12772_ = _e784;
if _e784 {
let _e786 = given.uPull;
phi_12772_ = (_e786 <= 0f);
}
let _e789 = phi_12772_;
if _e789 {
let _e790 = (*c_2);
return _e790;
}
let _e791 = (*c_2);
param = _e791;
let _e792 = gradeToHsv_f((&param));
h = _e792;
let _e794 = given.uArcMid;
let _e796 = given.uArcWide;
let _e798 = h[0u];
let _e806 = h[1u];
let _e809 = h[2u];
param_1 = vec3<f32>(fract((_e794 + (_e796 * sin((6.2831855f * (_e798 - 0.32f)))))), (_e806 * 0.9f), _e809);
let _e811 = gradeToRgb_f((&param_1));
let _e812 = (*c_2);
let _e814 = given.uPull;
(*c_2) = mix(_e812, _e811, vec3(_e814));
let _e817 = (*c_2);
let _e819 = (*c_2);
(*c_2) = mix(_e819, vec3(dot(_e817, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e783));
let _e823 = min(_e783, 0.5f);
let _e824 = (*c_2);
return ((_e824 * (1f - (0.2f * _e823))) + vec3((0.024f * _e823)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e780 = (*turn);
let _e781 = (_e780 * 6.2831855f);
let _e782 = cos(_e781);
let _e783 = (*c_3);
let _e785 = (*c_3);
let _e790 = (*c_3);
return (((_e783 * _e782) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e785) * sin(_e781))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e790)) * (1f - _e782)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e779 = (*c_4);
return dot(_e779, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_14968_: f32;
var phi_14969_: vec3<f32>;
var phi_14970_: f32;
let _e783 = (*c_5);
let _e787 = given.uTouch[0u];
(*c_5) = (min(_e783, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e787)));
let _e791 = (*c_5);
let _e794 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e791, vec3((1f + (select(1.1f, 0.7f, (_e794 < 0f)) * _e794)))), vec3<f32>(0f, 0f, 0f));
let _e802 = (*c_5);
param_2 = _e802;
let _e803 = worldLight_f((&param_2));
let _e806 = given.uTouch[3u];
phi_14968_ = _e803;
if (_e806 > 0f) {
let _e808 = (*c_5);
(*c_5) = max((_e808 + vec3((_e806 * (1f - (2f * min(_e803, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e816 = (*c_5);
param_3 = _e816;
let _e817 = worldLight_f((&param_3));
phi_14968_ = _e817;
}
let _e819 = phi_14968_;
let _e821 = given.uToned;
if (_e821 > 0f) {
let _e823 = clamp(_e819, 0f, 1f);
if (_e823 < 0.5f) {
let _e827 = given.uTones[0i];
let _e830 = given.uTones[1i];
phi_14969_ = mix(_e827, _e830, vec3(smoothstep(0f, 0.5f, _e823)));
} else {
let _e836 = given.uTones[1i];
let _e839 = given.uTones[2i];
phi_14969_ = mix(_e836, _e839, vec3(smoothstep(0.5f, 1f, _e823)));
}
let _e844 = phi_14969_;
let _e845 = (*c_5);
(*c_5) = mix(_e845, _e844, vec3(_e821));
}
let _e848 = (*c_5);
param_4 = _e848;
let _e849 = worldLight_f((&param_4));
let _e851 = (*c_5);
let _e854 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e849), _e851, vec3((1f + (select(1.2f, 1f, (_e854 < 0f)) * _e854)))), vec3<f32>(0f, 0f, 0f));
let _e864 = given.uMist[3u];
if (_e864 > 0f) {
let _e867 = (*p_1)[1u];
let _e869 = clamp((0.5f + _e867), 0f, 1f);
let _e871 = given.uMistFrom;
if (_e871 < 0f) {
phi_14970_ = mix(1f, (1f - _e869), -(_e871));
} else {
phi_14970_ = mix(1f, _e869, _e871);
}
let _e878 = phi_14970_;
let _e879 = (*c_5);
let _e881 = given.uMist;
(*c_5) = mix(_e879, _e881.xyz, vec3(clamp((_e864 * mix(1f, (1.4f * _e878), abs(_e871))), 0f, 1f)));
}
let _e890 = (*c_5);
let _e892 = given.uEdge;
let _e893 = (*p_1);
return (_e890 * (1f - (_e892 * smoothstep(0.3f, 1.05f, length((_e893 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e779 = (*light);
(*light) = max(_e779, vec3<f32>(0f, 0f, 0f));
let _e781 = (*light);
let _e782 = (*light);
let _e786 = (*light);
(*light) = ((_e781 * (vec3<f32>(1f, 1f, 1f) + (_e782 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e786));
let _e789 = (*light);
return pow(_e789, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn chAir_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, t: ptr<function, f32>, l: ptr<function, vec3<f32>>) -> f32 {
let _e782 = (*l);
let _e783 = (*ro);
let _e784 = (_e782 - _e783);
let _e785 = (*rd);
let _e786 = dot(_e784, _e785);
let _e791 = sqrt(max((dot(_e784, _e784) - (_e786 * _e786)), 0.004f));
let _e792 = (*t);
let _e793 = (_e792 - _e786);
let _e794 = (0.64f * _e791);
return ((((_e793 / (_e794 + abs(_e793))) + (_e786 / (_e794 + abs(_e786)))) * 1.57f) / _e791);
}
fn chSky_f(d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e780 = (*d)[1u];
let _e785 = given.uKind[3i];
let _e789 = given.uKind[0i];
let _e790 = (1f - clamp((_e780 * 1.5f), 0f, 1f));
let _e794 = mix(mix(_e785, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)), _e789, vec3((1f - (_e790 * _e790))));
let _e796 = CHDAY;
let _e799 = CHOWN;
let _e804 = given.uLevel;
return (((_e794 * _e794) * ((0.55f + (0.75f * _e796)) - (0.45f * _e799))) * (0.8f + (0.3f * _e804)));
}
fn chFill_f(n: ptr<function, vec3<f32>>, open: ptr<function, f32>) -> vec3<f32> {
var param_5: vec3<f32>;
let _e781 = CHDAY;
let _e782 = (*open);
let _e785 = (*n);
param_5 = _e785;
let _e786 = chSky_f((&param_5));
let _e787 = (*open);
let _e794 = (*n)[1u];
return ((mix(vec3<f32>(0.8f, 0.8f, 0.8f), _e786, vec3((0.4f + (0.4f * _e787)))) * (_e781 + (0.5f * _e782))) * (0.45f + (0.32f * _e794)));
}
fn chEnv_f(q_1: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e780 = chKey;
let _e781 = (*q_1);
let _e782 = (_e780 - _e781);
let _e783 = chFar;
let _e784 = (*q_1);
let _e785 = (_e783 - _e784);
let _e786 = dot(_e782, _e782);
let _e787 = dot(_e785, _e785);
let _e788 = (*d_1);
let _e790 = max(dot(_e788, _e785), 0f);
let _e791 = (*d_1);
let _e793 = max(dot(_e791, _e782), 0f);
let _e795 = ((_e790 * _e790) / _e787);
let _e797 = ((_e793 * _e793) / _e786);
let _e800 = (((_e797 * _e797) * _e797) * _e797);
let _e801 = chFarC;
let _e811 = chKeyC;
let _e824 = (*d_1)[1u];
return ((((_e801 * ((0.02f + (0.2f * _e795)) + ((_e795 * _e795) * _e795))) / vec3((6f + _e787))) + ((_e811 * ((0.01f + (0.15f * _e797)) + (((2f * _e800) * _e800) * _e800))) / vec3((6f + _e786)))) + (vec3<f32>(0.02f, 0.02f, 0.024f) * (1.1f + _e824)));
}
fn chNoiseD_f(p_2: ptr<function, vec3<f32>>) -> vec4<f32> {
var f: vec3<f32>;
var k: vec3<u32>;
var h_1: vec4<f32>;
var g: vec2<f32>;
var z: vec2<f32>;
let _e784 = (*p_2);
let _e785 = floor(_e784);
let _e786 = (*p_2);
let _e787 = (_e786 - _e785);
f = ((_e787 * _e787) * (vec3<f32>(3f, 3f, 3f) - (_e787 * 2f)));
k = (bitcast<vec3<u32>>(vec3<i32>(_e785)) * vec3<u32>(3930817631u, 2774806939u, 4146164039u));
let _e799 = k[0u];
let _e801 = k[1u];
let _e804 = k[2u];
let _e806 = vec4(((_e799 + _e801) + _e804));
let _e807 = (vec4<u32>(0u, 3930817631u, 2774806939u, 2410657274u) + _e806);
let _e808 = (_e806 + vec4<u32>(4146164039u, 3782014374u, 2626003682u, 2261854017u));
let _e820 = vec4<f32>(bitcast<vec4<i32>>((((_e807 ^ (_e807 >> vec4<u32>(vec4<i32>(15i, 15i, 15i, 15i)))) * vec4<u32>(742121581u, 742121581u, 742121581u, 742121581u)) >> vec4<u32>(vec4<i32>(8i, 8i, 8i, 8i)))));
let _e825 = (vec4<f32>(bitcast<vec4<i32>>((((_e808 ^ (_e808 >> vec4<u32>(vec4<i32>(15i, 15i, 15i, 15i)))) * vec4<u32>(742121581u, 742121581u, 742121581u, 742121581u)) >> vec4<u32>(vec4<i32>(8i, 8i, 8i, 8i))))) - _e820);
let _e827 = f[2u];
let _e829 = (_e820 + (_e825 * _e827));
h_1 = _e829;
let _e833 = f[0u];
g = mix(_e829.xz, _e829.yw, vec2(_e833));
let _e838 = f[0u];
z = mix(_e825.xz, _e825.yw, vec2(_e838));
let _e842 = g[0u];
let _e844 = g[1u];
let _e846 = f[1u];
let _e849 = h_1[1u];
let _e851 = h_1[0u];
let _e854 = h_1[3u];
let _e856 = h_1[2u];
let _e858 = f[1u];
let _e860 = g[1u];
let _e861 = g[0u];
let _e864 = z[0u];
let _e866 = z[1u];
let _e867 = f[1u];
let _e870 = (((_e787 * 6f) * (vec3<f32>(1f, 1f, 1f) - _e787)) * vec3<f32>(mix((_e849 - _e851), (_e854 - _e856), _e858), (_e860 - _e861), mix(_e864, _e866, _e867)));
return (vec4<f32>(mix(_e842, _e844, _e846), _e870.x, _e870.y, _e870.z) * 0.000000059604645f);
}
fn chNoise_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var param_6: vec3<f32>;
let _e780 = (*p_3);
param_6 = _e780;
let _e781 = chNoiseD_f((&param_6));
return _e781.x;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e779 = (*x);
let _e781 = (clamp(_e779, 0f, 1f) * 15f);
let _e783 = i32(floor(_e781));
let _e786 = given.uBands[_e783];
let _e791 = given.uBands[min((_e783 + 1i), 15i)];
return mix(_e786, _e791, fract(_e781));
}
fn chRock_f(q_2: ptr<function, vec3<f32>>, slope: ptr<function, vec3<f32>>) -> f32 {
var n_1: vec4<f32>;
var param_7: vec3<f32>;
var phi_12949_: vec3<f32>;
var phi_12950_: f32;
let _e782 = (*q_2);
let _e783 = chGeo;
param_7 = (_e782 * select(0.62f, 0.8f, _e783));
let _e786 = chNoiseD_f((&param_7));
n_1 = _e786;
let _e787 = CHOPEN;
let _e788 = (vec3<f32>(10.5f, 5.8f, 15.5f) * _e787);
let _e789 = (*q_2);
let _e791 = ((_e789 - vec3<f32>(0f, 1f, 9f)) / _e788);
let _e792 = (_e791 / _e788);
let _e793 = length(_e791);
let _e796 = (1f / (length(_e792) + 0.0001f));
let _e799 = (((1f - _e793) * _e793) * _e796);
let _e800 = CHOPEN;
let _e801 = CHOPEN;
let _e802 = (_e800 * _e801);
let _e805 = (*q_2)[1u];
let _e808 = (*q_2)[0u];
let _e810 = (*q_2)[0u];
let _e812 = ((_e805 + 2.75f) - (((0.022f / _e802) * _e808) * _e810));
let _e816 = clamp((0.5f + (0.2f * (_e799 - _e812))), 0f, 1f);
let _e817 = chGeo;
if _e817 {
phi_12949_ = (vec3<f32>(0f, 0f, -1f) - (_e786.yzw * 0.32f));
} else {
let _e824 = (*q_2)[0u];
phi_12949_ = (mix((-(_e792) * _e796), vec3<f32>(((-0.044f / _e802) * _e824), 1f, 0f), vec3(_e816)) - (_e786.yzw * 1.2f));
}
let _e833 = phi_12949_;
(*slope) = _e833;
let _e834 = chGeo;
if _e834 {
let _e836 = (*q_2)[2u];
let _e839 = n_1[0u];
phi_12950_ = ((0.5f - _e836) - (0.4f * _e839));
} else {
let _e848 = n_1[0u];
phi_12950_ = ((mix(_e799, _e812, _e816) - ((2.5f * _e816) * (1f - _e816))) - (1.94f * (_e848 - 0.42f)));
}
let _e853 = phi_12950_;
return _e853;
}
fn chTooth_f(id: ptr<function, vec2<f32>>, tip: ptr<function, vec3<f32>>, ax: ptr<function, vec3<f32>>, e1_: ptr<function, vec3<f32>>) -> f32 {
var param_8: vec2<f32>;
var h_2: vec4<f32>;
var r_1: vec2<f32>;
var c_6: vec2<f32>;
var phi_12953_: f32;
var phi_12954_: f32;
let _e786 = (*id);
param_8 = (_e786 + vec2<f32>(5f, 5f));
let _e788 = hash21_f((&param_8));
h_2 = fract((vec4<f32>(17.3f, 91.7f, 53.9f, 233.1f) * _e788));
let _e793 = given.uOwn[6i];
phi_12953_ = _e788;
if (_e793 < 0f) {
let _e795 = h_2;
let _e796 = -(_e793);
h_2 = mix(_e795, vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f), vec4(_e796));
phi_12953_ = mix(_e788, 0.6f, _e796);
}
let _e801 = phi_12953_;
let _e802 = (*id);
let _e805 = h_2;
let _e808 = CHCELL;
let _e809 = (((_e802.xyxy + vec4<f32>(0.15f, 0.15f, 0.3f, 0.3f)) + (vec4<f32>(0.7f, 0.7f, 0.4f, 0.4f) * _e805)) * _e808);
let _e814 = h_2[0u];
let _e817 = ((0.24f + ((0.17f * _e801) * _e801)) + (0.08f * step(0.88f, _e814)));
phi_12954_ = _e817;
if (_e793 > 0f) {
phi_12954_ = mix(_e817, (0.1f + (0.62f * smoothstep(0.62f, 1f, _e801))), _e793);
}
let _e824 = phi_12954_;
let _e825 = CHUP;
let _e827 = _e809.xy;
let _e829 = _e809.zw;
let _e832 = min(vec2<f32>(dot(_e827, _e827), dot(_e829, _e829)), vec2<f32>(3f, 3f));
r_1 = _e832;
c_6 = sqrt((vec2<f32>(1f, 1f) - (_e832 * 0.25f)));
let _e837 = c_6[0u];
let _e838 = (_e827 * _e837);
let _e840 = r_1[0u];
let _e845 = vec3<f32>(_e838.x, _e838.y, (1f - (0.5f * _e840)));
let _e847 = c_6[1u];
let _e848 = (_e829 * _e847);
let _e850 = r_1[1u];
let _e856 = r_1[0u];
(*tip) = ((vec3<f32>(_e848.x, _e848.y, (1f - (0.5f * _e850))) * (1f - ((_e824 * _e825) * (1.1f - smoothstep(1.8f, 2.2f, _e856))))) - _e845);
let _e863 = (*tip);
let _e864 = length(_e863);
let _e865 = (*tip);
(*ax) = (_e865 / vec3(_e864));
let _e868 = (*tip);
(*tip) = (_e868 + _e845);
let _e870 = (*ax);
let _e871 = h_2;
let _e873 = (_e871.xy - vec2<f32>(0.5f, 0.5f));
(*e1_) = normalize(cross(_e870, vec3<f32>(_e873.x, _e873.y, 0.7f)));
return _e864;
}
fn chMouth_f(m: ptr<function, vec2<f32>>) -> f32 {
var u: vec2<f32>;
var phi_12951_: f32;
var phi_12952_: f32;
let _e780 = (*m);
let _e781 = (*m);
u = (_e780 / vec2((length(_e781) + 0.0001f)));
let _e786 = (*m);
let _e791 = given.uOwn[1i];
phi_12951_ = (length(_e786) - 0.87f);
if (_e791 > 0f) {
let _e793 = (*m);
phi_12951_ = ((length(((mat2x2<f32>(vec2<f32>(0.814f, -0.581f), vec2<f32>(0.581f, 0.814f)) * _e793) * vec2<f32>((1f - (0.1f * _e791)), (1f + (3.4f * _e791))))) - 0.87f) / (1f + (1.3f * _e791)));
}
let _e807 = phi_12951_;
phi_12952_ = _e807;
if (_e791 < 0f) {
let _e809 = (*m);
let _e813 = (*m);
let _e818 = (*m);
let _e822 = (*m);
phi_12952_ = mix(_e807, min(min((length((_e809 - vec2<f32>(-0.38f, 0.1f))) - 0.36f), (length((_e813 - vec2<f32>(0.42f, 0.28f))) - 0.27f)), min((length((_e818 - vec2<f32>(0.22f, -0.4f))) - 0.2f), (length((_e822 - vec2<f32>(0.72f, -0.12f))) - 0.1f))), -(_e791));
}
let _e831 = phi_12952_;
let _e833 = u[0u];
let _e835 = u[0u];
let _e837 = u[0u];
let _e843 = u[1u];
let _e845 = u[0u];
let _e849 = (*m)[0u];
let _e852 = (*m)[1u];
let _e859 = (*m)[1u];
let _e861 = (*m)[0u];
return (((_e831 + ((0.06f * _e833) * (((4f * _e835) * _e837) - 3f))) + ((0.04f * _e843) * _e845)) + ((0.1f * abs((fract(((_e849 * 2f) + (0.6f * _e852))) - 0.5f))) * abs((fract(((_e859 * 2.7f) - (0.4f * _e861))) - 0.5f))));
}
fn chPoint_f(r_2: ptr<function, vec2<f32>>, o: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, u_1: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, c_7: ptr<function, vec4<f32>>, s: ptr<function, f32>) -> vec2<f32> {
var a: vec2<f32>;
var b: vec2<f32>;
let _e787 = (*u_1);
let _e788 = (*n_2);
let _e790 = (cross(_e787, _e788) * 1.1547f);
let _e791 = (*u_1);
let _e793 = (*n_2);
let _e794 = (*u_1);
let _e800 = (*o);
let _e803 = (*c_7)[2u];
let _e804 = (dot(_e800, _e790) - _e803);
let _e805 = (*d_2);
let _e806 = dot(_e805, _e790);
let _e807 = (*o);
let _e808 = (*u_1);
let _e811 = (*c_7)[0u];
let _e812 = (dot(_e807, _e808) - _e811);
let _e813 = (*o);
let _e814 = (*n_2);
let _e817 = (*c_7)[1u];
let _e820 = ((dot(_e813, _e814) - _e817) - (0.5f * _e812));
let _e822 = (*s);
let _e825 = (*s);
let _e831 = vec2<f32>((_e804 + (_e822 * _e812)), (_e804 - (_e825 * ((0.7f * _e812) - (_e820 * 0.6928201f)))));
let _e832 = (*s);
let _e833 = (*d_2);
let _e834 = (*u_1);
let _e838 = (*s);
let _e839 = (*d_2);
let _e844 = (vec2<f32>((_e806 + (_e832 * dot(_e833, _e834))), (_e806 - (_e838 * dot(_e839, ((_e791 * 0.7f) - (((_e793 - (_e794 * 0.5f)) * 0.6f) * 1.1547f)))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e845 = (vec2<f32>(1f, 1f) / _e844);
let _e848 = (*c_7)[3u];
let _e849 = (abs(_e845) * _e848);
a = (((vec2<f32>(-1f, -1f) / _e844) * _e831) - _e849);
b = (_e849 - (_e845 * _e831));
let _e856 = (*r_2)[0u];
let _e858 = a[0u];
let _e860 = a[1u];
let _e864 = (*r_2)[1u];
let _e866 = b[0u];
let _e868 = b[1u];
return vec2<f32>(max(_e856, max(_e858, _e860)), min(_e864, min(_e866, _e868)));
}
fn chSpan_f(o_1: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>, w: ptr<function, vec3<f32>>) -> vec2<f32> {
var a_1: vec3<f32>;
var b_1: vec3<f32>;
let _e783 = (*d_3);
let _e785 = (vec3<f32>(1f, 1f, 1f) / (_e783 + vec3<f32>(0.0000013f, 0.0000013f, 0.0000013f)));
let _e787 = (*w);
let _e788 = (abs(_e785) * _e787);
let _e789 = (*o_1);
let _e790 = (_e785 * _e789);
a_1 = (-(_e790) - _e788);
b_1 = (_e788 - _e790);
let _e795 = a_1[0u];
let _e797 = a_1[1u];
let _e799 = a_1[2u];
let _e803 = b_1[0u];
let _e805 = b_1[1u];
let _e807 = b_1[2u];
return vec2<f32>(max(_e795, max(_e797, _e799)), min(_e803, min(_e805, _e807)));
}
fn chSix_f(f_1: ptr<function, vec3<f32>>, g_1: ptr<function, vec3<f32>>, o_2: ptr<function, vec3<f32>>, d_4: ptr<function, vec3<f32>>) -> vec2<f32> {
var e: vec3<f32>;
var x_1: vec3<f32>;
let _e784 = (*d_4);
let _e785 = (*g_1);
let _e787 = ((_e784 + _e785) + vec3<f32>(0.0000013f, 0.0000013f, 0.0000013f));
let _e788 = (*d_4);
let _e789 = (*g_1);
let _e791 = ((_e788 - _e789) + vec3<f32>(0.0000013f, 0.0000013f, 0.0000013f));
let _e792 = (*o_2);
let _e793 = (*f_1);
let _e796 = (-((_e792 + _e793)) / _e787);
let _e797 = (*f_1);
let _e798 = (*o_2);
let _e800 = ((_e797 - _e798) / _e791);
let _e801 = (_e787 >= vec3<f32>(0f, 0f, 0f));
let _e802 = (_e791 >= vec3<f32>(0f, 0f, 0f));
e = max(select(_e796, vec3<f32>(-99f, -99f, -99f), _e801), select(_e800, vec3<f32>(-99f, -99f, -99f), _e802));
x_1 = min(select(vec3<f32>(99f, 99f, 99f), _e796, _e801), select(vec3<f32>(99f, 99f, 99f), _e800, _e802));
let _e810 = e[0u];
let _e812 = e[1u];
let _e814 = e[2u];
let _e818 = x_1[0u];
let _e820 = x_1[1u];
let _e822 = x_1[2u];
return vec2<f32>(max(_e810, max(_e812, _e814)), min(_e818, min(_e820, _e822)));
}
fn chMarch_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, tw: ptr<function, f32>, slope_1: ptr<function, vec3<f32>>) -> f32 {
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var phi_12957_: f32;
var phi_12956_: f32;
var phi_12955_: i32;
var phi_1520_: bool;
var local: f32;
var local_1: f32;
let _e784 = CHOPEN;
let _e785 = (vec3<f32>(9.2f, 4.5f, 14.1f) * _e784);
let _e786 = (*ro_1);
let _e788 = ((_e786 - vec3<f32>(0f, 1f, 9f)) / _e785);
let _e789 = (*rd_1);
let _e790 = (_e789 / _e785);
let _e791 = dot(_e790, _e790);
let _e792 = dot(_e788, _e790);
let _e801 = ((sqrt(max(((_e792 * _e792) - (_e791 * (dot(_e788, _e788) - 1f))), 0f)) - _e792) / _e791);
let _e803 = (*rd_1)[1u];
phi_12957_ = _e801;
if (_e803 < -0.01f) {
let _e806 = (*ro_1)[1u];
let _e808 = (*rd_1)[1u];
phi_12957_ = min(_e801, ((-1.4f - _e806) / _e808));
}
let _e812 = phi_12957_;
phi_12956_ = _e812;
phi_12955_ = 0i;
loop {
let _e814 = phi_12956_;
let _e816 = phi_12955_;
local = _e814;
if (_e816 < 6i) {
let _e818 = (*ro_1);
let _e819 = (*rd_1);
param_9 = (_e818 + (_e819 * _e814));
let _e822 = chRock_f((&param_9), (&param_10));
let _e823 = param_10;
(*slope_1) = _e823;
let _e827 = chGeo;
let _e830 = (((abs(_e822) < (0.003f * _e814)) || _e827) || (_e814 > 45f));
phi_1520_ = _e830;
if !(_e830) {
let _e832 = CHWET;
let _e836 = (*tw);
phi_1520_ = (((_e832 > 0f) && (_e822 > 0f)) && (_e814 > _e836));
}
let _e840 = phi_1520_;
if _e840 {
break;
}
let _e841 = (*slope_1);
let _e842 = (*rd_1);
local_1 = (_e814 + (_e822 / clamp(-(dot(_e841, _e842)), 0.5f, 1f)));
continue;
} else {
break;
}
continuing {
let _e854 = local_1;
phi_12956_ = _e854;
phi_12955_ = (_e816 + 1i);
}
}
let _e850 = local;
return _e850;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e779 = (*a_2);
let _e780 = cos(_e779);
let _e781 = (*a_2);
let _e782 = sin(_e781);
return mat2x2<f32>(vec2<f32>(_e780, -(_e782)), vec2<f32>(_e782, _e780));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var a1_: vec3<f32>;
var a1_1: vec3<f32>;
var a1_2: vec3<f32>;
var a1_3: vec3<f32>;
var a1_4: vec3<f32>;
var a1_5: vec3<f32>;
var a1_6: vec3<f32>;
var a1_7: vec3<f32>;
var a1_8: vec3<f32>;
var a1_9: vec3<f32>;
var ro_2: vec3<f32>;
var rd_2: vec3<f32>;
var param_11: f32;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: f32;
var param_15: vec3<f32>;
var b1_: vec3<f32>;
var b2_: vec3<f32>;
var W: vec4<f32>;
var C: vec4<f32>;
var K: vec2<f32>;
var f_2: vec2<f32>;
var g_2: vec2<f32>;
var s_1: vec2<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
var o2_: vec2<f32>;
var e_1: vec2<f32>;
var h_3: vec3<f32>;
var a1_10: vec3<f32>;
var aC: vec3<f32>;
var aK: vec2<f32>;
var aW: vec4<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var o2_1: vec2<f32>;
var e_2: vec2<f32>;
var a1_11: vec3<f32>;
var aC_1: vec3<f32>;
var aK_1: vec2<f32>;
var aW_1: vec4<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var o2_2: vec2<f32>;
var e_3: vec2<f32>;
var a1_12: vec3<f32>;
var aC_2: vec3<f32>;
var aK_2: vec2<f32>;
var aW_2: vec4<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var o2_3: vec2<f32>;
var e_4: vec2<f32>;
var a1_13: vec3<f32>;
var aC_3: vec3<f32>;
var aK_3: vec2<f32>;
var aW_3: vec4<f32>;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var o2_4: vec2<f32>;
var e_5: vec2<f32>;
var a1_14: vec3<f32>;
var aC_4: vec3<f32>;
var aK_4: vec2<f32>;
var aW_4: vec4<f32>;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var o2_5: vec2<f32>;
var e_6: vec2<f32>;
var a1_15: vec3<f32>;
var aC_5: vec3<f32>;
var aK_5: vec2<f32>;
var aW_5: vec4<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var o2_6: vec2<f32>;
var e_7: vec2<f32>;
var a1_16: vec3<f32>;
var aC_6: vec3<f32>;
var aK_6: vec2<f32>;
var aW_6: vec4<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var o2_7: vec2<f32>;
var e_8: vec2<f32>;
var a1_17: vec3<f32>;
var aC_7: vec3<f32>;
var aK_7: vec2<f32>;
var aW_7: vec4<f32>;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var o2_8: vec2<f32>;
var e_9: vec2<f32>;
var a1_18: vec3<f32>;
var aC_8: vec3<f32>;
var aK_8: vec2<f32>;
var aW_8: vec4<f32>;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var o2_9: vec2<f32>;
var e_10: vec2<f32>;
var a1_19: vec3<f32>;
var aC_9: vec3<f32>;
var aK_9: vec2<f32>;
var aW_9: vec4<f32>;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var o2_10: vec2<f32>;
var e_11: vec2<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec2<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec4<f32>;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec4<f32>;
var param_93: f32;
var rp: vec4<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: vec3<f32>;
var rg: vec3<f32>;
var param_99: vec2<f32>;
var w_1: vec3<f32>;
var id_1: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var ol: vec3<f32>;
var dl: vec3<f32>;
var e_12: vec3<f32>;
var x_2: vec3<f32>;
var q_3: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var C_1: vec4<f32>;
var W_1: vec4<f32>;
var tip_1: vec3<f32>;
var param_106: vec2<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: vec2<f32>;
var O: vec3<f32>;
var d3_: vec3<f32>;
var h2_: vec2<f32>;
var m3_: vec3<f32>;
var sg: vec3<f32>;
var m2_: vec2<f32>;
var sh2_: vec2<f32>;
var n_3: vec3<f32>;
var dl_1: vec3<f32>;
var ex: vec3<f32>;
var param_111: f32;
var N: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var D1_: vec4<f32>;
var param_114: vec3<f32>;
var D2_: vec4<f32>;
var param_115: vec3<f32>;
var A: vec2<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: vec3<f32>;
var fp: vec2<f32>;
var param_134: vec3<f32>;
var phi_12962_: f32;
var phi_12963_: vec3<f32>;
var phi_12964_: vec3<f32>;
var phi_12965_: f32;
var phi_12966_: f32;
var phi_12967_: f32;
var phi_12968_: f32;
var phi_12969_: vec3<f32>;
var phi_12970_: vec3<f32>;
var phi_12971_: f32;
var phi_12972_: f32;
var phi_12974_: f32;
var phi_12975_: vec3<f32>;
var phi_12976_: vec3<f32>;
var phi_12977_: f32;
var phi_12978_: f32;
var phi_12979_: f32;
var phi_12980_: f32;
var phi_12981_: vec3<f32>;
var phi_12982_: vec3<f32>;
var phi_12983_: f32;
var phi_12984_: f32;
var phi_12986_: f32;
var phi_12987_: vec3<f32>;
var phi_12988_: vec3<f32>;
var phi_12989_: f32;
var phi_12990_: f32;
var phi_12992_: f32;
var phi_12993_: vec3<f32>;
var phi_12994_: vec3<f32>;
var phi_12995_: f32;
var phi_12996_: f32;
var phi_12997_: f32;
var phi_12998_: f32;
var phi_12999_: vec3<f32>;
var phi_13000_: vec3<f32>;
var phi_13001_: f32;
var phi_13002_: f32;
var phi_13004_: f32;
var phi_13005_: vec3<f32>;
var phi_13006_: vec3<f32>;
var phi_13007_: f32;
var phi_13008_: f32;
var phi_13009_: f32;
var phi_13010_: f32;
var phi_13011_: vec3<f32>;
var phi_13012_: vec3<f32>;
var phi_13013_: f32;
var phi_13014_: f32;
var phi_13016_: f32;
var phi_13017_: vec3<f32>;
var phi_13018_: vec3<f32>;
var phi_13019_: f32;
var phi_13020_: f32;
var phi_13021_: vec3<f32>;
var phi_13022_: vec3<f32>;
var phi_4514_: bool;
var phi_13023_: f32;
var phi_14053_: f32;
var phi_13987_: f32;
var phi_13616_: f32;
var phi_13534_: f32;
var phi_13258_: f32;
var phi_13045_: f32;
var phi_13041_: f32;
var phi_13037_: i32;
var phi_13033_: i32;
var phi_13028_: f32;
var phi_13025_: i32;
var phi_13615_: f32;
var phi_13614_: vec3<f32>;
var phi_13613_: vec3<f32>;
var phi_14129_: f32;
var phi_13949_: i32;
var phi_13619_: f32;
var phi_13620_: vec3<f32>;
var phi_13621_: vec3<f32>;
var phi_13622_: f32;
var phi_13623_: f32;
var phi_13648_: f32;
var phi_13649_: f32;
var phi_13650_: vec3<f32>;
var phi_13651_: vec3<f32>;
var phi_13652_: f32;
var phi_13653_: f32;
var phi_13679_: f32;
var phi_13680_: vec3<f32>;
var phi_13681_: vec3<f32>;
var phi_13682_: f32;
var phi_13683_: f32;
var phi_13708_: f32;
var phi_13709_: f32;
var phi_13710_: vec3<f32>;
var phi_13711_: vec3<f32>;
var phi_13712_: f32;
var phi_13713_: f32;
var phi_13739_: f32;
var phi_13740_: vec3<f32>;
var phi_13741_: vec3<f32>;
var phi_13742_: f32;
var phi_13743_: f32;
var phi_13800_: f32;
var phi_13801_: vec3<f32>;
var phi_13802_: vec3<f32>;
var phi_13803_: f32;
var phi_13804_: f32;
var phi_13829_: f32;
var phi_13830_: f32;
var phi_13831_: vec3<f32>;
var phi_13832_: vec3<f32>;
var phi_13833_: f32;
var phi_13834_: f32;
var phi_13860_: f32;
var phi_13861_: vec3<f32>;
var phi_13862_: vec3<f32>;
var phi_13863_: f32;
var phi_13864_: f32;
var phi_13889_: f32;
var phi_13890_: f32;
var phi_13891_: vec3<f32>;
var phi_13892_: vec3<f32>;
var phi_13893_: f32;
var phi_13894_: f32;
var phi_13920_: f32;
var phi_13921_: vec3<f32>;
var phi_13922_: vec3<f32>;
var phi_13923_: f32;
var phi_13924_: f32;
var phi_14841_: f32;
var phi_14840_: f32;
var phi_14839_: f32;
var phi_9696_: bool;
var phi_14511_: f32;
var phi_14278_: i32;
var phi_14200_: f32;
var phi_14588_: f32;
var phi_14393_: i32;
var phi_14520_: f32;
var phi_14442_: f32;
var phi_14391_: i32;
var phi_14275_: i32;
var phi_14197_: f32;
var phi_14964_: f32;
var phi_14959_: f32;
var phi_14865_: f32;
var phi_14519_: f32;
var phi_14441_: f32;
var phi_14324_: i32;
var phi_14208_: i32;
var phi_14130_: f32;
var phi_14122_: i32;
var phi_13257_: f32;
var phi_13052_: vec2<f32>;
var phi_13048_: vec2<f32>;
var phi_13044_: f32;
var phi_13040_: f32;
var phi_13036_: i32;
var phi_13032_: i32;
var phi_13027_: f32;
var phi_13026_: i32;
var phi_9864_: bool;
var phi_13588_: f32;
var phi_13592_: vec2<f32>;
var phi_13589_: i32;
var phi_9951_: bool;
var phi_13593_: i32;
var phi_14948_: vec2<f32>;
var phi_13599_: f32;
var phi_14797_: vec2<f32>;
var phi_14598_: f32;
var phi_14518_: f32;
var phi_14401_: i32;
var phi_14285_: i32;
var phi_14207_: f32;
var phi_14789_: vec2<f32>;
var phi_14671_: vec2<f32>;
var phi_14590_: f32;
var phi_14512_: f32;
var phi_14395_: i32;
var phi_14279_: i32;
var phi_14201_: f32;
var local_2: f32;
var phi_13395_: f32;
var phi_13435_: vec3<f32>;
var phi_13255_: f32;
var phi_13029_: i32;
var local_3: i32;
var local_4: i32;
var local_5: f32;
var local_6: f32;
var local_7: vec2<f32>;
var local_8: vec2<f32>;
var phi_13054_: vec2<f32>;
var phi_13055_: f32;
var phi_13254_: f32;
var phi_13222_: f32;
var phi_13125_: vec3<f32>;
var phi_13116_: f32;
var phi_13088_: f32;
var phi_13082_: vec3<f32>;
var phi_13068_: vec3<f32>;
var phi_13064_: vec3<f32>;
var phi_13059_: f32;
var phi_13056_: vec3<f32>;
var phi_13110_: f32;
var phi_13095_: f32;
var phi_13071_: f32;
var phi_13072_: vec2<f32>;
var phi_13091_: f32;
var phi_13128_: vec3<f32>;
var phi_13141_: vec3<f32>;
var phi_13132_: f32;
var phi_13136_: f32;
var phi_13142_: vec3<f32>;
var phi_13145_: f32;
var phi_13147_: vec3<f32>;
var phi_13293_: vec3<f32>;
var phi_13157_: vec3<f32>;
var phi_13162_: vec3<f32>;
var phi_13164_: vec3<f32>;
var phi_13184_: f32;
var phi_13268_: f32;
var phi_13279_: f32;
var phi_13285_: vec3<f32>;
var phi_13282_: vec3<f32>;
var phi_13310_: vec3<f32>;
var phi_13314_: vec3<f32>;
var phi_13311_: vec3<f32>;
var phi_13318_: vec3<f32>;
var phi_13326_: vec3<f32>;
var phi_13224_: vec3<f32>;
var phi_13228_: vec3<f32>;
var phi_13229_: vec3<f32>;
var phi_13230_: vec3<f32>;
var phi_13264_: f32;
var phi_13231_: vec3<f32>;
var phi_13232_: f32;
var phi_13265_: vec3<f32>;
var phi_13328_: vec3<f32>;
var phi_13327_: vec3<f32>;
var phi_13329_: vec3<f32>;
var phi_13406_: f32;
var phi_13527_: vec3<f32>;
var local_9: f32;
var local_10: f32;
var phi_12287_: bool;
var phi_13586_: vec3<f32>;
var phi_13585_: vec3<f32>;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var phi_13587_: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: vec2<f32>;
var local_21: vec2<f32>;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: i32;
var local_27: i32;
var local_28: i32;
var local_29: i32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: vec3<f32>;
var local_34: f32;
var local_35: f32;
let _e1014 = given.uVar;
chGeo = (_e1014 > 0.5f);
let _e1016 = CHMOVED;
let _e1017 = chGeo;
if (_e1016 && !(_e1017)) {
let _e1022 = given.uOwn[1i];
let _e1023 = (_e1022 > 0f);
if _e1023 {
let _e1024 = CHOS;
let _e1026 = CHSP;
}
if _e1023 {
let _e1028 = CHSP;
let _e1030 = CHOS;
phi_12962_ = mix(mix(8f, 3.92f, _e1028), 2.544f, _e1030);
} else {
phi_12962_ = 3f;
}
let _e1033 = phi_12962_;
let _e1034 = CHW;
let _e1035 = mix(11.129f, _e1033, _e1034);
if _e1023 {
phi_12963_ = vec3<f32>(-0.074f, 1f, -0.016f);
} else {
phi_12963_ = vec3<f32>(0.2833405f, 0.65f, -0.4f);
}
let _e1037 = phi_12963_;
let _e1044 = ((_e1037 * inverseSqrt(dot(_e1037, _e1037))) * select(1f, -1f, (dot(vec3<f32>(-0.60193586f, 0.59291536f, 0.53516537f), _e1037) < 0f)));
a1_ = _e1044;
if _e1023 {
let _e1047 = CHSP;
let _e1048 = CHOS;
phi_12964_ = vec3<f32>(3.643634f, mix(1.5f, ((_e1033 * 0.92f) - 3.1f), max(_e1047, _e1048)), 4.6f);
} else {
let _e1054 = a1_[1u];
phi_12964_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1044 * select(0.95f, -0.95f, (_e1054 < 0f))) * _e1033));
}
let _e1061 = phi_12964_;
let _e1064 = CHW;
let _e1066 = (vec3<f32>(-0.689f, -0.046f, -0.724f) - ((_e1044 * dot(vec3<f32>(-0.689f, -0.046f, -0.724f), _e1044)) * _e1064));
let _e1070 = (_e1066 * inverseSqrt((dot(_e1066, _e1066) + 0.000001f)));
let _e1075 = CHW;
let _e1077 = mix(vec3<f32>(-0.694f, -0.719f, 0.016f), ((_e1070 * 0.5f) + (cross(_e1044, _e1070) * 0.866f)), vec3(_e1075));
let _e1080 = CHW;
let _e1085 = CHW;
let _e1087 = mix(vec3<f32>(-7.522f, -1.062f, 7.007f), vec3<f32>(dot(_e1061, _e1070), dot(_e1061, _e1077), dot(_e1061, mix(vec3<f32>(-0.60193586f, 0.59291536f, 0.53516537f), _e1044, vec3(_e1080)))), vec3(_e1085));
let _e1090 = CHSP;
let _e1093 = a1_[1u];
let _e1096 = CHW;
let _e1097 = CHOS;
if false {
phi_12965_ = _e1035;
} else {
let _e1102 = CHW;
phi_12965_ = (_e1035 / max(min((5f * _e1102), 1f), 0.2f));
}
let _e1108 = phi_12965_;
let _e1110 = CHWIDE;
if true {
let _e1114 = given.uOwn[0i];
phi_12966_ = (1f - (0.55f * min(_e1114, 0f)));
} else {
let _e1120 = given.uOwn[0i];
phi_12966_ = max((1f + (1.25f * min(_e1120, 0f))), 0f);
}
let _e1126 = phi_12966_;
let _e1127 = ((vec3<f32>(0.86f, 0.74f, 0.98f) * _e1110) * _e1126);
chA[0i] = _e1070;
chB[0i] = _e1077;
chX[0i] = (cross(_e1070, _e1077) * 1.1547f);
chC[0i] = vec4<f32>(_e1087.x, _e1087.y, _e1087.z, _e1035);
chW[0i] = vec4<f32>(_e1127.x, _e1127.y, _e1127.z, 1.1f);
chK[0i] = vec2<f32>((((0.98f * _e1090) * mix(1f, select(1f, -1f, (_e1093 < 0f)), max(_e1096, _e1097))) / _e1035), _e1108);
if _e1023 {
let _e1142 = CHOS;
let _e1144 = CHSP;
phi_12967_ = ((1f - _e1142) * _e1144);
} else {
phi_12967_ = 0f;
}
let _e1147 = phi_12967_;
if _e1023 {
let _e1148 = CHSP;
let _e1150 = CHOS;
phi_12968_ = mix(mix(8f, 5.128f, _e1148), 5.68329f, _e1150);
} else {
phi_12968_ = 4.1325f;
}
let _e1153 = phi_12968_;
let _e1154 = CHW;
let _e1155 = mix(14.976f, _e1153, _e1154);
if _e1023 {
phi_12969_ = vec3<f32>(0.0496f, 1f, 0.04496f);
} else {
phi_12969_ = vec3<f32>(0.2448956f, 0.93575f, -0.2472f);
}
let _e1157 = phi_12969_;
let _e1164 = ((_e1157 * inverseSqrt(dot(_e1157, _e1157))) * select(1f, -1f, (dot(vec3<f32>(0.80121976f, 0.47763473f, 0.35988188f), _e1157) < 0f)));
a1_1 = _e1164;
if _e1023 {
let _e1167 = CHSP;
let _e1168 = CHOS;
phi_12970_ = vec3<f32>(1.612062f, mix(mix(1.5f, ((_e1153 * 0.92f) - 3.1f), max(_e1167, _e1168)), (6.6f - _e1153), _e1147), 8.485f);
} else {
let _e1175 = a1_1[1u];
phi_12970_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1164 * select(0.95f, -0.95f, (_e1175 < 0f))) * _e1153));
}
let _e1182 = phi_12970_;
let _e1185 = CHW;
let _e1187 = (vec3<f32>(0.291f, -0.837f, 0.463f) - ((_e1164 * dot(vec3<f32>(0.291f, -0.837f, 0.463f), _e1164)) * _e1185));
let _e1191 = (_e1187 * inverseSqrt((dot(_e1187, _e1187) + 0.000001f)));
let _e1196 = CHW;
let _e1198 = mix(vec3<f32>(0.598f, -0.649f, -0.47f), ((_e1191 * 0.5f) + (cross(_e1164, _e1191) * 0.866f)), vec3(_e1196));
let _e1201 = CHW;
let _e1206 = CHW;
let _e1208 = mix(vec3<f32>(3.686f, -7.642f, 2.565f), vec3<f32>(dot(_e1182, _e1191), dot(_e1182, _e1198), dot(_e1182, mix(vec3<f32>(0.80121976f, 0.47763473f, 0.35988188f), _e1164, vec3(_e1201)))), vec3(_e1206));
let _e1211 = CHSP;
let _e1214 = a1_1[1u];
let _e1220 = CHW;
let _e1221 = CHOS;
if false {
phi_12971_ = _e1155;
} else {
let _e1226 = CHW;
phi_12971_ = (_e1155 / max(min((5f * _e1226), 1f), 0.2f));
}
let _e1232 = phi_12971_;
let _e1234 = CHWIDE;
if true {
let _e1238 = given.uOwn[0i];
phi_12972_ = (1f - (0.55f * min(_e1238, 0f)));
} else {
let _e1244 = given.uOwn[0i];
phi_12972_ = max((1f + (1.25f * min(_e1244, 0f))), 0f);
}
let _e1250 = phi_12972_;
let _e1251 = ((vec3<f32>(0.66f, 0.8f, 0.6f) * _e1234) * _e1250);
chA[1i] = _e1191;
chB[1i] = _e1198;
chX[1i] = (cross(_e1191, _e1198) * 1.1547f);
chC[1i] = vec4<f32>(_e1208.x, _e1208.y, _e1208.z, _e1155);
chW[1i] = vec4<f32>(_e1251.x, _e1251.y, _e1251.z, 1.1f);
chK[1i] = vec2<f32>((((0.98f * _e1211) * mix(1f, (select(1f, -1f, (_e1214 < 0f)) * (1f - (2f * _e1147))), max(_e1220, _e1221))) / _e1155), _e1232);
if _e1023 {
let _e1266 = CHOS;
let _e1268 = CHSP;
}
if _e1023 {
let _e1270 = CHSP;
let _e1272 = CHOS;
phi_12974_ = mix(mix(8f, 4.736f, _e1270), 4.2147603f, _e1272);
} else {
phi_12974_ = 3.7649999f;
}
let _e1275 = phi_12974_;
let _e1276 = CHW;
let _e1277 = mix(6.311f, _e1275, _e1276);
if _e1023 {
phi_12975_ = vec3<f32>(-0.0268f, 1f, -0.05408f);
} else {
phi_12975_ = vec3<f32>(-0.6293607f, 0.4715f, -0.0944f);
}
let _e1279 = phi_12975_;
let _e1286 = ((_e1279 * inverseSqrt(dot(_e1279, _e1279))) * select(1f, -1f, (dot(vec3<f32>(-0.26110655f, 0.92754394f, 0.2695243f), _e1279) < 0f)));
a1_2 = _e1286;
if _e1023 {
let _e1289 = CHSP;
let _e1290 = CHOS;
phi_12976_ = vec3<f32>(-6.5549383f, mix(1.5f, ((_e1275 * 0.92f) - 3.1f), max(_e1289, _e1290)), 12.37f);
} else {
let _e1296 = a1_2[1u];
phi_12976_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1286 * select(0.95f, -0.95f, (_e1296 < 0f))) * _e1275));
}
let _e1303 = phi_12976_;
let _e1306 = CHW;
let _e1308 = (vec3<f32>(-0.636f, 0.045f, -0.771f) - ((_e1286 * dot(vec3<f32>(-0.636f, 0.045f, -0.771f), _e1286)) * _e1306));
let _e1312 = (_e1308 * inverseSqrt((dot(_e1308, _e1308) + 0.000001f)));
let _e1317 = CHW;
let _e1319 = mix(vec3<f32>(-0.947f, -0.3f, 0.115f), ((_e1312 * 0.5f) + (cross(_e1286, _e1312) * 0.866f)), vec3(_e1317));
let _e1322 = CHW;
let _e1327 = CHW;
let _e1329 = mix(vec3<f32>(-4.165f, 5.831f, 6.734f), vec3<f32>(dot(_e1303, _e1312), dot(_e1303, _e1319), dot(_e1303, mix(vec3<f32>(-0.26110655f, 0.92754394f, 0.2695243f), _e1286, vec3(_e1322)))), vec3(_e1327));
let _e1332 = CHSP;
let _e1335 = a1_2[1u];
let _e1338 = CHW;
let _e1339 = CHOS;
if false {
phi_12977_ = _e1277;
} else {
let _e1344 = CHW;
phi_12977_ = (_e1277 / max(min((5f * _e1344), 1f), 0.2f));
}
let _e1350 = phi_12977_;
let _e1352 = CHWIDE;
if true {
let _e1356 = given.uOwn[0i];
phi_12978_ = (1f - (0.55f * min(_e1356, 0f)));
} else {
let _e1362 = given.uOwn[0i];
phi_12978_ = max((1f + (1.25f * min(_e1362, 0f))), 0f);
}
let _e1368 = phi_12978_;
let _e1369 = ((vec3<f32>(0.5f, 0.4f, 0.46f) * _e1352) * _e1368);
chA[2i] = _e1312;
chB[2i] = _e1319;
chX[2i] = (cross(_e1312, _e1319) * 1.1547f);
chC[2i] = vec4<f32>(_e1329.x, _e1329.y, _e1329.z, _e1277);
chW[2i] = vec4<f32>(_e1369.x, _e1369.y, _e1369.z, 1.1f);
chK[2i] = vec2<f32>((((0.98f * _e1332) * mix(1f, select(1f, -1f, (_e1335 < 0f)), max(_e1338, _e1339))) / _e1277), _e1350);
if _e1023 {
let _e1384 = CHOS;
let _e1386 = CHSP;
phi_12979_ = ((1f - _e1384) * _e1386);
} else {
phi_12979_ = 0f;
}
let _e1389 = phi_12979_;
if _e1023 {
let _e1390 = CHSP;
let _e1392 = CHOS;
phi_12980_ = mix(mix(8f, 4.344f, _e1390), 3.17841f, _e1392);
} else {
phi_12980_ = 3.3975f;
}
let _e1395 = phi_12980_;
let _e1396 = CHW;
let _e1397 = mix(6.962f, _e1395, _e1396);
if _e1023 {
phi_12981_ = vec3<f32>(0.0968f, 1f, 0.00688f);
} else {
phi_12981_ = vec3<f32>(1.1747344f, 0.75725f, -0.3416f);
}
let _e1399 = phi_12981_;
let _e1406 = ((_e1399 * inverseSqrt(dot(_e1399, _e1399))) * select(1f, -1f, (dot(vec3<f32>(0.25114724f, 0.9265013f, 0.28041545f), _e1399) < 0f)));
a1_3 = _e1406;
if _e1023 {
let _e1409 = CHSP;
let _e1410 = CHOS;
phi_12982_ = vec3<f32>(6.931012f, mix(mix(1.5f, ((_e1395 * 0.92f) - 3.1f), max(_e1409, _e1410)), (6.6f - _e1395), _e1389), 5.755f);
} else {
let _e1417 = a1_3[1u];
phi_12982_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1406 * select(0.95f, -0.95f, (_e1417 < 0f))) * _e1395));
}
let _e1424 = phi_12982_;
let _e1427 = CHW;
let _e1429 = (vec3<f32>(-0.419f, -0.157f, 0.894f) - ((_e1406 * dot(vec3<f32>(-0.419f, -0.157f, 0.894f), _e1406)) * _e1427));
let _e1433 = (_e1429 * inverseSqrt((dot(_e1429, _e1429) + 0.000001f)));
let _e1438 = CHW;
let _e1440 = mix(vec3<f32>(0.546f, -0.375f, 0.75f), ((_e1433 * 0.5f) + (cross(_e1406, _e1433) * 0.866f)), vec3(_e1438));
let _e1443 = CHW;
let _e1448 = CHW;
let _e1450 = mix(vec3<f32>(6.642f, 11.689f, 7.984f), vec3<f32>(dot(_e1424, _e1433), dot(_e1424, _e1440), dot(_e1424, mix(vec3<f32>(0.25114724f, 0.9265013f, 0.28041545f), _e1406, vec3(_e1443)))), vec3(_e1448));
let _e1453 = CHSP;
let _e1456 = a1_3[1u];
let _e1462 = CHW;
let _e1463 = CHOS;
if false {
phi_12983_ = _e1397;
} else {
let _e1468 = CHW;
phi_12983_ = (_e1397 / max(min((5f * _e1468), 1f), 0.2f));
}
let _e1474 = phi_12983_;
let _e1476 = CHWIDE;
if true {
let _e1480 = given.uOwn[0i];
phi_12984_ = (1f - (0.55f * min(_e1480, 0f)));
} else {
let _e1486 = given.uOwn[0i];
phi_12984_ = max((1f + (1.25f * min(_e1486, 0f))), 0f);
}
let _e1492 = phi_12984_;
let _e1493 = ((vec3<f32>(0.52f, 0.62f, 0.5f) * _e1476) * _e1492);
chA[3i] = _e1433;
chB[3i] = _e1440;
chX[3i] = (cross(_e1433, _e1440) * 1.1547f);
chC[3i] = vec4<f32>(_e1450.x, _e1450.y, _e1450.z, _e1397);
chW[3i] = vec4<f32>(_e1493.x, _e1493.y, _e1493.z, 1.1f);
chK[3i] = vec2<f32>((((0.98f * _e1453) * mix(1f, (select(1f, -1f, (_e1456 < 0f)) * (1f - (2f * _e1389))), max(_e1462, _e1463))) / _e1397), _e1474);
if _e1023 {
let _e1508 = CHOS;
let _e1510 = CHSP;
}
if _e1023 {
let _e1512 = CHSP;
let _e1514 = CHOS;
phi_12986_ = mix(mix(8f, 3.952f, _e1512), 1.77424f, _e1514);
} else {
phi_12986_ = 1.93f;
}
let _e1517 = phi_12986_;
let _e1518 = CHW;
let _e1519 = mix(7.734f, _e1517, _e1518);
if _e1023 {
phi_12987_ = vec3<f32>(0.0204f, 1f, 0.06784f);
} else {
phi_12987_ = vec3<f32>(-0.5759401f, 1.043f, -0.1888f);
}
let _e1521 = phi_12987_;
let _e1528 = ((_e1521 * inverseSqrt(dot(_e1521, _e1521))) * select(1f, -1f, (dot(vec3<f32>(-0.7888691f, -0.56918395f, -0.23254618f), _e1521) < 0f)));
a1_4 = _e1528;
if _e1023 {
let _e1531 = CHSP;
let _e1532 = CHOS;
phi_12988_ = vec3<f32>(-5.0955763f, mix(1.5f, ((_e1517 * 0.92f) - 3.1f), max(_e1531, _e1532)), 9.64f);
} else {
let _e1538 = a1_4[1u];
phi_12988_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1528 * select(0.95f, -0.95f, (_e1538 < 0f))) * _e1517));
}
let _e1545 = phi_12988_;
let _e1548 = CHW;
let _e1550 = (vec3<f32>(0.565f, -0.522f, -0.639f) - ((_e1528 * dot(vec3<f32>(0.565f, -0.522f, -0.639f), _e1528)) * _e1548));
let _e1554 = (_e1550 * inverseSqrt((dot(_e1550, _e1550) + 0.000001f)));
let _e1559 = CHW;
let _e1561 = mix(vec3<f32>(0.492f, -0.811f, 0.316f), ((_e1554 * 0.5f) + (cross(_e1528, _e1554) * 0.866f)), vec3(_e1559));
let _e1564 = CHW;
let _e1569 = CHW;
let _e1571 = mix(vec3<f32>(-3.788f, 3.53f, -12.836f), vec3<f32>(dot(_e1545, _e1554), dot(_e1545, _e1561), dot(_e1545, mix(vec3<f32>(-0.7888691f, -0.56918395f, -0.23254618f), _e1528, vec3(_e1564)))), vec3(_e1569));
let _e1574 = CHSP;
let _e1577 = a1_4[1u];
let _e1580 = CHW;
let _e1581 = CHOS;
if true {
phi_12989_ = _e1519;
} else {
let _e1586 = CHW;
phi_12989_ = (_e1519 / max(min((5f * _e1586), 1f), 0.2f));
}
let _e1592 = phi_12989_;
let _e1594 = CHWIDE;
if true {
let _e1598 = given.uOwn[0i];
phi_12990_ = (1f - (0.55f * min(_e1598, 0f)));
} else {
let _e1604 = given.uOwn[0i];
phi_12990_ = max((1f + (1.25f * min(_e1604, 0f))), 0f);
}
let _e1610 = phi_12990_;
let _e1611 = ((vec3<f32>(0.34f, 0.28f, 0.38f) * _e1594) * _e1610);
chA[4i] = _e1554;
chB[4i] = _e1561;
chX[4i] = (cross(_e1554, _e1561) * 1.1547f);
chC[4i] = vec4<f32>(_e1571.x, _e1571.y, _e1571.z, _e1519);
chW[4i] = vec4<f32>(_e1611.x, _e1611.y, _e1611.z, 1.5f);
chK[4i] = vec2<f32>((((0.98f * _e1574) * mix(1f, select(1f, -1f, (_e1577 < 0f)), max(_e1580, _e1581))) / _e1519), _e1592);
let _e1626 = CHM;
if (_e1626 > 5i) {
if _e1023 {
let _e1628 = CHOS;
let _e1630 = CHSP;
}
if _e1023 {
let _e1632 = CHSP;
let _e1634 = CHOS;
phi_12992_ = mix(mix(8f, 5.16f, _e1632), 5.02225f, _e1634);
} else {
phi_12992_ = 3.0625f;
}
let _e1637 = phi_12992_;
let _e1638 = CHW;
let _e1639 = mix(11.037f, _e1637, _e1638);
if _e1023 {
phi_12993_ = vec3<f32>(-0.056f, 1f, -0.0312f);
} else {
phi_12993_ = vec3<f32>(-0.04337452f, 0.57875f, -0.036f);
}
let _e1641 = phi_12993_;
let _e1648 = ((_e1641 * inverseSqrt(dot(_e1641, _e1641))) * select(1f, -1f, (dot(vec3<f32>(0.9336696f, -0.23974228f, -0.2671433f), _e1641) < 0f)));
a1_5 = _e1648;
if _e1023 {
let _e1651 = CHSP;
let _e1652 = CHOS;
phi_12994_ = vec3<f32>(-0.48348662f, mix(1.5f, ((_e1637 * 0.92f) - 3.1f), max(_e1651, _e1652)), 13.525f);
} else {
let _e1658 = a1_5[1u];
phi_12994_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1648 * select(0.95f, -0.95f, (_e1658 < 0f))) * _e1637));
}
let _e1665 = phi_12994_;
let _e1668 = CHW;
let _e1670 = (vec3<f32>(-0.019f, -0.776f, 0.63f) - ((_e1648 * dot(vec3<f32>(-0.019f, -0.776f, 0.63f), _e1648)) * _e1668));
let _e1674 = (_e1670 * inverseSqrt((dot(_e1670, _e1670) + 0.000001f)));
let _e1679 = CHW;
let _e1681 = mix(vec3<f32>(-0.32f, -0.893f, -0.317f), ((_e1674 * 0.5f) + (cross(_e1648, _e1674) * 0.866f)), vec3(_e1679));
let _e1684 = CHW;
let _e1689 = CHW;
let _e1691 = mix(vec3<f32>(9.761f, -3.712f, -4.362f), vec3<f32>(dot(_e1665, _e1674), dot(_e1665, _e1681), dot(_e1665, mix(vec3<f32>(0.9336696f, -0.23974228f, -0.2671433f), _e1648, vec3(_e1684)))), vec3(_e1689));
let _e1694 = CHSP;
let _e1697 = a1_5[1u];
let _e1700 = CHW;
let _e1701 = CHOS;
if false {
phi_12995_ = _e1639;
} else {
let _e1706 = CHW;
phi_12995_ = (_e1639 / max(min((5f * _e1706), 1f), 0.2f));
}
let _e1712 = phi_12995_;
let _e1714 = CHWIDE;
if false {
let _e1718 = given.uOwn[0i];
phi_12996_ = (1f - (0.55f * min(_e1718, 0f)));
} else {
let _e1724 = given.uOwn[0i];
phi_12996_ = max((1f + (1.25f * min(_e1724, 0f))), 0f);
}
let _e1730 = phi_12996_;
let _e1731 = ((vec3<f32>(0.46f, 0.4f, 0.52f) * _e1714) * _e1730);
chA[5i] = _e1674;
chB[5i] = _e1681;
chX[5i] = (cross(_e1674, _e1681) * 1.1547f);
chC[5i] = vec4<f32>(_e1691.x, _e1691.y, _e1691.z, _e1639);
chW[5i] = vec4<f32>(_e1731.x, _e1731.y, _e1731.z, 1.1f);
chK[5i] = vec2<f32>((((0.98f * _e1694) * mix(1f, select(1f, -1f, (_e1697 < 0f)), max(_e1700, _e1701))) / _e1639), _e1712);
if _e1023 {
let _e1746 = CHOS;
let _e1748 = CHSP;
phi_12997_ = ((1f - _e1746) * _e1748);
} else {
phi_12997_ = 0f;
}
let _e1751 = phi_12997_;
if _e1023 {
let _e1752 = CHSP;
let _e1754 = CHOS;
phi_12998_ = mix(mix(8f, 4.768f, _e1752), 3.51844f, _e1754);
} else {
phi_12998_ = 2.695f;
}
let _e1757 = phi_12998_;
let _e1758 = CHW;
let _e1759 = mix(8.844f, _e1757, _e1758);
if _e1023 {
phi_12999_ = vec3<f32>(0.0676f, 1f, 0.02976f);
} else {
phi_12999_ = vec3<f32>(0.7854829f, 0.8645f, -0.2832f);
}
let _e1761 = phi_12999_;
let _e1768 = ((_e1761 * inverseSqrt(dot(_e1761, _e1761))) * select(1f, -1f, (dot(vec3<f32>(-0.7401477f, 0.6218337f, 0.2546252f), _e1761) < 0f)));
a1_6 = _e1768;
if _e1023 {
let _e1771 = CHSP;
let _e1772 = CHOS;
phi_13000_ = vec3<f32>(4.6466813f, mix(mix(1.5f, ((_e1757 * 0.92f) - 3.1f), max(_e1771, _e1772)), (6.6f - _e1757), _e1751), 6.91f);
} else {
let _e1779 = a1_6[1u];
phi_13000_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1768 * select(0.95f, -0.95f, (_e1779 < 0f))) * _e1757));
}
let _e1786 = phi_13000_;
let _e1789 = CHW;
let _e1791 = (vec3<f32>(-0.576f, -0.392f, -0.717f) - ((_e1768 * dot(vec3<f32>(-0.576f, -0.392f, -0.717f), _e1768)) * _e1789));
let _e1795 = (_e1791 * inverseSqrt((dot(_e1791, _e1791) + 0.000001f)));
let _e1800 = CHW;
let _e1802 = mix(vec3<f32>(-0.588f, -0.783f, 0.203f), ((_e1795 * 0.5f) + (cross(_e1768, _e1795) * 0.866f)), vec3(_e1800));
let _e1805 = CHW;
let _e1810 = CHW;
let _e1812 = mix(vec3<f32>(-13.808f, 3.889f, 8.891f), vec3<f32>(dot(_e1786, _e1795), dot(_e1786, _e1802), dot(_e1786, mix(vec3<f32>(-0.7401477f, 0.6218337f, 0.2546252f), _e1768, vec3(_e1805)))), vec3(_e1810));
let _e1815 = CHSP;
let _e1818 = a1_6[1u];
let _e1824 = CHW;
let _e1825 = CHOS;
if false {
phi_13001_ = _e1759;
} else {
let _e1830 = CHW;
phi_13001_ = (_e1759 / max(min((5f * _e1830), 1f), 0.2f));
}
let _e1836 = phi_13001_;
let _e1838 = CHWIDE;
if false {
let _e1842 = given.uOwn[0i];
phi_13002_ = (1f - (0.55f * min(_e1842, 0f)));
} else {
let _e1848 = given.uOwn[0i];
phi_13002_ = max((1f + (1.25f * min(_e1848, 0f))), 0f);
}
let _e1854 = phi_13002_;
let _e1855 = ((vec3<f32>(0.42f, 0.5f, 0.44f) * _e1838) * _e1854);
chA[6i] = _e1795;
chB[6i] = _e1802;
chX[6i] = (cross(_e1795, _e1802) * 1.1547f);
chC[6i] = vec4<f32>(_e1812.x, _e1812.y, _e1812.z, _e1759);
chW[6i] = vec4<f32>(_e1855.x, _e1855.y, _e1855.z, 1.1f);
chK[6i] = vec2<f32>((((0.98f * _e1815) * mix(1f, (select(1f, -1f, (_e1818 < 0f)) * (1f - (2f * _e1751))), max(_e1824, _e1825))) / _e1759), _e1836);
if _e1023 {
let _e1870 = CHOS;
let _e1872 = CHSP;
}
if _e1023 {
let _e1874 = CHSP;
let _e1876 = CHOS;
phi_13004_ = mix(mix(8f, 4.376f, _e1874), 2.44681f, _e1876);
} else {
phi_13004_ = 2.3275f;
}
let _e1879 = phi_13004_;
let _e1880 = CHW;
let _e1881 = mix(5.17f, _e1879, _e1880);
if _e1023 {
phi_13005_ = vec3<f32>(-0.0088f, 1f, -0.06928f);
} else {
phi_13005_ = vec3<f32>(-0.8190152f, 0.40025f, -0.1304f);
}
let _e1883 = phi_13005_;
let _e1890 = ((_e1883 * inverseSqrt(dot(_e1883, _e1883))) * select(1f, -1f, (dot(vec3<f32>(0.81177837f, 0.44488627f, 0.37760538f), _e1883) < 0f)));
a1_7 = _e1890;
if _e1023 {
let _e1893 = CHSP;
let _e1894 = CHOS;
phi_13006_ = vec3<f32>(-7.5642934f, mix(1.5f, ((_e1879 * 0.92f) - 3.1f), max(_e1893, _e1894)), 10.795f);
} else {
let _e1900 = a1_7[1u];
phi_13006_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e1890 * select(0.95f, -0.95f, (_e1900 < 0f))) * _e1879));
}
let _e1907 = phi_13006_;
let _e1910 = CHW;
let _e1912 = (vec3<f32>(-0.145f, -0.473f, 0.869f) - ((_e1890 * dot(vec3<f32>(-0.145f, -0.473f, 0.869f), _e1890)) * _e1910));
let _e1916 = (_e1912 * inverseSqrt((dot(_e1912, _e1912) + 0.000001f)));
let _e1921 = CHW;
let _e1923 = mix(vec3<f32>(0.417f, -0.895f, 0.158f), ((_e1916 * 0.5f) + (cross(_e1890, _e1916) * 0.866f)), vec3(_e1921));
let _e1926 = CHW;
let _e1931 = CHW;
let _e1933 = mix(vec3<f32>(3.511f, -2.786f, 2.18f), vec3<f32>(dot(_e1907, _e1916), dot(_e1907, _e1923), dot(_e1907, mix(vec3<f32>(0.81177837f, 0.44488627f, 0.37760538f), _e1890, vec3(_e1926)))), vec3(_e1931));
let _e1936 = CHSP;
let _e1939 = a1_7[1u];
let _e1942 = CHW;
let _e1943 = CHOS;
if false {
phi_13007_ = _e1881;
} else {
let _e1948 = CHW;
phi_13007_ = (_e1881 / max(min((5f * _e1948), 1f), 0.2f));
}
let _e1954 = phi_13007_;
let _e1956 = CHWIDE;
if false {
let _e1960 = given.uOwn[0i];
phi_13008_ = (1f - (0.55f * min(_e1960, 0f)));
} else {
let _e1966 = given.uOwn[0i];
phi_13008_ = max((1f + (1.25f * min(_e1966, 0f))), 0f);
}
let _e1972 = phi_13008_;
let _e1973 = ((vec3<f32>(0.5f, 0.46f, 0.56f) * _e1956) * _e1972);
chA[7i] = _e1916;
chB[7i] = _e1923;
chX[7i] = (cross(_e1916, _e1923) * 1.1547f);
chC[7i] = vec4<f32>(_e1933.x, _e1933.y, _e1933.z, _e1881);
chW[7i] = vec4<f32>(_e1973.x, _e1973.y, _e1973.z, 1.1f);
chK[7i] = vec2<f32>((((0.98f * _e1936) * mix(1f, select(1f, -1f, (_e1939 < 0f)), max(_e1942, _e1943))) / _e1881), _e1954);
if _e1023 {
let _e1988 = CHOS;
let _e1990 = CHSP;
phi_13009_ = ((1f - _e1988) * _e1990);
} else {
phi_13009_ = 0f;
}
let _e1993 = phi_13009_;
if _e1023 {
let _e1994 = CHSP;
let _e1996 = CHOS;
phi_13010_ = mix(mix(8f, 3.984f, _e1994), 1.80736f, _e1996);
} else {
phi_13010_ = 1.96f;
}
let _e1999 = phi_13010_;
let _e2000 = CHW;
let _e2001 = mix(7.03f, _e1999, _e2000);
if _e1023 {
phi_13011_ = vec3<f32>(-0.0852f, 1f, -0.00832f);
} else {
phi_13011_ = vec3<f32>(0.41471824f, 0.686f, -0.3776f);
}
let _e2003 = phi_13011_;
let _e2010 = ((_e2003 * inverseSqrt(dot(_e2003, _e2003))) * select(1f, -1f, (dot(vec3<f32>(0.56246245f, 0.74665093f, 0.355658f), _e2003) < 0f)));
a1_8 = _e2010;
if _e1023 {
let _e2013 = CHSP;
let _e2014 = CHOS;
phi_13012_ = vec3<f32>(5.0385485f, mix(mix(1.5f, ((_e1999 * 0.92f) - 3.1f), max(_e2013, _e2014)), (6.6f - _e1999), _e1993), 14.68f);
} else {
let _e2021 = a1_8[1u];
phi_13012_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e2010 * select(0.95f, -0.95f, (_e2021 < 0f))) * _e1999));
}
let _e2028 = phi_13012_;
let _e2031 = CHW;
let _e2033 = (vec3<f32>(0.076f, -0.475f, 0.877f) - ((_e2010 * dot(vec3<f32>(0.076f, -0.475f, 0.877f), _e2010)) * _e2031));
let _e2037 = (_e2033 * inverseSqrt((dot(_e2033, _e2033) + 0.000001f)));
let _e2042 = CHW;
let _e2044 = mix(vec3<f32>(0.751f, -0.641f, 0.158f), ((_e2037 * 0.5f) + (cross(_e2010, _e2037) * 0.866f)), vec3(_e2042));
let _e2047 = CHW;
let _e2052 = CHW;
let _e2054 = mix(vec3<f32>(12.026f, -4.285f, 5.924f), vec3<f32>(dot(_e2028, _e2037), dot(_e2028, _e2044), dot(_e2028, mix(vec3<f32>(0.56246245f, 0.74665093f, 0.355658f), _e2010, vec3(_e2047)))), vec3(_e2052));
let _e2057 = CHSP;
let _e2060 = a1_8[1u];
let _e2066 = CHW;
let _e2067 = CHOS;
if false {
phi_13013_ = _e2001;
} else {
let _e2072 = CHW;
phi_13013_ = (_e2001 / max(min((5f * _e2072), 1f), 0.2f));
}
let _e2078 = phi_13013_;
let _e2080 = CHWIDE;
if false {
let _e2084 = given.uOwn[0i];
phi_13014_ = (1f - (0.55f * min(_e2084, 0f)));
} else {
let _e2090 = given.uOwn[0i];
phi_13014_ = max((1f + (1.25f * min(_e2090, 0f))), 0f);
}
let _e2096 = phi_13014_;
let _e2097 = ((vec3<f32>(0.4f, 0.46f, 0.36f) * _e2080) * _e2096);
chA[8i] = _e2037;
chB[8i] = _e2044;
chX[8i] = (cross(_e2037, _e2044) * 1.1547f);
chC[8i] = vec4<f32>(_e2054.x, _e2054.y, _e2054.z, _e2001);
chW[8i] = vec4<f32>(_e2097.x, _e2097.y, _e2097.z, 1.1f);
chK[8i] = vec2<f32>((((0.98f * _e2057) * mix(1f, (select(1f, -1f, (_e2060 < 0f)) * (1f - (2f * _e1993))), max(_e2066, _e2067))) / _e2001), _e2078);
if _e1023 {
let _e2112 = CHOS;
let _e2114 = CHSP;
}
if _e1023 {
let _e2116 = CHSP;
let _e2118 = CHOS;
phi_13016_ = mix(mix(8f, 5.192f, _e2116), 5.16409f, _e2118);
} else {
phi_13016_ = 3.0925f;
}
let _e2121 = phi_13016_;
let _e2122 = CHW;
let _e2123 = mix(1.12f, _e2121, _e2122);
if _e1023 {
phi_13017_ = vec3<f32>(0.0384f, 1f, 0.05264f);
} else {
phi_13017_ = vec3<f32>(-0.106941864f, 0.97175f, -0.2248f);
}
let _e2125 = phi_13017_;
let _e2132 = ((_e2125 * inverseSqrt(dot(_e2125, _e2125))) * select(1f, -1f, (dot(vec3<f32>(0.37959376f, 0.91516787f, -0.13406645f), _e2125) < 0f)));
a1_9 = _e2132;
if _e1023 {
let _e2135 = CHSP;
let _e2136 = CHOS;
phi_13018_ = vec3<f32>(-0.8519282f, mix(1.5f, ((_e2121 * 0.92f) - 3.1f), max(_e2135, _e2136)), 8.065f);
} else {
let _e2142 = a1_9[1u];
phi_13018_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e2132 * select(0.95f, -0.95f, (_e2142 < 0f))) * _e2121));
}
let _e2149 = phi_13018_;
let _e2152 = CHW;
let _e2154 = (vec3<f32>(0.878f, -0.311f, 0.363f) - ((_e2132 * dot(vec3<f32>(0.878f, -0.311f, 0.363f), _e2132)) * _e2152));
let _e2158 = (_e2154 * inverseSqrt((dot(_e2154, _e2154) + 0.000001f)));
let _e2163 = CHW;
let _e2165 = mix(vec3<f32>(0.691f, -0.377f, -0.617f), ((_e2158 * 0.5f) + (cross(_e2132, _e2158) * 0.866f)), vec3(_e2163));
let _e2168 = CHW;
let _e2173 = CHW;
let _e2175 = mix(vec3<f32>(1.106f, -4.664f, -3.681f), vec3<f32>(dot(_e2149, _e2158), dot(_e2149, _e2165), dot(_e2149, mix(vec3<f32>(0.37959376f, 0.91516787f, -0.13406645f), _e2132, vec3(_e2168)))), vec3(_e2173));
let _e2178 = CHSP;
let _e2181 = a1_9[1u];
let _e2184 = CHW;
let _e2185 = CHOS;
if true {
phi_13019_ = _e2123;
} else {
let _e2190 = CHW;
phi_13019_ = (_e2123 / max(min((5f * _e2190), 1f), 0.2f));
}
let _e2196 = phi_13019_;
let _e2198 = CHWIDE;
if false {
let _e2202 = given.uOwn[0i];
phi_13020_ = (1f - (0.55f * min(_e2202, 0f)));
} else {
let _e2208 = given.uOwn[0i];
phi_13020_ = max((1f + (1.25f * min(_e2208, 0f))), 0f);
}
let _e2214 = phi_13020_;
let _e2215 = ((vec3<f32>(0.26f, 0.22f, 0.3f) * _e2198) * _e2214);
chA[9i] = _e2158;
chB[9i] = _e2165;
chX[9i] = (cross(_e2158, _e2165) * 1.1547f);
chC[9i] = vec4<f32>(_e2175.x, _e2175.y, _e2175.z, _e2123);
chW[9i] = vec4<f32>(_e2215.x, _e2215.y, _e2215.z, 0.9f);
chK[9i] = vec2<f32>((((0.98f * _e2178) * mix(1f, select(1f, -1f, (_e2181 < 0f)), max(_e2184, _e2185))) / _e2123), _e2196);
}
} else {
chA[0i] = vec3<f32>(-0.689f, -0.046f, -0.724f);
chB[0i] = vec3<f32>(-0.694f, -0.719f, 0.016f);
chC[0i] = vec4<f32>(-7.522f, -1.062f, 7.007f, 11.129f);
chW[0i] = vec4<f32>(0.86f, 0.74f, 0.98f, 0f);
chA[1i] = vec3<f32>(0.291f, -0.837f, 0.463f);
chB[1i] = vec3<f32>(0.598f, -0.649f, -0.47f);
chC[1i] = vec4<f32>(3.686f, -7.642f, 2.565f, 14.976f);
chW[1i] = vec4<f32>(0.66f, 0.8f, 0.6f, 0f);
chA[2i] = vec3<f32>(-0.636f, 0.045f, -0.771f);
chB[2i] = vec3<f32>(-0.947f, -0.3f, 0.115f);
chC[2i] = vec4<f32>(-4.165f, 5.831f, 6.734f, 6.311f);
chW[2i] = vec4<f32>(0.5f, 0.4f, 0.46f, 0f);
chA[3i] = vec3<f32>(-0.419f, -0.157f, 0.894f);
chB[3i] = vec3<f32>(0.546f, -0.375f, 0.75f);
chC[3i] = vec4<f32>(6.642f, 11.689f, 7.984f, 6.962f);
chW[3i] = vec4<f32>(0.52f, 0.62f, 0.5f, 0f);
chA[5i] = vec3<f32>(-0.019f, -0.776f, 0.63f);
chB[5i] = vec3<f32>(-0.32f, -0.893f, -0.317f);
chC[5i] = vec4<f32>(9.761f, -3.712f, -4.362f, 11.037f);
chW[5i] = vec4<f32>(0.46f, 0.4f, 0.52f, 0f);
chA[6i] = vec3<f32>(-0.576f, -0.392f, -0.717f);
chB[6i] = vec3<f32>(-0.588f, -0.783f, 0.203f);
chC[6i] = vec4<f32>(-13.808f, 3.889f, 8.891f, 8.844f);
chW[6i] = vec4<f32>(0.42f, 0.5f, 0.44f, 0f);
chA[7i] = vec3<f32>(-0.145f, -0.473f, 0.869f);
chB[7i] = vec3<f32>(0.417f, -0.895f, 0.158f);
chC[7i] = vec4<f32>(3.511f, -2.786f, 2.18f, 5.17f);
chW[7i] = vec4<f32>(0.5f, 0.46f, 0.56f, 0f);
chA[8i] = vec3<f32>(0.076f, -0.475f, 0.877f);
chB[8i] = vec3<f32>(0.751f, -0.641f, 0.158f);
chC[8i] = vec4<f32>(12.026f, -4.285f, 5.924f, 7.03f);
chW[8i] = vec4<f32>(0.4f, 0.46f, 0.36f, 0f);
chA[4i] = vec3<f32>(0.565f, -0.522f, -0.639f);
chB[4i] = vec3<f32>(0.492f, -0.811f, 0.316f);
chC[4i] = vec4<f32>(-3.788f, 3.53f, -12.836f, 7.734f);
chW[4i] = vec4<f32>(0.34f, 0.28f, 0.38f, 1.5f);
chA[9i] = vec3<f32>(0.878f, -0.311f, 0.363f);
chB[9i] = vec3<f32>(0.691f, -0.377f, -0.617f);
chC[9i] = vec4<f32>(1.106f, -4.664f, -3.681f, 1.12f);
chW[9i] = vec4<f32>(0.26f, 0.22f, 0.3f, 0.9f);
}
let _e2270 = CHMOVED;
let _e2271 = chGeo;
let _e2273 = (_e2270 && !(_e2271));
let _e2274 = chGeo;
let _e2275 = CHOP;
let _e2276 = select(_e2275, 0f, _e2274);
let _e2278 = given.uTravel;
let _e2281 = given.uCue;
let _e2284 = ((4f * _e2281) * (1f - _e2281));
let _e2286 = given.uTime;
let _e2288 = sin((_e2286 * 0.05f));
let _e2291 = sin((_e2278 * 0.03f));
let _e2293 = (_e2278 * 0.021f);
ro_2 = vec3<f32>((0.35f * _e2291), (0.12f * sin((_e2293 + 1f))), (0.4f * sin((_e2278 * 0.0128999995f))));
let _e2302 = (*p_4)[0u];
let _e2306 = (*p_4)[1u];
rd_2 = vec3<f32>((_e2302 - (0.03f * _e2291)), (_e2306 + 0.03f), 1f);
let _e2310 = given.uTone;
let _e2314 = given.uLevel;
chKeyC = (mix(vec3<f32>(1f, 0.95f, 0.86f), vec3<f32>(0.8f, 0.95f, 1.15f), vec3(_e2310)) * ((46f + (18f * _e2314)) + (16f * _e2281)));
let _e2321 = given.uLow;
let _e2325 = given.uMic;
chFarC = (vec3<f32>(1f, 0.56f, 0.22f) * ((8f + (12f * _e2321)) + (3f * _e2325)));
let _e2329 = (0.5f * _e2288);
chKey = (vec3<f32>((-0.9f + _e2329), 2.5f, 14.6f) + (vec3<f32>(4f, -1.2f, 0f) * _e2284));
chFar = vec3<f32>(-3.25f, -1.5f, 14.6f);
let _e2334 = chGeo;
if _e2334 {
let _e2335 = chG;
ro_2 = (vec3<f32>((0.2f + (0.1f * _e2291)), (0.14f + (0.05f * sin(_e2293))), -2.1f) * _e2335);
let _e2343 = (*p_4)[0u];
let _e2347 = ro_2[0u];
let _e2348 = chG;
let _e2352 = (*p_4)[1u];
let _e2356 = ro_2[1u];
let _e2357 = chG;
rd_2 = vec3<f32>((((_e2343 + 0.2f) * 0.625f) - ((_e2347 / _e2348) * 0.43478262f)), (((_e2352 + 0.07f) * 0.8333333f) - ((_e2356 / _e2357) * 0.43478262f)), 1f);
chKey = (vec3<f32>((-4.6f + _e2329), 4.6f, -3.4f) + (vec3<f32>(8f, 1f, 0f) * _e2284));
let _e2366 = chKeyC;
chKeyC = (_e2366 * 1.15f);
chFar = vec3<f32>(1.6f, -1.2f, 4.4f);
let _e2368 = chFarC;
chFarC = (_e2368 * 0.25f);
}
let _e2372 = given.uOwn[4i];
if (_e2372 != 0f) {
let _e2374 = chKey;
let _e2375 = chGeo;
if _e2375 {
phi_13021_ = vec3<f32>((-3f + _e2329), 6.5f, -7f);
} else {
phi_13021_ = vec3<f32>((-5f + (0.8f * _e2288)), 10f, 5f);
}
let _e2382 = phi_13021_;
let _e2383 = CHDAY;
chKey = mix(_e2374, _e2382, vec3(_e2383));
let _e2386 = CHDAY;
let _e2387 = chGeo;
let _e2391 = CHOWN;
let _e2395 = chKeyC;
chKeyC = (_e2395 * ((1f + (_e2386 * select(2.6f, 2.2f, _e2387))) * (1f - (0.9f * _e2391))));
let _e2397 = CHOWN;
let _e2400 = chFarC;
chFarC = (_e2400 * (1f - (0.85f * _e2397)));
}
let _e2402 = CHWET;
let _e2404 = chGeo;
if ((_e2402 > 0f) && _e2404) {
let _e2406 = chKey;
let _e2412 = CHWET;
chKey = mix(_e2406, (vec3<f32>((0.8f + (0.6f * _e2288)), 0.3f, 3.1f) + (vec3<f32>(1.2f, 0.5f, 0f) * _e2284)), vec3(_e2412));
let _e2415 = CHWET;
let _e2418 = chKeyC;
chKeyC = (_e2418 * (1f - (0.86f * _e2415)));
}
let _e2420 = CHMOVED;
if (_e2420 && _e2273) {
let _e2423 = given.uHits;
let _e2426 = chFarC;
chFarC = (_e2426 * (1f + (2.5f * _e2423)));
}
let _e2428 = CHLOW;
if (_e2428 > 0f) {
let _e2430 = chKey;
let _e2431 = chGeo;
if _e2431 {
phi_13022_ = vec3<f32>((6.2f + _e2288), -1.5f, -1.6f);
} else {
phi_13022_ = vec3<f32>((4.6f + (0.6f * _e2288)), -1.6f, 6f);
}
let _e2438 = phi_13022_;
let _e2439 = CHLOW;
chKey = mix(_e2430, _e2438, vec3(_e2439));
}
let _e2442 = CHHIGH;
let _e2444 = chGeo;
if ((_e2442 > 0f) && !(_e2444)) {
let _e2447 = CHHIGH;
let _e2449 = ro_2;
ro_2 = (_e2449 + (vec3<f32>(0f, 3.4f, 2.6f) * _e2447));
let _e2451 = CHHIGH;
param_11 = (-0.95f * _e2451);
let _e2453 = rot_f((&param_11));
let _e2454 = rd_2;
let _e2456 = (_e2453 * _e2454.yz);
rd_2[1u] = _e2456.x;
rd_2[2u] = _e2456.y;
}
let _e2461 = rd_2;
rd_2 = normalize(_e2461);
let _e2463 = CHWET;
let _e2465 = chGeo;
let _e2467 = ((_e2463 > 0f) && !(_e2465));
phi_4514_ = _e2467;
if _e2467 {
let _e2469 = rd_2[1u];
phi_4514_ = (_e2469 < -0.001f);
}
let _e2472 = phi_4514_;
phi_13023_ = 10000f;
if _e2472 {
let _e2473 = CHWET;
let _e2476 = ro_2[1u];
let _e2479 = rd_2[1u];
phi_13023_ = ((mix(-4.2f, -1.75f, _e2473) - _e2476) / _e2479);
}
let _e2482 = phi_13023_;
let _e2483 = ro_2;
param_12 = _e2483;
let _e2484 = rd_2;
param_13 = _e2484;
param_14 = _e2482;
let _e2485 = chMarch_f((&param_12), (&param_13), (&param_14), (&param_15));
let _e2486 = min(_e2485, _e2482);
b1_ = vec3<f32>(9000f, 0f, 0f);
b2_ = vec3<f32>(9000f, 0f, 0f);
phi_14053_ = _e2486;
phi_13987_ = _e2482;
phi_13616_ = 10000f;
phi_13534_ = 1f;
phi_13258_ = 0f;
phi_13045_ = _e2486;
phi_13041_ = _e2486;
phi_13037_ = -1i;
phi_13033_ = -1i;
phi_13028_ = 1f;
phi_13025_ = 0i;
loop {
let _e2488 = phi_14053_;
let _e2490 = phi_13987_;
let _e2492 = phi_13616_;
let _e2494 = phi_13534_;
let _e2496 = phi_13258_;
let _e2498 = phi_13045_;
let _e2500 = phi_13041_;
let _e2502 = phi_13037_;
let _e2504 = phi_13033_;
let _e2506 = phi_13028_;
let _e2508 = phi_13025_;
local_19 = _e2496;
local_22 = _e2498;
local_24 = _e2500;
local_26 = _e2502;
local_28 = _e2504;
local_30 = _e2506;
local_11 = _e2494;
local_12 = _e2494;
local_13 = _e2494;
local_14 = _e2494;
let _e2510 = chGeo;
if ((_e2508 < 2i) && !(_e2510)) {
let _e2513 = ro_2;
let _e2514 = rd_2;
let _e2515 = (_e2508 > 0i);
phi_13615_ = _e2492;
phi_13614_ = _e2514;
phi_13613_ = _e2513;
if _e2515 {
let _e2516 = ro_2;
let _e2517 = rd_2;
let _e2522 = (_e2516 + (_e2517 * (_e2500 - select(0f, 0.08f, (_e2504 < 0i)))));
let _e2523 = chKey;
let _e2524 = (_e2523 - _e2522);
let _e2525 = length(_e2524);
phi_13615_ = _e2525;
phi_13614_ = (_e2524 / vec3(_e2525));
phi_13613_ = _e2522;
}
let _e2529 = phi_13615_;
let _e2531 = phi_13614_;
let _e2533 = phi_13613_;
let _e2534 = CHSP;
local_15 = _e2529;
if (_e2534 > 0f) {
phi_14129_ = 0f;
phi_13949_ = 0i;
loop {
let _e2537 = phi_14129_;
let _e2539 = phi_13949_;
local_18 = _e2537;
let _e2540 = CHM;
if (_e2539 < select(_e2540, 5i, _e2515)) {
let _e2544 = chW[_e2539];
W = _e2544;
let _e2546 = chC[_e2539];
C = _e2546;
let _e2548 = chA[_e2539];
let _e2550 = chB[_e2539];
let _e2552 = chX[_e2539];
let _e2554 = chK[_e2539];
K = _e2554;
let _e2559 = (vec2<f32>(dot(_e2533, _e2548), dot(_e2533, _e2550)) - _e2546.xy);
f_2 = _e2559;
let _e2560 = dot(_e2531, _e2548);
let _e2561 = dot(_e2531, _e2550);
g_2 = vec2<f32>(_e2560, _e2561);
let _e2565 = C[2u];
let _e2566 = (dot(_e2533, _e2552) - _e2565);
let _e2567 = dot(_e2531, _e2552);
let _e2569 = f_2[0u];
let _e2571 = f_2[1u];
let _e2577 = g_2[0u];
let _e2579 = g_2[1u];
let _e2582 = _e2544.xyz;
let _e2584 = K[0u];
let _e2588 = K[0u];
param_16 = vec3<f32>(_e2559.x, _e2559.y, (_e2569 - _e2571));
param_17 = vec3<f32>(_e2560, _e2561, (_e2577 - _e2579));
param_18 = (_e2582 * ((_e2584 * _e2566) - 1f));
param_19 = (_e2582 * (_e2588 * _e2567));
let _e2591 = chSix_f((&param_16), (&param_17), (&param_18), (&param_19));
s_1 = _e2591;
let _e2593 = W[3u];
let _e2594 = f_2[0u];
let _e2597 = W[3u];
let _e2598 = f_2[1u];
let _e2600 = f_2[0u];
let _e2606 = W[3u];
let _e2607 = g_2[0u];
let _e2610 = W[3u];
let _e2611 = g_2[1u];
let _e2613 = g_2[0u];
let _e2619 = (vec2<f32>((_e2567 + (_e2606 * _e2607)), (_e2567 + (_e2610 * ((0.69282f * _e2611) - (1.04641f * _e2613))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e2623 = K[1u];
e_1 = (abs((vec2<f32>(1f, 1f) / _e2619)) * _e2623);
o2_ = (vec2<f32>((_e2566 + (_e2593 * _e2594)), (_e2566 + (_e2597 * ((0.69282f * _e2598) - (1.04641f * _e2600))))) * (vec2<f32>(-1f, -1f) / _e2619));
let _e2628 = s_1[0u];
let _e2630 = o2_[0u];
let _e2632 = e_1[0u];
let _e2635 = o2_[1u];
let _e2637 = e_1[1u];
let _e2642 = s_1[1u];
let _e2643 = o2_[0u];
let _e2644 = e_1[0u];
let _e2646 = o2_[1u];
let _e2647 = e_1[1u];
s_1 = vec2<f32>(max(_e2628, max((_e2630 - _e2632), (_e2635 - _e2637))), min(_e2642, min((_e2643 + _e2644), (_e2646 + _e2647))));
let _e2652 = s_1[1u];
let _e2654 = s_1[0u];
let _e2659 = s_1[0u];
let _e2660 = s_1[1u];
let _e2661 = s_1[0u];
let _e2663 = s_1[0u];
let _e2668 = s_1[1u];
let _e2669 = s_1[0u];
let _e2672 = vec3<f32>((_e2659 + (10000f * (step(_e2660, _e2661) + step(_e2663, 0.1f)))), (_e2668 - _e2669), f32(_e2539));
h_3 = _e2672;
let _e2674 = h_3[0u];
let _e2676 = b1_[0u];
let _e2678 = b2_;
let _e2679 = h_3[0u];
let _e2681 = b2_[0u];
let _e2685 = b1_;
let _e2686 = vec3(step(_e2674, _e2676));
b2_ = mix(mix(_e2678, _e2672, vec3(step(_e2679, _e2681))), _e2685, _e2686);
b1_ = mix(_e2685, _e2672, _e2686);
local_17 = (_e2537 + max(0f, (min(_e2652, _e2529) - max(_e2654, 0.02f))));
continue;
} else {
break;
}
continuing {
let _e7369 = local_17;
phi_14129_ = _e7369;
phi_13949_ = (_e2539 + 1i);
}
}
let _e7429 = local_18;
phi_14839_ = _e7429;
} else {
let _e2690 = CHMOVED;
if _e2690 {
let _e2693 = given.uOwn[1i];
let _e2694 = (_e2693 > 0f);
if _e2694 {
let _e2695 = CHOS;
let _e2697 = CHSP;
}
if _e2694 {
let _e2699 = CHSP;
let _e2701 = CHOS;
phi_13619_ = mix(mix(8f, 3.92f, _e2699), 2.544f, _e2701);
} else {
phi_13619_ = 3f;
}
let _e2704 = phi_13619_;
let _e2705 = CHW;
let _e2706 = mix(11.129f, _e2704, _e2705);
if _e2694 {
phi_13620_ = vec3<f32>(-0.074f, 1f, -0.016f);
} else {
phi_13620_ = vec3<f32>(0.2833405f, 0.65f, -0.4f);
}
let _e2708 = phi_13620_;
let _e2715 = ((_e2708 * inverseSqrt(dot(_e2708, _e2708))) * select(1f, -1f, (dot(vec3<f32>(-0.60193586f, 0.59291536f, 0.53516537f), _e2708) < 0f)));
a1_10 = _e2715;
if _e2694 {
let _e2718 = CHSP;
let _e2719 = CHOS;
phi_13621_ = vec3<f32>(3.643634f, mix(1.5f, ((_e2704 * 0.92f) - 3.1f), max(_e2718, _e2719)), 4.6f);
} else {
let _e2725 = a1_10[1u];
phi_13621_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e2715 * select(0.95f, -0.95f, (_e2725 < 0f))) * _e2704));
}
let _e2732 = phi_13621_;
let _e2735 = CHW;
let _e2737 = (vec3<f32>(-0.689f, -0.046f, -0.724f) - ((_e2715 * dot(vec3<f32>(-0.689f, -0.046f, -0.724f), _e2715)) * _e2735));
let _e2741 = (_e2737 * inverseSqrt((dot(_e2737, _e2737) + 0.000001f)));
let _e2746 = CHW;
let _e2748 = mix(vec3<f32>(-0.694f, -0.719f, 0.016f), ((_e2741 * 0.5f) + (cross(_e2715, _e2741) * 0.866f)), vec3(_e2746));
let _e2751 = CHW;
let _e2756 = CHW;
let _e2758 = mix(vec3<f32>(-7.522f, -1.062f, 7.007f), vec3<f32>(dot(_e2732, _e2741), dot(_e2732, _e2748), dot(_e2732, mix(vec3<f32>(-0.60193586f, 0.59291536f, 0.53516537f), _e2715, vec3(_e2751)))), vec3(_e2756));
aC = _e2758;
let _e2760 = (cross(_e2741, _e2748) * 1.1547f);
let _e2761 = CHSP;
let _e2764 = a1_10[1u];
let _e2767 = CHW;
let _e2768 = CHOS;
if false {
phi_13622_ = _e2706;
} else {
let _e2773 = CHW;
phi_13622_ = (_e2706 / max(min((5f * _e2773), 1f), 0.2f));
}
let _e2779 = phi_13622_;
aK = vec2<f32>((((0.98f * _e2761) * mix(1f, select(1f, -1f, (_e2764 < 0f)), max(_e2767, _e2768))) / _e2706), _e2779);
let _e2781 = CHWIDE;
if true {
let _e2785 = given.uOwn[0i];
phi_13623_ = (1f - (0.55f * min(_e2785, 0f)));
} else {
let _e2791 = given.uOwn[0i];
phi_13623_ = max((1f + (1.25f * min(_e2791, 0f))), 0f);
}
let _e2797 = phi_13623_;
let _e2798 = ((vec3<f32>(0.86f, 0.74f, 0.98f) * _e2781) * _e2797);
let _e2802 = vec4<f32>(_e2798.x, _e2798.y, _e2798.z, 1.1f);
aW = _e2802;
let _e2807 = (vec2<f32>(dot(_e2533, _e2741), dot(_e2533, _e2748)) - _e2758.xy);
f_2 = _e2807;
let _e2808 = dot(_e2531, _e2741);
let _e2809 = dot(_e2531, _e2748);
g_2 = vec2<f32>(_e2808, _e2809);
let _e2813 = aC[2u];
let _e2814 = (dot(_e2533, _e2760) - _e2813);
let _e2815 = dot(_e2531, _e2760);
let _e2817 = f_2[0u];
let _e2819 = f_2[1u];
let _e2825 = g_2[0u];
let _e2827 = g_2[1u];
param_20 = vec3<f32>(_e2807.x, _e2807.y, (_e2817 - _e2819));
param_21 = vec3<f32>(_e2808, _e2809, (_e2825 - _e2827));
param_22 = _e2802.xyz;
let _e2831 = chSpan_f((&param_20), (&param_21), (&param_22));
s_1 = _e2831;
let _e2833 = aW[3u];
let _e2834 = f_2[0u];
let _e2837 = aW[3u];
let _e2838 = f_2[1u];
let _e2840 = f_2[0u];
let _e2846 = aW[3u];
let _e2847 = g_2[0u];
let _e2850 = aW[3u];
let _e2851 = g_2[1u];
let _e2853 = g_2[0u];
let _e2859 = (vec2<f32>((_e2815 + (_e2846 * _e2847)), (_e2815 + (_e2850 * ((0.69282f * _e2851) - (1.04641f * _e2853))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e2863 = aK[1u];
e_2 = (abs((vec2<f32>(1f, 1f) / _e2859)) * _e2863);
o2_1 = (vec2<f32>((_e2814 + (_e2833 * _e2834)), (_e2814 + (_e2837 * ((0.69282f * _e2838) - (1.04641f * _e2840))))) * (vec2<f32>(-1f, -1f) / _e2859));
let _e2868 = s_1[0u];
let _e2870 = o2_1[0u];
let _e2872 = e_2[0u];
let _e2875 = o2_1[1u];
let _e2877 = e_2[1u];
let _e2882 = s_1[1u];
let _e2883 = o2_1[0u];
let _e2884 = e_2[0u];
let _e2886 = o2_1[1u];
let _e2887 = e_2[1u];
s_1 = vec2<f32>(max(_e2868, max((_e2870 - _e2872), (_e2875 - _e2877))), min(_e2882, min((_e2883 + _e2884), (_e2886 + _e2887))));
let _e2892 = s_1[1u];
let _e2894 = s_1[0u];
let _e2898 = s_1[0u];
let _e2899 = s_1[1u];
let _e2900 = s_1[0u];
let _e2902 = s_1[0u];
let _e2907 = s_1[1u];
let _e2908 = s_1[0u];
let _e2910 = vec3<f32>((_e2898 + (10000f * (step(_e2899, _e2900) + step(_e2902, 0.1f)))), (_e2907 - _e2908), 0f);
h_3 = _e2910;
let _e2912 = h_3[0u];
let _e2914 = b1_[0u];
let _e2916 = b2_;
let _e2917 = h_3[0u];
let _e2919 = b2_[0u];
let _e2923 = b1_;
let _e2924 = vec3(step(_e2912, _e2914));
b2_ = mix(mix(_e2916, _e2910, vec3(step(_e2917, _e2919))), _e2923, _e2924);
b1_ = mix(_e2923, _e2910, _e2924);
if _e2694 {
let _e2927 = CHOS;
let _e2929 = CHSP;
phi_13648_ = ((1f - _e2927) * _e2929);
} else {
phi_13648_ = 0f;
}
let _e2932 = phi_13648_;
if _e2694 {
let _e2933 = CHSP;
let _e2935 = CHOS;
phi_13649_ = mix(mix(8f, 5.128f, _e2933), 5.68329f, _e2935);
} else {
phi_13649_ = 4.1325f;
}
let _e2938 = phi_13649_;
let _e2939 = CHW;
let _e2940 = mix(14.976f, _e2938, _e2939);
if _e2694 {
phi_13650_ = vec3<f32>(0.0496f, 1f, 0.04496f);
} else {
phi_13650_ = vec3<f32>(0.2448956f, 0.93575f, -0.2472f);
}
let _e2942 = phi_13650_;
let _e2949 = ((_e2942 * inverseSqrt(dot(_e2942, _e2942))) * select(1f, -1f, (dot(vec3<f32>(0.80121976f, 0.47763473f, 0.35988188f), _e2942) < 0f)));
a1_11 = _e2949;
if _e2694 {
let _e2952 = CHSP;
let _e2953 = CHOS;
phi_13651_ = vec3<f32>(1.612062f, mix(mix(1.5f, ((_e2938 * 0.92f) - 3.1f), max(_e2952, _e2953)), (6.6f - _e2938), _e2932), 8.485f);
} else {
let _e2960 = a1_11[1u];
phi_13651_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e2949 * select(0.95f, -0.95f, (_e2960 < 0f))) * _e2938));
}
let _e2967 = phi_13651_;
let _e2970 = CHW;
let _e2972 = (vec3<f32>(0.291f, -0.837f, 0.463f) - ((_e2949 * dot(vec3<f32>(0.291f, -0.837f, 0.463f), _e2949)) * _e2970));
let _e2976 = (_e2972 * inverseSqrt((dot(_e2972, _e2972) + 0.000001f)));
let _e2981 = CHW;
let _e2983 = mix(vec3<f32>(0.598f, -0.649f, -0.47f), ((_e2976 * 0.5f) + (cross(_e2949, _e2976) * 0.866f)), vec3(_e2981));
let _e2986 = CHW;
let _e2991 = CHW;
let _e2993 = mix(vec3<f32>(3.686f, -7.642f, 2.565f), vec3<f32>(dot(_e2967, _e2976), dot(_e2967, _e2983), dot(_e2967, mix(vec3<f32>(0.80121976f, 0.47763473f, 0.35988188f), _e2949, vec3(_e2986)))), vec3(_e2991));
aC_1 = _e2993;
let _e2995 = (cross(_e2976, _e2983) * 1.1547f);
let _e2996 = CHSP;
let _e2999 = a1_11[1u];
let _e3005 = CHW;
let _e3006 = CHOS;
if false {
phi_13652_ = _e2940;
} else {
let _e3011 = CHW;
phi_13652_ = (_e2940 / max(min((5f * _e3011), 1f), 0.2f));
}
let _e3017 = phi_13652_;
aK_1 = vec2<f32>((((0.98f * _e2996) * mix(1f, (select(1f, -1f, (_e2999 < 0f)) * (1f - (2f * _e2932))), max(_e3005, _e3006))) / _e2940), _e3017);
let _e3019 = CHWIDE;
if true {
let _e3023 = given.uOwn[0i];
phi_13653_ = (1f - (0.55f * min(_e3023, 0f)));
} else {
let _e3029 = given.uOwn[0i];
phi_13653_ = max((1f + (1.25f * min(_e3029, 0f))), 0f);
}
let _e3035 = phi_13653_;
let _e3036 = ((vec3<f32>(0.66f, 0.8f, 0.6f) * _e3019) * _e3035);
let _e3040 = vec4<f32>(_e3036.x, _e3036.y, _e3036.z, 1.1f);
aW_1 = _e3040;
let _e3045 = (vec2<f32>(dot(_e2533, _e2976), dot(_e2533, _e2983)) - _e2993.xy);
f_2 = _e3045;
let _e3046 = dot(_e2531, _e2976);
let _e3047 = dot(_e2531, _e2983);
g_2 = vec2<f32>(_e3046, _e3047);
let _e3051 = aC_1[2u];
let _e3052 = (dot(_e2533, _e2995) - _e3051);
let _e3053 = dot(_e2531, _e2995);
let _e3054 = f_2[0u];
let _e3055 = f_2[1u];
let _e3060 = g_2[0u];
let _e3061 = g_2[1u];
param_23 = vec3<f32>(_e3045.x, _e3045.y, (_e3054 - _e3055));
param_24 = vec3<f32>(_e3046, _e3047, (_e3060 - _e3061));
param_25 = _e3040.xyz;
let _e3065 = chSpan_f((&param_23), (&param_24), (&param_25));
s_1 = _e3065;
let _e3067 = aW_1[3u];
let _e3068 = f_2[0u];
let _e3071 = aW_1[3u];
let _e3072 = f_2[1u];
let _e3074 = f_2[0u];
let _e3080 = aW_1[3u];
let _e3081 = g_2[0u];
let _e3084 = aW_1[3u];
let _e3085 = g_2[1u];
let _e3087 = g_2[0u];
let _e3093 = (vec2<f32>((_e3053 + (_e3080 * _e3081)), (_e3053 + (_e3084 * ((0.69282f * _e3085) - (1.04641f * _e3087))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e3097 = aK_1[1u];
e_3 = (abs((vec2<f32>(1f, 1f) / _e3093)) * _e3097);
o2_2 = (vec2<f32>((_e3052 + (_e3067 * _e3068)), (_e3052 + (_e3071 * ((0.69282f * _e3072) - (1.04641f * _e3074))))) * (vec2<f32>(-1f, -1f) / _e3093));
let _e3101 = s_1[0u];
let _e3103 = o2_2[0u];
let _e3105 = e_3[0u];
let _e3108 = o2_2[1u];
let _e3110 = e_3[1u];
let _e3114 = s_1[1u];
let _e3115 = o2_2[0u];
let _e3116 = e_3[0u];
let _e3118 = o2_2[1u];
let _e3119 = e_3[1u];
s_1 = vec2<f32>(max(_e3101, max((_e3103 - _e3105), (_e3108 - _e3110))), min(_e3114, min((_e3115 + _e3116), (_e3118 + _e3119))));
let _e3124 = s_1[1u];
let _e3126 = s_1[0u];
let _e3131 = s_1[0u];
let _e3132 = s_1[1u];
let _e3133 = s_1[0u];
let _e3135 = s_1[0u];
let _e3140 = s_1[1u];
let _e3141 = s_1[0u];
let _e3143 = vec3<f32>((_e3131 + (10000f * (step(_e3132, _e3133) + step(_e3135, 0.1f)))), (_e3140 - _e3141), 1f);
h_3 = _e3143;
let _e3144 = h_3[0u];
let _e3145 = b1_[0u];
let _e3147 = b2_;
let _e3148 = h_3[0u];
let _e3149 = b2_[0u];
let _e3153 = b1_;
let _e3154 = vec3(step(_e3144, _e3145));
b2_ = mix(mix(_e3147, _e3143, vec3(step(_e3148, _e3149))), _e3153, _e3154);
b1_ = mix(_e3153, _e3143, _e3154);
if _e2694 {
let _e3157 = CHOS;
let _e3159 = CHSP;
}
if _e2694 {
let _e3161 = CHSP;
let _e3163 = CHOS;
phi_13679_ = mix(mix(8f, 4.736f, _e3161), 4.2147603f, _e3163);
} else {
phi_13679_ = 3.7649999f;
}
let _e3166 = phi_13679_;
let _e3167 = CHW;
let _e3168 = mix(6.311f, _e3166, _e3167);
if _e2694 {
phi_13680_ = vec3<f32>(-0.0268f, 1f, -0.05408f);
} else {
phi_13680_ = vec3<f32>(-0.6293607f, 0.4715f, -0.0944f);
}
let _e3170 = phi_13680_;
let _e3177 = ((_e3170 * inverseSqrt(dot(_e3170, _e3170))) * select(1f, -1f, (dot(vec3<f32>(-0.26110655f, 0.92754394f, 0.2695243f), _e3170) < 0f)));
a1_12 = _e3177;
if _e2694 {
let _e3180 = CHSP;
let _e3181 = CHOS;
phi_13681_ = vec3<f32>(-6.5549383f, mix(1.5f, ((_e3166 * 0.92f) - 3.1f), max(_e3180, _e3181)), 12.37f);
} else {
let _e3187 = a1_12[1u];
phi_13681_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e3177 * select(0.95f, -0.95f, (_e3187 < 0f))) * _e3166));
}
let _e3194 = phi_13681_;
let _e3197 = CHW;
let _e3199 = (vec3<f32>(-0.636f, 0.045f, -0.771f) - ((_e3177 * dot(vec3<f32>(-0.636f, 0.045f, -0.771f), _e3177)) * _e3197));
let _e3203 = (_e3199 * inverseSqrt((dot(_e3199, _e3199) + 0.000001f)));
let _e3208 = CHW;
let _e3210 = mix(vec3<f32>(-0.947f, -0.3f, 0.115f), ((_e3203 * 0.5f) + (cross(_e3177, _e3203) * 0.866f)), vec3(_e3208));
let _e3213 = CHW;
let _e3218 = CHW;
let _e3220 = mix(vec3<f32>(-4.165f, 5.831f, 6.734f), vec3<f32>(dot(_e3194, _e3203), dot(_e3194, _e3210), dot(_e3194, mix(vec3<f32>(-0.26110655f, 0.92754394f, 0.2695243f), _e3177, vec3(_e3213)))), vec3(_e3218));
aC_2 = _e3220;
let _e3222 = (cross(_e3203, _e3210) * 1.1547f);
let _e3223 = CHSP;
let _e3226 = a1_12[1u];
let _e3229 = CHW;
let _e3230 = CHOS;
if false {
phi_13682_ = _e3168;
} else {
let _e3235 = CHW;
phi_13682_ = (_e3168 / max(min((5f * _e3235), 1f), 0.2f));
}
let _e3241 = phi_13682_;
aK_2 = vec2<f32>((((0.98f * _e3223) * mix(1f, select(1f, -1f, (_e3226 < 0f)), max(_e3229, _e3230))) / _e3168), _e3241);
let _e3243 = CHWIDE;
if true {
let _e3247 = given.uOwn[0i];
phi_13683_ = (1f - (0.55f * min(_e3247, 0f)));
} else {
let _e3253 = given.uOwn[0i];
phi_13683_ = max((1f + (1.25f * min(_e3253, 0f))), 0f);
}
let _e3259 = phi_13683_;
let _e3260 = ((vec3<f32>(0.5f, 0.4f, 0.46f) * _e3243) * _e3259);
let _e3264 = vec4<f32>(_e3260.x, _e3260.y, _e3260.z, 1.1f);
aW_2 = _e3264;
let _e3269 = (vec2<f32>(dot(_e2533, _e3203), dot(_e2533, _e3210)) - _e3220.xy);
f_2 = _e3269;
let _e3270 = dot(_e2531, _e3203);
let _e3271 = dot(_e2531, _e3210);
g_2 = vec2<f32>(_e3270, _e3271);
let _e3275 = aC_2[2u];
let _e3276 = (dot(_e2533, _e3222) - _e3275);
let _e3277 = dot(_e2531, _e3222);
let _e3278 = f_2[0u];
let _e3279 = f_2[1u];
let _e3284 = g_2[0u];
let _e3285 = g_2[1u];
param_26 = vec3<f32>(_e3269.x, _e3269.y, (_e3278 - _e3279));
param_27 = vec3<f32>(_e3270, _e3271, (_e3284 - _e3285));
param_28 = _e3264.xyz;
let _e3289 = chSpan_f((&param_26), (&param_27), (&param_28));
s_1 = _e3289;
let _e3291 = aW_2[3u];
let _e3292 = f_2[0u];
let _e3295 = aW_2[3u];
let _e3296 = f_2[1u];
let _e3298 = f_2[0u];
let _e3304 = aW_2[3u];
let _e3305 = g_2[0u];
let _e3308 = aW_2[3u];
let _e3309 = g_2[1u];
let _e3311 = g_2[0u];
let _e3317 = (vec2<f32>((_e3277 + (_e3304 * _e3305)), (_e3277 + (_e3308 * ((0.69282f * _e3309) - (1.04641f * _e3311))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e3321 = aK_2[1u];
e_4 = (abs((vec2<f32>(1f, 1f) / _e3317)) * _e3321);
o2_3 = (vec2<f32>((_e3276 + (_e3291 * _e3292)), (_e3276 + (_e3295 * ((0.69282f * _e3296) - (1.04641f * _e3298))))) * (vec2<f32>(-1f, -1f) / _e3317));
let _e3325 = s_1[0u];
let _e3327 = o2_3[0u];
let _e3329 = e_4[0u];
let _e3332 = o2_3[1u];
let _e3334 = e_4[1u];
let _e3338 = s_1[1u];
let _e3339 = o2_3[0u];
let _e3340 = e_4[0u];
let _e3342 = o2_3[1u];
let _e3343 = e_4[1u];
s_1 = vec2<f32>(max(_e3325, max((_e3327 - _e3329), (_e3332 - _e3334))), min(_e3338, min((_e3339 + _e3340), (_e3342 + _e3343))));
let _e3348 = s_1[1u];
let _e3350 = s_1[0u];
let _e3355 = s_1[0u];
let _e3356 = s_1[1u];
let _e3357 = s_1[0u];
let _e3359 = s_1[0u];
let _e3364 = s_1[1u];
let _e3365 = s_1[0u];
let _e3367 = vec3<f32>((_e3355 + (10000f * (step(_e3356, _e3357) + step(_e3359, 0.1f)))), (_e3364 - _e3365), 2f);
h_3 = _e3367;
let _e3368 = h_3[0u];
let _e3369 = b1_[0u];
let _e3371 = b2_;
let _e3372 = h_3[0u];
let _e3373 = b2_[0u];
let _e3377 = b1_;
let _e3378 = vec3(step(_e3368, _e3369));
b2_ = mix(mix(_e3371, _e3367, vec3(step(_e3372, _e3373))), _e3377, _e3378);
b1_ = mix(_e3377, _e3367, _e3378);
if _e2694 {
let _e3381 = CHOS;
let _e3383 = CHSP;
phi_13708_ = ((1f - _e3381) * _e3383);
} else {
phi_13708_ = 0f;
}
let _e3386 = phi_13708_;
if _e2694 {
let _e3387 = CHSP;
let _e3389 = CHOS;
phi_13709_ = mix(mix(8f, 4.344f, _e3387), 3.17841f, _e3389);
} else {
phi_13709_ = 3.3975f;
}
let _e3392 = phi_13709_;
let _e3393 = CHW;
let _e3394 = mix(6.962f, _e3392, _e3393);
if _e2694 {
phi_13710_ = vec3<f32>(0.0968f, 1f, 0.00688f);
} else {
phi_13710_ = vec3<f32>(1.1747344f, 0.75725f, -0.3416f);
}
let _e3396 = phi_13710_;
let _e3403 = ((_e3396 * inverseSqrt(dot(_e3396, _e3396))) * select(1f, -1f, (dot(vec3<f32>(0.25114724f, 0.9265013f, 0.28041545f), _e3396) < 0f)));
a1_13 = _e3403;
if _e2694 {
let _e3406 = CHSP;
let _e3407 = CHOS;
phi_13711_ = vec3<f32>(6.931012f, mix(mix(1.5f, ((_e3392 * 0.92f) - 3.1f), max(_e3406, _e3407)), (6.6f - _e3392), _e3386), 5.755f);
} else {
let _e3414 = a1_13[1u];
phi_13711_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e3403 * select(0.95f, -0.95f, (_e3414 < 0f))) * _e3392));
}
let _e3421 = phi_13711_;
let _e3424 = CHW;
let _e3426 = (vec3<f32>(-0.419f, -0.157f, 0.894f) - ((_e3403 * dot(vec3<f32>(-0.419f, -0.157f, 0.894f), _e3403)) * _e3424));
let _e3430 = (_e3426 * inverseSqrt((dot(_e3426, _e3426) + 0.000001f)));
let _e3435 = CHW;
let _e3437 = mix(vec3<f32>(0.546f, -0.375f, 0.75f), ((_e3430 * 0.5f) + (cross(_e3403, _e3430) * 0.866f)), vec3(_e3435));
let _e3440 = CHW;
let _e3445 = CHW;
let _e3447 = mix(vec3<f32>(6.642f, 11.689f, 7.984f), vec3<f32>(dot(_e3421, _e3430), dot(_e3421, _e3437), dot(_e3421, mix(vec3<f32>(0.25114724f, 0.9265013f, 0.28041545f), _e3403, vec3(_e3440)))), vec3(_e3445));
aC_3 = _e3447;
let _e3449 = (cross(_e3430, _e3437) * 1.1547f);
let _e3450 = CHSP;
let _e3453 = a1_13[1u];
let _e3459 = CHW;
let _e3460 = CHOS;
if false {
phi_13712_ = _e3394;
} else {
let _e3465 = CHW;
phi_13712_ = (_e3394 / max(min((5f * _e3465), 1f), 0.2f));
}
let _e3471 = phi_13712_;
aK_3 = vec2<f32>((((0.98f * _e3450) * mix(1f, (select(1f, -1f, (_e3453 < 0f)) * (1f - (2f * _e3386))), max(_e3459, _e3460))) / _e3394), _e3471);
let _e3473 = CHWIDE;
if true {
let _e3477 = given.uOwn[0i];
phi_13713_ = (1f - (0.55f * min(_e3477, 0f)));
} else {
let _e3483 = given.uOwn[0i];
phi_13713_ = max((1f + (1.25f * min(_e3483, 0f))), 0f);
}
let _e3489 = phi_13713_;
let _e3490 = ((vec3<f32>(0.52f, 0.62f, 0.5f) * _e3473) * _e3489);
let _e3494 = vec4<f32>(_e3490.x, _e3490.y, _e3490.z, 1.1f);
aW_3 = _e3494;
let _e3499 = (vec2<f32>(dot(_e2533, _e3430), dot(_e2533, _e3437)) - _e3447.xy);
f_2 = _e3499;
let _e3500 = dot(_e2531, _e3430);
let _e3501 = dot(_e2531, _e3437);
g_2 = vec2<f32>(_e3500, _e3501);
let _e3505 = aC_3[2u];
let _e3506 = (dot(_e2533, _e3449) - _e3505);
let _e3507 = dot(_e2531, _e3449);
let _e3508 = f_2[0u];
let _e3509 = f_2[1u];
let _e3514 = g_2[0u];
let _e3515 = g_2[1u];
param_29 = vec3<f32>(_e3499.x, _e3499.y, (_e3508 - _e3509));
param_30 = vec3<f32>(_e3500, _e3501, (_e3514 - _e3515));
param_31 = _e3494.xyz;
let _e3519 = chSpan_f((&param_29), (&param_30), (&param_31));
s_1 = _e3519;
let _e3521 = aW_3[3u];
let _e3522 = f_2[0u];
let _e3525 = aW_3[3u];
let _e3526 = f_2[1u];
let _e3528 = f_2[0u];
let _e3534 = aW_3[3u];
let _e3535 = g_2[0u];
let _e3538 = aW_3[3u];
let _e3539 = g_2[1u];
let _e3541 = g_2[0u];
let _e3547 = (vec2<f32>((_e3507 + (_e3534 * _e3535)), (_e3507 + (_e3538 * ((0.69282f * _e3539) - (1.04641f * _e3541))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e3551 = aK_3[1u];
e_5 = (abs((vec2<f32>(1f, 1f) / _e3547)) * _e3551);
o2_4 = (vec2<f32>((_e3506 + (_e3521 * _e3522)), (_e3506 + (_e3525 * ((0.69282f * _e3526) - (1.04641f * _e3528))))) * (vec2<f32>(-1f, -1f) / _e3547));
let _e3555 = s_1[0u];
let _e3557 = o2_4[0u];
let _e3559 = e_5[0u];
let _e3562 = o2_4[1u];
let _e3564 = e_5[1u];
let _e3568 = s_1[1u];
let _e3569 = o2_4[0u];
let _e3570 = e_5[0u];
let _e3572 = o2_4[1u];
let _e3573 = e_5[1u];
s_1 = vec2<f32>(max(_e3555, max((_e3557 - _e3559), (_e3562 - _e3564))), min(_e3568, min((_e3569 + _e3570), (_e3572 + _e3573))));
let _e3578 = s_1[1u];
let _e3580 = s_1[0u];
let _e3585 = s_1[0u];
let _e3586 = s_1[1u];
let _e3587 = s_1[0u];
let _e3589 = s_1[0u];
let _e3594 = s_1[1u];
let _e3595 = s_1[0u];
let _e3597 = vec3<f32>((_e3585 + (10000f * (step(_e3586, _e3587) + step(_e3589, 0.1f)))), (_e3594 - _e3595), 3f);
h_3 = _e3597;
let _e3598 = h_3[0u];
let _e3599 = b1_[0u];
let _e3601 = b2_;
let _e3602 = h_3[0u];
let _e3603 = b2_[0u];
let _e3607 = b1_;
let _e3608 = vec3(step(_e3598, _e3599));
b2_ = mix(mix(_e3601, _e3597, vec3(step(_e3602, _e3603))), _e3607, _e3608);
b1_ = mix(_e3607, _e3597, _e3608);
if _e2694 {
let _e3611 = CHOS;
let _e3613 = CHSP;
}
if _e2694 {
let _e3615 = CHSP;
let _e3617 = CHOS;
phi_13739_ = mix(mix(8f, 3.952f, _e3615), 1.77424f, _e3617);
} else {
phi_13739_ = 1.93f;
}
let _e3620 = phi_13739_;
let _e3621 = CHW;
let _e3622 = mix(7.734f, _e3620, _e3621);
if _e2694 {
phi_13740_ = vec3<f32>(0.0204f, 1f, 0.06784f);
} else {
phi_13740_ = vec3<f32>(-0.5759401f, 1.043f, -0.1888f);
}
let _e3624 = phi_13740_;
let _e3631 = ((_e3624 * inverseSqrt(dot(_e3624, _e3624))) * select(1f, -1f, (dot(vec3<f32>(-0.7888691f, -0.56918395f, -0.23254618f), _e3624) < 0f)));
a1_14 = _e3631;
if _e2694 {
let _e3634 = CHSP;
let _e3635 = CHOS;
phi_13741_ = vec3<f32>(-5.0955763f, mix(1.5f, ((_e3620 * 0.92f) - 3.1f), max(_e3634, _e3635)), 9.64f);
} else {
let _e3641 = a1_14[1u];
phi_13741_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e3631 * select(0.95f, -0.95f, (_e3641 < 0f))) * _e3620));
}
let _e3648 = phi_13741_;
let _e3651 = CHW;
let _e3653 = (vec3<f32>(0.565f, -0.522f, -0.639f) - ((_e3631 * dot(vec3<f32>(0.565f, -0.522f, -0.639f), _e3631)) * _e3651));
let _e3657 = (_e3653 * inverseSqrt((dot(_e3653, _e3653) + 0.000001f)));
let _e3662 = CHW;
let _e3664 = mix(vec3<f32>(0.492f, -0.811f, 0.316f), ((_e3657 * 0.5f) + (cross(_e3631, _e3657) * 0.866f)), vec3(_e3662));
let _e3667 = CHW;
let _e3672 = CHW;
let _e3674 = mix(vec3<f32>(-3.788f, 3.53f, -12.836f), vec3<f32>(dot(_e3648, _e3657), dot(_e3648, _e3664), dot(_e3648, mix(vec3<f32>(-0.7888691f, -0.56918395f, -0.23254618f), _e3631, vec3(_e3667)))), vec3(_e3672));
aC_4 = _e3674;
let _e3676 = (cross(_e3657, _e3664) * 1.1547f);
let _e3677 = CHSP;
let _e3680 = a1_14[1u];
let _e3683 = CHW;
let _e3684 = CHOS;
if true {
phi_13742_ = _e3622;
} else {
let _e3689 = CHW;
phi_13742_ = (_e3622 / max(min((5f * _e3689), 1f), 0.2f));
}
let _e3695 = phi_13742_;
aK_4 = vec2<f32>((((0.98f * _e3677) * mix(1f, select(1f, -1f, (_e3680 < 0f)), max(_e3683, _e3684))) / _e3622), _e3695);
let _e3697 = CHWIDE;
if true {
let _e3701 = given.uOwn[0i];
phi_13743_ = (1f - (0.55f * min(_e3701, 0f)));
} else {
let _e3707 = given.uOwn[0i];
phi_13743_ = max((1f + (1.25f * min(_e3707, 0f))), 0f);
}
let _e3713 = phi_13743_;
let _e3714 = ((vec3<f32>(0.34f, 0.28f, 0.38f) * _e3697) * _e3713);
let _e3718 = vec4<f32>(_e3714.x, _e3714.y, _e3714.z, 1.5f);
aW_4 = _e3718;
let _e3723 = (vec2<f32>(dot(_e2533, _e3657), dot(_e2533, _e3664)) - _e3674.xy);
f_2 = _e3723;
let _e3724 = dot(_e2531, _e3657);
let _e3725 = dot(_e2531, _e3664);
g_2 = vec2<f32>(_e3724, _e3725);
let _e3729 = aC_4[2u];
let _e3730 = (dot(_e2533, _e3676) - _e3729);
let _e3731 = dot(_e2531, _e3676);
let _e3732 = f_2[0u];
let _e3733 = f_2[1u];
let _e3738 = g_2[0u];
let _e3739 = g_2[1u];
param_32 = vec3<f32>(_e3723.x, _e3723.y, (_e3732 - _e3733));
param_33 = vec3<f32>(_e3724, _e3725, (_e3738 - _e3739));
param_34 = _e3718.xyz;
let _e3743 = chSpan_f((&param_32), (&param_33), (&param_34));
s_1 = _e3743;
let _e3745 = aW_4[3u];
let _e3746 = f_2[0u];
let _e3749 = aW_4[3u];
let _e3750 = f_2[1u];
let _e3752 = f_2[0u];
let _e3758 = aW_4[3u];
let _e3759 = g_2[0u];
let _e3762 = aW_4[3u];
let _e3763 = g_2[1u];
let _e3765 = g_2[0u];
let _e3771 = (vec2<f32>((_e3731 + (_e3758 * _e3759)), (_e3731 + (_e3762 * ((0.69282f * _e3763) - (1.04641f * _e3765))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e3775 = aK_4[1u];
e_6 = (abs((vec2<f32>(1f, 1f) / _e3771)) * _e3775);
o2_5 = (vec2<f32>((_e3730 + (_e3745 * _e3746)), (_e3730 + (_e3749 * ((0.69282f * _e3750) - (1.04641f * _e3752))))) * (vec2<f32>(-1f, -1f) / _e3771));
let _e3779 = s_1[0u];
let _e3781 = o2_5[0u];
let _e3783 = e_6[0u];
let _e3786 = o2_5[1u];
let _e3788 = e_6[1u];
let _e3792 = s_1[1u];
let _e3793 = o2_5[0u];
let _e3794 = e_6[0u];
let _e3796 = o2_5[1u];
let _e3797 = e_6[1u];
s_1 = vec2<f32>(max(_e3779, max((_e3781 - _e3783), (_e3786 - _e3788))), min(_e3792, min((_e3793 + _e3794), (_e3796 + _e3797))));
let _e3802 = s_1[1u];
let _e3804 = s_1[0u];
let _e3808 = ((((max(0f, (min(_e2892, _e2529) - max(_e2894, 0.02f))) + max(0f, (min(_e3124, _e2529) - max(_e3126, 0.02f)))) + max(0f, (min(_e3348, _e2529) - max(_e3350, 0.02f)))) + max(0f, (min(_e3578, _e2529) - max(_e3580, 0.02f)))) + max(0f, (min(_e3802, _e2529) - max(_e3804, 0.02f))));
let _e3809 = s_1[0u];
let _e3810 = s_1[1u];
let _e3811 = s_1[0u];
let _e3813 = s_1[0u];
let _e3818 = s_1[1u];
let _e3819 = s_1[0u];
let _e3821 = vec3<f32>((_e3809 + (10000f * (step(_e3810, _e3811) + step(_e3813, 0.1f)))), (_e3818 - _e3819), 4f);
h_3 = _e3821;
let _e3822 = h_3[0u];
let _e3823 = b1_[0u];
let _e3825 = b2_;
let _e3826 = h_3[0u];
let _e3827 = b2_[0u];
let _e3831 = b1_;
let _e3832 = vec3(step(_e3822, _e3823));
b2_ = mix(mix(_e3825, _e3821, vec3(step(_e3826, _e3827))), _e3831, _e3832);
b1_ = mix(_e3831, _e3821, _e3832);
let _e3835 = CHM;
phi_14841_ = _e3808;
if ((_e3835 > 5i) && (_e2508 == 0i)) {
if _e2694 {
let _e3839 = CHOS;
let _e3841 = CHSP;
}
if _e2694 {
let _e3843 = CHSP;
let _e3845 = CHOS;
phi_13800_ = mix(mix(8f, 5.16f, _e3843), 5.02225f, _e3845);
} else {
phi_13800_ = 3.0625f;
}
let _e3848 = phi_13800_;
let _e3849 = CHW;
let _e3850 = mix(11.037f, _e3848, _e3849);
if _e2694 {
phi_13801_ = vec3<f32>(-0.056f, 1f, -0.0312f);
} else {
phi_13801_ = vec3<f32>(-0.04337452f, 0.57875f, -0.036f);
}
let _e3852 = phi_13801_;
let _e3859 = ((_e3852 * inverseSqrt(dot(_e3852, _e3852))) * select(1f, -1f, (dot(vec3<f32>(0.9336696f, -0.23974228f, -0.2671433f), _e3852) < 0f)));
a1_15 = _e3859;
if _e2694 {
let _e3862 = CHSP;
let _e3863 = CHOS;
phi_13802_ = vec3<f32>(-0.48348662f, mix(1.5f, ((_e3848 * 0.92f) - 3.1f), max(_e3862, _e3863)), 13.525f);
} else {
let _e3869 = a1_15[1u];
phi_13802_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e3859 * select(0.95f, -0.95f, (_e3869 < 0f))) * _e3848));
}
let _e3876 = phi_13802_;
let _e3879 = CHW;
let _e3881 = (vec3<f32>(-0.019f, -0.776f, 0.63f) - ((_e3859 * dot(vec3<f32>(-0.019f, -0.776f, 0.63f), _e3859)) * _e3879));
let _e3885 = (_e3881 * inverseSqrt((dot(_e3881, _e3881) + 0.000001f)));
let _e3890 = CHW;
let _e3892 = mix(vec3<f32>(-0.32f, -0.893f, -0.317f), ((_e3885 * 0.5f) + (cross(_e3859, _e3885) * 0.866f)), vec3(_e3890));
let _e3895 = CHW;
let _e3900 = CHW;
let _e3902 = mix(vec3<f32>(9.761f, -3.712f, -4.362f), vec3<f32>(dot(_e3876, _e3885), dot(_e3876, _e3892), dot(_e3876, mix(vec3<f32>(0.9336696f, -0.23974228f, -0.2671433f), _e3859, vec3(_e3895)))), vec3(_e3900));
aC_5 = _e3902;
let _e3904 = (cross(_e3885, _e3892) * 1.1547f);
let _e3905 = CHSP;
let _e3908 = a1_15[1u];
let _e3911 = CHW;
let _e3912 = CHOS;
if false {
phi_13803_ = _e3850;
} else {
let _e3917 = CHW;
phi_13803_ = (_e3850 / max(min((5f * _e3917), 1f), 0.2f));
}
let _e3923 = phi_13803_;
aK_5 = vec2<f32>((((0.98f * _e3905) * mix(1f, select(1f, -1f, (_e3908 < 0f)), max(_e3911, _e3912))) / _e3850), _e3923);
let _e3925 = CHWIDE;
if false {
let _e3929 = given.uOwn[0i];
phi_13804_ = (1f - (0.55f * min(_e3929, 0f)));
} else {
let _e3935 = given.uOwn[0i];
phi_13804_ = max((1f + (1.25f * min(_e3935, 0f))), 0f);
}
let _e3941 = phi_13804_;
let _e3942 = ((vec3<f32>(0.46f, 0.4f, 0.52f) * _e3925) * _e3941);
let _e3946 = vec4<f32>(_e3942.x, _e3942.y, _e3942.z, 1.1f);
aW_5 = _e3946;
let _e3951 = (vec2<f32>(dot(_e2533, _e3885), dot(_e2533, _e3892)) - _e3902.xy);
f_2 = _e3951;
let _e3952 = dot(_e2531, _e3885);
let _e3953 = dot(_e2531, _e3892);
g_2 = vec2<f32>(_e3952, _e3953);
let _e3957 = aC_5[2u];
let _e3958 = (dot(_e2533, _e3904) - _e3957);
let _e3959 = dot(_e2531, _e3904);
let _e3960 = f_2[0u];
let _e3961 = f_2[1u];
let _e3966 = g_2[0u];
let _e3967 = g_2[1u];
param_35 = vec3<f32>(_e3951.x, _e3951.y, (_e3960 - _e3961));
param_36 = vec3<f32>(_e3952, _e3953, (_e3966 - _e3967));
param_37 = _e3946.xyz;
let _e3971 = chSpan_f((&param_35), (&param_36), (&param_37));
s_1 = _e3971;
let _e3973 = aW_5[3u];
let _e3974 = f_2[0u];
let _e3977 = aW_5[3u];
let _e3978 = f_2[1u];
let _e3980 = f_2[0u];
let _e3986 = aW_5[3u];
let _e3987 = g_2[0u];
let _e3990 = aW_5[3u];
let _e3991 = g_2[1u];
let _e3993 = g_2[0u];
let _e3999 = (vec2<f32>((_e3959 + (_e3986 * _e3987)), (_e3959 + (_e3990 * ((0.69282f * _e3991) - (1.04641f * _e3993))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e4003 = aK_5[1u];
e_7 = (abs((vec2<f32>(1f, 1f) / _e3999)) * _e4003);
o2_6 = (vec2<f32>((_e3958 + (_e3973 * _e3974)), (_e3958 + (_e3977 * ((0.69282f * _e3978) - (1.04641f * _e3980))))) * (vec2<f32>(-1f, -1f) / _e3999));
let _e4007 = s_1[0u];
let _e4009 = o2_6[0u];
let _e4011 = e_7[0u];
let _e4014 = o2_6[1u];
let _e4016 = e_7[1u];
let _e4020 = s_1[1u];
let _e4021 = o2_6[0u];
let _e4022 = e_7[0u];
let _e4024 = o2_6[1u];
let _e4025 = e_7[1u];
s_1 = vec2<f32>(max(_e4007, max((_e4009 - _e4011), (_e4014 - _e4016))), min(_e4020, min((_e4021 + _e4022), (_e4024 + _e4025))));
let _e4030 = s_1[1u];
let _e4032 = s_1[0u];
let _e4037 = s_1[0u];
let _e4038 = s_1[1u];
let _e4039 = s_1[0u];
let _e4041 = s_1[0u];
let _e4046 = s_1[1u];
let _e4047 = s_1[0u];
let _e4049 = vec3<f32>((_e4037 + (10000f * (step(_e4038, _e4039) + step(_e4041, 0.1f)))), (_e4046 - _e4047), 5f);
h_3 = _e4049;
let _e4050 = h_3[0u];
let _e4051 = b1_[0u];
let _e4053 = b2_;
let _e4054 = h_3[0u];
let _e4055 = b2_[0u];
let _e4059 = b1_;
let _e4060 = vec3(step(_e4050, _e4051));
b2_ = mix(mix(_e4053, _e4049, vec3(step(_e4054, _e4055))), _e4059, _e4060);
b1_ = mix(_e4059, _e4049, _e4060);
if _e2694 {
let _e4063 = CHOS;
let _e4065 = CHSP;
phi_13829_ = ((1f - _e4063) * _e4065);
} else {
phi_13829_ = 0f;
}
let _e4068 = phi_13829_;
if _e2694 {
let _e4069 = CHSP;
let _e4071 = CHOS;
phi_13830_ = mix(mix(8f, 4.768f, _e4069), 3.51844f, _e4071);
} else {
phi_13830_ = 2.695f;
}
let _e4074 = phi_13830_;
let _e4075 = CHW;
let _e4076 = mix(8.844f, _e4074, _e4075);
if _e2694 {
phi_13831_ = vec3<f32>(0.0676f, 1f, 0.02976f);
} else {
phi_13831_ = vec3<f32>(0.7854829f, 0.8645f, -0.2832f);
}
let _e4078 = phi_13831_;
let _e4085 = ((_e4078 * inverseSqrt(dot(_e4078, _e4078))) * select(1f, -1f, (dot(vec3<f32>(-0.7401477f, 0.6218337f, 0.2546252f), _e4078) < 0f)));
a1_16 = _e4085;
if _e2694 {
let _e4088 = CHSP;
let _e4089 = CHOS;
phi_13832_ = vec3<f32>(4.6466813f, mix(mix(1.5f, ((_e4074 * 0.92f) - 3.1f), max(_e4088, _e4089)), (6.6f - _e4074), _e4068), 6.91f);
} else {
let _e4096 = a1_16[1u];
phi_13832_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e4085 * select(0.95f, -0.95f, (_e4096 < 0f))) * _e4074));
}
let _e4103 = phi_13832_;
let _e4106 = CHW;
let _e4108 = (vec3<f32>(-0.576f, -0.392f, -0.717f) - ((_e4085 * dot(vec3<f32>(-0.576f, -0.392f, -0.717f), _e4085)) * _e4106));
let _e4112 = (_e4108 * inverseSqrt((dot(_e4108, _e4108) + 0.000001f)));
let _e4117 = CHW;
let _e4119 = mix(vec3<f32>(-0.588f, -0.783f, 0.203f), ((_e4112 * 0.5f) + (cross(_e4085, _e4112) * 0.866f)), vec3(_e4117));
let _e4122 = CHW;
let _e4127 = CHW;
let _e4129 = mix(vec3<f32>(-13.808f, 3.889f, 8.891f), vec3<f32>(dot(_e4103, _e4112), dot(_e4103, _e4119), dot(_e4103, mix(vec3<f32>(-0.7401477f, 0.6218337f, 0.2546252f), _e4085, vec3(_e4122)))), vec3(_e4127));
aC_6 = _e4129;
let _e4131 = (cross(_e4112, _e4119) * 1.1547f);
let _e4132 = CHSP;
let _e4135 = a1_16[1u];
let _e4141 = CHW;
let _e4142 = CHOS;
if false {
phi_13833_ = _e4076;
} else {
let _e4147 = CHW;
phi_13833_ = (_e4076 / max(min((5f * _e4147), 1f), 0.2f));
}
let _e4153 = phi_13833_;
aK_6 = vec2<f32>((((0.98f * _e4132) * mix(1f, (select(1f, -1f, (_e4135 < 0f)) * (1f - (2f * _e4068))), max(_e4141, _e4142))) / _e4076), _e4153);
let _e4155 = CHWIDE;
if false {
let _e4159 = given.uOwn[0i];
phi_13834_ = (1f - (0.55f * min(_e4159, 0f)));
} else {
let _e4165 = given.uOwn[0i];
phi_13834_ = max((1f + (1.25f * min(_e4165, 0f))), 0f);
}
let _e4171 = phi_13834_;
let _e4172 = ((vec3<f32>(0.42f, 0.5f, 0.44f) * _e4155) * _e4171);
let _e4176 = vec4<f32>(_e4172.x, _e4172.y, _e4172.z, 1.1f);
aW_6 = _e4176;
let _e4181 = (vec2<f32>(dot(_e2533, _e4112), dot(_e2533, _e4119)) - _e4129.xy);
f_2 = _e4181;
let _e4182 = dot(_e2531, _e4112);
let _e4183 = dot(_e2531, _e4119);
g_2 = vec2<f32>(_e4182, _e4183);
let _e4187 = aC_6[2u];
let _e4188 = (dot(_e2533, _e4131) - _e4187);
let _e4189 = dot(_e2531, _e4131);
let _e4190 = f_2[0u];
let _e4191 = f_2[1u];
let _e4196 = g_2[0u];
let _e4197 = g_2[1u];
param_38 = vec3<f32>(_e4181.x, _e4181.y, (_e4190 - _e4191));
param_39 = vec3<f32>(_e4182, _e4183, (_e4196 - _e4197));
param_40 = _e4176.xyz;
let _e4201 = chSpan_f((&param_38), (&param_39), (&param_40));
s_1 = _e4201;
let _e4203 = aW_6[3u];
let _e4204 = f_2[0u];
let _e4207 = aW_6[3u];
let _e4208 = f_2[1u];
let _e4210 = f_2[0u];
let _e4216 = aW_6[3u];
let _e4217 = g_2[0u];
let _e4220 = aW_6[3u];
let _e4221 = g_2[1u];
let _e4223 = g_2[0u];
let _e4229 = (vec2<f32>((_e4189 + (_e4216 * _e4217)), (_e4189 + (_e4220 * ((0.69282f * _e4221) - (1.04641f * _e4223))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e4233 = aK_6[1u];
e_8 = (abs((vec2<f32>(1f, 1f) / _e4229)) * _e4233);
o2_7 = (vec2<f32>((_e4188 + (_e4203 * _e4204)), (_e4188 + (_e4207 * ((0.69282f * _e4208) - (1.04641f * _e4210))))) * (vec2<f32>(-1f, -1f) / _e4229));
let _e4237 = s_1[0u];
let _e4239 = o2_7[0u];
let _e4241 = e_8[0u];
let _e4244 = o2_7[1u];
let _e4246 = e_8[1u];
let _e4250 = s_1[1u];
let _e4251 = o2_7[0u];
let _e4252 = e_8[0u];
let _e4254 = o2_7[1u];
let _e4255 = e_8[1u];
s_1 = vec2<f32>(max(_e4237, max((_e4239 - _e4241), (_e4244 - _e4246))), min(_e4250, min((_e4251 + _e4252), (_e4254 + _e4255))));
let _e4260 = s_1[1u];
let _e4262 = s_1[0u];
let _e4267 = s_1[0u];
let _e4268 = s_1[1u];
let _e4269 = s_1[0u];
let _e4271 = s_1[0u];
let _e4276 = s_1[1u];
let _e4277 = s_1[0u];
let _e4279 = vec3<f32>((_e4267 + (10000f * (step(_e4268, _e4269) + step(_e4271, 0.1f)))), (_e4276 - _e4277), 6f);
h_3 = _e4279;
let _e4280 = h_3[0u];
let _e4281 = b1_[0u];
let _e4283 = b2_;
let _e4284 = h_3[0u];
let _e4285 = b2_[0u];
let _e4289 = b1_;
let _e4290 = vec3(step(_e4280, _e4281));
b2_ = mix(mix(_e4283, _e4279, vec3(step(_e4284, _e4285))), _e4289, _e4290);
b1_ = mix(_e4289, _e4279, _e4290);
if _e2694 {
let _e4293 = CHOS;
let _e4295 = CHSP;
}
if _e2694 {
let _e4297 = CHSP;
let _e4299 = CHOS;
phi_13860_ = mix(mix(8f, 4.376f, _e4297), 2.44681f, _e4299);
} else {
phi_13860_ = 2.3275f;
}
let _e4302 = phi_13860_;
let _e4303 = CHW;
let _e4304 = mix(5.17f, _e4302, _e4303);
if _e2694 {
phi_13861_ = vec3<f32>(-0.0088f, 1f, -0.06928f);
} else {
phi_13861_ = vec3<f32>(-0.8190152f, 0.40025f, -0.1304f);
}
let _e4306 = phi_13861_;
let _e4313 = ((_e4306 * inverseSqrt(dot(_e4306, _e4306))) * select(1f, -1f, (dot(vec3<f32>(0.81177837f, 0.44488627f, 0.37760538f), _e4306) < 0f)));
a1_17 = _e4313;
if _e2694 {
let _e4316 = CHSP;
let _e4317 = CHOS;
phi_13862_ = vec3<f32>(-7.5642934f, mix(1.5f, ((_e4302 * 0.92f) - 3.1f), max(_e4316, _e4317)), 10.795f);
} else {
let _e4323 = a1_17[1u];
phi_13862_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e4313 * select(0.95f, -0.95f, (_e4323 < 0f))) * _e4302));
}
let _e4330 = phi_13862_;
let _e4333 = CHW;
let _e4335 = (vec3<f32>(-0.145f, -0.473f, 0.869f) - ((_e4313 * dot(vec3<f32>(-0.145f, -0.473f, 0.869f), _e4313)) * _e4333));
let _e4339 = (_e4335 * inverseSqrt((dot(_e4335, _e4335) + 0.000001f)));
let _e4344 = CHW;
let _e4346 = mix(vec3<f32>(0.417f, -0.895f, 0.158f), ((_e4339 * 0.5f) + (cross(_e4313, _e4339) * 0.866f)), vec3(_e4344));
let _e4349 = CHW;
let _e4354 = CHW;
let _e4356 = mix(vec3<f32>(3.511f, -2.786f, 2.18f), vec3<f32>(dot(_e4330, _e4339), dot(_e4330, _e4346), dot(_e4330, mix(vec3<f32>(0.81177837f, 0.44488627f, 0.37760538f), _e4313, vec3(_e4349)))), vec3(_e4354));
aC_7 = _e4356;
let _e4358 = (cross(_e4339, _e4346) * 1.1547f);
let _e4359 = CHSP;
let _e4362 = a1_17[1u];
let _e4365 = CHW;
let _e4366 = CHOS;
if false {
phi_13863_ = _e4304;
} else {
let _e4371 = CHW;
phi_13863_ = (_e4304 / max(min((5f * _e4371), 1f), 0.2f));
}
let _e4377 = phi_13863_;
aK_7 = vec2<f32>((((0.98f * _e4359) * mix(1f, select(1f, -1f, (_e4362 < 0f)), max(_e4365, _e4366))) / _e4304), _e4377);
let _e4379 = CHWIDE;
if false {
let _e4383 = given.uOwn[0i];
phi_13864_ = (1f - (0.55f * min(_e4383, 0f)));
} else {
let _e4389 = given.uOwn[0i];
phi_13864_ = max((1f + (1.25f * min(_e4389, 0f))), 0f);
}
let _e4395 = phi_13864_;
let _e4396 = ((vec3<f32>(0.5f, 0.46f, 0.56f) * _e4379) * _e4395);
let _e4400 = vec4<f32>(_e4396.x, _e4396.y, _e4396.z, 1.1f);
aW_7 = _e4400;
let _e4405 = (vec2<f32>(dot(_e2533, _e4339), dot(_e2533, _e4346)) - _e4356.xy);
f_2 = _e4405;
let _e4406 = dot(_e2531, _e4339);
let _e4407 = dot(_e2531, _e4346);
g_2 = vec2<f32>(_e4406, _e4407);
let _e4411 = aC_7[2u];
let _e4412 = (dot(_e2533, _e4358) - _e4411);
let _e4413 = dot(_e2531, _e4358);
let _e4414 = f_2[0u];
let _e4415 = f_2[1u];
let _e4420 = g_2[0u];
let _e4421 = g_2[1u];
param_41 = vec3<f32>(_e4405.x, _e4405.y, (_e4414 - _e4415));
param_42 = vec3<f32>(_e4406, _e4407, (_e4420 - _e4421));
param_43 = _e4400.xyz;
let _e4425 = chSpan_f((&param_41), (&param_42), (&param_43));
s_1 = _e4425;
let _e4427 = aW_7[3u];
let _e4428 = f_2[0u];
let _e4431 = aW_7[3u];
let _e4432 = f_2[1u];
let _e4434 = f_2[0u];
let _e4440 = aW_7[3u];
let _e4441 = g_2[0u];
let _e4444 = aW_7[3u];
let _e4445 = g_2[1u];
let _e4447 = g_2[0u];
let _e4453 = (vec2<f32>((_e4413 + (_e4440 * _e4441)), (_e4413 + (_e4444 * ((0.69282f * _e4445) - (1.04641f * _e4447))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e4457 = aK_7[1u];
e_9 = (abs((vec2<f32>(1f, 1f) / _e4453)) * _e4457);
o2_8 = (vec2<f32>((_e4412 + (_e4427 * _e4428)), (_e4412 + (_e4431 * ((0.69282f * _e4432) - (1.04641f * _e4434))))) * (vec2<f32>(-1f, -1f) / _e4453));
let _e4461 = s_1[0u];
let _e4463 = o2_8[0u];
let _e4465 = e_9[0u];
let _e4468 = o2_8[1u];
let _e4470 = e_9[1u];
let _e4474 = s_1[1u];
let _e4475 = o2_8[0u];
let _e4476 = e_9[0u];
let _e4478 = o2_8[1u];
let _e4479 = e_9[1u];
s_1 = vec2<f32>(max(_e4461, max((_e4463 - _e4465), (_e4468 - _e4470))), min(_e4474, min((_e4475 + _e4476), (_e4478 + _e4479))));
let _e4484 = s_1[1u];
let _e4486 = s_1[0u];
let _e4491 = s_1[0u];
let _e4492 = s_1[1u];
let _e4493 = s_1[0u];
let _e4495 = s_1[0u];
let _e4500 = s_1[1u];
let _e4501 = s_1[0u];
let _e4503 = vec3<f32>((_e4491 + (10000f * (step(_e4492, _e4493) + step(_e4495, 0.1f)))), (_e4500 - _e4501), 7f);
h_3 = _e4503;
let _e4504 = h_3[0u];
let _e4505 = b1_[0u];
let _e4507 = b2_;
let _e4508 = h_3[0u];
let _e4509 = b2_[0u];
let _e4513 = b1_;
let _e4514 = vec3(step(_e4504, _e4505));
b2_ = mix(mix(_e4507, _e4503, vec3(step(_e4508, _e4509))), _e4513, _e4514);
b1_ = mix(_e4513, _e4503, _e4514);
if _e2694 {
let _e4517 = CHOS;
let _e4519 = CHSP;
phi_13889_ = ((1f - _e4517) * _e4519);
} else {
phi_13889_ = 0f;
}
let _e4522 = phi_13889_;
if _e2694 {
let _e4523 = CHSP;
let _e4525 = CHOS;
phi_13890_ = mix(mix(8f, 3.984f, _e4523), 1.80736f, _e4525);
} else {
phi_13890_ = 1.96f;
}
let _e4528 = phi_13890_;
let _e4529 = CHW;
let _e4530 = mix(7.03f, _e4528, _e4529);
if _e2694 {
phi_13891_ = vec3<f32>(-0.0852f, 1f, -0.00832f);
} else {
phi_13891_ = vec3<f32>(0.41471824f, 0.686f, -0.3776f);
}
let _e4532 = phi_13891_;
let _e4539 = ((_e4532 * inverseSqrt(dot(_e4532, _e4532))) * select(1f, -1f, (dot(vec3<f32>(0.56246245f, 0.74665093f, 0.355658f), _e4532) < 0f)));
a1_18 = _e4539;
if _e2694 {
let _e4542 = CHSP;
let _e4543 = CHOS;
phi_13892_ = vec3<f32>(5.0385485f, mix(mix(1.5f, ((_e4528 * 0.92f) - 3.1f), max(_e4542, _e4543)), (6.6f - _e4528), _e4522), 14.68f);
} else {
let _e4550 = a1_18[1u];
phi_13892_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e4539 * select(0.95f, -0.95f, (_e4550 < 0f))) * _e4528));
}
let _e4557 = phi_13892_;
let _e4560 = CHW;
let _e4562 = (vec3<f32>(0.076f, -0.475f, 0.877f) - ((_e4539 * dot(vec3<f32>(0.076f, -0.475f, 0.877f), _e4539)) * _e4560));
let _e4566 = (_e4562 * inverseSqrt((dot(_e4562, _e4562) + 0.000001f)));
let _e4571 = CHW;
let _e4573 = mix(vec3<f32>(0.751f, -0.641f, 0.158f), ((_e4566 * 0.5f) + (cross(_e4539, _e4566) * 0.866f)), vec3(_e4571));
let _e4576 = CHW;
let _e4581 = CHW;
let _e4583 = mix(vec3<f32>(12.026f, -4.285f, 5.924f), vec3<f32>(dot(_e4557, _e4566), dot(_e4557, _e4573), dot(_e4557, mix(vec3<f32>(0.56246245f, 0.74665093f, 0.355658f), _e4539, vec3(_e4576)))), vec3(_e4581));
aC_8 = _e4583;
let _e4585 = (cross(_e4566, _e4573) * 1.1547f);
let _e4586 = CHSP;
let _e4589 = a1_18[1u];
let _e4595 = CHW;
let _e4596 = CHOS;
if false {
phi_13893_ = _e4530;
} else {
let _e4601 = CHW;
phi_13893_ = (_e4530 / max(min((5f * _e4601), 1f), 0.2f));
}
let _e4607 = phi_13893_;
aK_8 = vec2<f32>((((0.98f * _e4586) * mix(1f, (select(1f, -1f, (_e4589 < 0f)) * (1f - (2f * _e4522))), max(_e4595, _e4596))) / _e4530), _e4607);
let _e4609 = CHWIDE;
if false {
let _e4613 = given.uOwn[0i];
phi_13894_ = (1f - (0.55f * min(_e4613, 0f)));
} else {
let _e4619 = given.uOwn[0i];
phi_13894_ = max((1f + (1.25f * min(_e4619, 0f))), 0f);
}
let _e4625 = phi_13894_;
let _e4626 = ((vec3<f32>(0.4f, 0.46f, 0.36f) * _e4609) * _e4625);
let _e4630 = vec4<f32>(_e4626.x, _e4626.y, _e4626.z, 1.1f);
aW_8 = _e4630;
let _e4635 = (vec2<f32>(dot(_e2533, _e4566), dot(_e2533, _e4573)) - _e4583.xy);
f_2 = _e4635;
let _e4636 = dot(_e2531, _e4566);
let _e4637 = dot(_e2531, _e4573);
g_2 = vec2<f32>(_e4636, _e4637);
let _e4641 = aC_8[2u];
let _e4642 = (dot(_e2533, _e4585) - _e4641);
let _e4643 = dot(_e2531, _e4585);
let _e4644 = f_2[0u];
let _e4645 = f_2[1u];
let _e4650 = g_2[0u];
let _e4651 = g_2[1u];
param_44 = vec3<f32>(_e4635.x, _e4635.y, (_e4644 - _e4645));
param_45 = vec3<f32>(_e4636, _e4637, (_e4650 - _e4651));
param_46 = _e4630.xyz;
let _e4655 = chSpan_f((&param_44), (&param_45), (&param_46));
s_1 = _e4655;
let _e4657 = aW_8[3u];
let _e4658 = f_2[0u];
let _e4661 = aW_8[3u];
let _e4662 = f_2[1u];
let _e4664 = f_2[0u];
let _e4670 = aW_8[3u];
let _e4671 = g_2[0u];
let _e4674 = aW_8[3u];
let _e4675 = g_2[1u];
let _e4677 = g_2[0u];
let _e4683 = (vec2<f32>((_e4643 + (_e4670 * _e4671)), (_e4643 + (_e4674 * ((0.69282f * _e4675) - (1.04641f * _e4677))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e4687 = aK_8[1u];
e_10 = (abs((vec2<f32>(1f, 1f) / _e4683)) * _e4687);
o2_9 = (vec2<f32>((_e4642 + (_e4657 * _e4658)), (_e4642 + (_e4661 * ((0.69282f * _e4662) - (1.04641f * _e4664))))) * (vec2<f32>(-1f, -1f) / _e4683));
let _e4691 = s_1[0u];
let _e4693 = o2_9[0u];
let _e4695 = e_10[0u];
let _e4698 = o2_9[1u];
let _e4700 = e_10[1u];
let _e4704 = s_1[1u];
let _e4705 = o2_9[0u];
let _e4706 = e_10[0u];
let _e4708 = o2_9[1u];
let _e4709 = e_10[1u];
s_1 = vec2<f32>(max(_e4691, max((_e4693 - _e4695), (_e4698 - _e4700))), min(_e4704, min((_e4705 + _e4706), (_e4708 + _e4709))));
let _e4714 = s_1[1u];
let _e4716 = s_1[0u];
let _e4721 = s_1[0u];
let _e4722 = s_1[1u];
let _e4723 = s_1[0u];
let _e4725 = s_1[0u];
let _e4730 = s_1[1u];
let _e4731 = s_1[0u];
let _e4733 = vec3<f32>((_e4721 + (10000f * (step(_e4722, _e4723) + step(_e4725, 0.1f)))), (_e4730 - _e4731), 8f);
h_3 = _e4733;
let _e4734 = h_3[0u];
let _e4735 = b1_[0u];
let _e4737 = b2_;
let _e4738 = h_3[0u];
let _e4739 = b2_[0u];
let _e4743 = b1_;
let _e4744 = vec3(step(_e4734, _e4735));
b2_ = mix(mix(_e4737, _e4733, vec3(step(_e4738, _e4739))), _e4743, _e4744);
b1_ = mix(_e4743, _e4733, _e4744);
if _e2694 {
let _e4747 = CHOS;
let _e4749 = CHSP;
}
if _e2694 {
let _e4751 = CHSP;
let _e4753 = CHOS;
phi_13920_ = mix(mix(8f, 5.192f, _e4751), 5.16409f, _e4753);
} else {
phi_13920_ = 3.0925f;
}
let _e4756 = phi_13920_;
let _e4757 = CHW;
let _e4758 = mix(1.12f, _e4756, _e4757);
if _e2694 {
phi_13921_ = vec3<f32>(0.0384f, 1f, 0.05264f);
} else {
phi_13921_ = vec3<f32>(-0.106941864f, 0.97175f, -0.2248f);
}
let _e4760 = phi_13921_;
let _e4767 = ((_e4760 * inverseSqrt(dot(_e4760, _e4760))) * select(1f, -1f, (dot(vec3<f32>(0.37959376f, 0.91516787f, -0.13406645f), _e4760) < 0f)));
a1_19 = _e4767;
if _e2694 {
let _e4770 = CHSP;
let _e4771 = CHOS;
phi_13922_ = vec3<f32>(-0.8519282f, mix(1.5f, ((_e4756 * 0.92f) - 3.1f), max(_e4770, _e4771)), 8.065f);
} else {
let _e4777 = a1_19[1u];
phi_13922_ = (vec3<f32>(0.1f, -2.6f, 9.6f) + ((_e4767 * select(0.95f, -0.95f, (_e4777 < 0f))) * _e4756));
}
let _e4784 = phi_13922_;
let _e4787 = CHW;
let _e4789 = (vec3<f32>(0.878f, -0.311f, 0.363f) - ((_e4767 * dot(vec3<f32>(0.878f, -0.311f, 0.363f), _e4767)) * _e4787));
let _e4793 = (_e4789 * inverseSqrt((dot(_e4789, _e4789) + 0.000001f)));
let _e4798 = CHW;
let _e4800 = mix(vec3<f32>(0.691f, -0.377f, -0.617f), ((_e4793 * 0.5f) + (cross(_e4767, _e4793) * 0.866f)), vec3(_e4798));
let _e4803 = CHW;
let _e4808 = CHW;
let _e4810 = mix(vec3<f32>(1.106f, -4.664f, -3.681f), vec3<f32>(dot(_e4784, _e4793), dot(_e4784, _e4800), dot(_e4784, mix(vec3<f32>(0.37959376f, 0.91516787f, -0.13406645f), _e4767, vec3(_e4803)))), vec3(_e4808));
aC_9 = _e4810;
let _e4812 = (cross(_e4793, _e4800) * 1.1547f);
let _e4813 = CHSP;
let _e4816 = a1_19[1u];
let _e4819 = CHW;
let _e4820 = CHOS;
if true {
phi_13923_ = _e4758;
} else {
let _e4825 = CHW;
phi_13923_ = (_e4758 / max(min((5f * _e4825), 1f), 0.2f));
}
let _e4831 = phi_13923_;
aK_9 = vec2<f32>((((0.98f * _e4813) * mix(1f, select(1f, -1f, (_e4816 < 0f)), max(_e4819, _e4820))) / _e4758), _e4831);
let _e4833 = CHWIDE;
if false {
let _e4837 = given.uOwn[0i];
phi_13924_ = (1f - (0.55f * min(_e4837, 0f)));
} else {
let _e4843 = given.uOwn[0i];
phi_13924_ = max((1f + (1.25f * min(_e4843, 0f))), 0f);
}
let _e4849 = phi_13924_;
let _e4850 = ((vec3<f32>(0.26f, 0.22f, 0.3f) * _e4833) * _e4849);
let _e4854 = vec4<f32>(_e4850.x, _e4850.y, _e4850.z, 0.9f);
aW_9 = _e4854;
let _e4859 = (vec2<f32>(dot(_e2533, _e4793), dot(_e2533, _e4800)) - _e4810.xy);
f_2 = _e4859;
let _e4860 = dot(_e2531, _e4793);
let _e4861 = dot(_e2531, _e4800);
g_2 = vec2<f32>(_e4860, _e4861);
let _e4865 = aC_9[2u];
let _e4866 = (dot(_e2533, _e4812) - _e4865);
let _e4867 = dot(_e2531, _e4812);
let _e4868 = f_2[0u];
let _e4869 = f_2[1u];
let _e4874 = g_2[0u];
let _e4875 = g_2[1u];
param_47 = vec3<f32>(_e4859.x, _e4859.y, (_e4868 - _e4869));
param_48 = vec3<f32>(_e4860, _e4861, (_e4874 - _e4875));
param_49 = _e4854.xyz;
let _e4879 = chSpan_f((&param_47), (&param_48), (&param_49));
s_1 = _e4879;
let _e4881 = aW_9[3u];
let _e4882 = f_2[0u];
let _e4885 = aW_9[3u];
let _e4886 = f_2[1u];
let _e4888 = f_2[0u];
let _e4894 = aW_9[3u];
let _e4895 = g_2[0u];
let _e4898 = aW_9[3u];
let _e4899 = g_2[1u];
let _e4901 = g_2[0u];
let _e4907 = (vec2<f32>((_e4867 + (_e4894 * _e4895)), (_e4867 + (_e4898 * ((0.69282f * _e4899) - (1.04641f * _e4901))))) + vec2<f32>(0.0000013f, 0.0000013f));
let _e4911 = aK_9[1u];
e_11 = (abs((vec2<f32>(1f, 1f) / _e4907)) * _e4911);
o2_10 = (vec2<f32>((_e4866 + (_e4881 * _e4882)), (_e4866 + (_e4885 * ((0.69282f * _e4886) - (1.04641f * _e4888))))) * (vec2<f32>(-1f, -1f) / _e4907));
let _e4915 = s_1[0u];
let _e4917 = o2_10[0u];
let _e4919 = e_11[0u];
let _e4922 = o2_10[1u];
let _e4924 = e_11[1u];
let _e4928 = s_1[1u];
let _e4929 = o2_10[0u];
let _e4930 = e_11[0u];
let _e4932 = o2_10[1u];
let _e4933 = e_11[1u];
s_1 = vec2<f32>(max(_e4915, max((_e4917 - _e4919), (_e4922 - _e4924))), min(_e4928, min((_e4929 + _e4930), (_e4932 + _e4933))));
let _e4938 = s_1[1u];
let _e4940 = s_1[0u];
let _e4945 = s_1[0u];
let _e4946 = s_1[1u];
let _e4947 = s_1[0u];
let _e4949 = s_1[0u];
let _e4954 = s_1[1u];
let _e4955 = s_1[0u];
let _e4957 = vec3<f32>((_e4945 + (10000f * (step(_e4946, _e4947) + step(_e4949, 0.1f)))), (_e4954 - _e4955), 9f);
h_3 = _e4957;
let _e4958 = h_3[0u];
let _e4959 = b1_[0u];
let _e4961 = b2_;
let _e4962 = h_3[0u];
let _e4963 = b2_[0u];
let _e4967 = b1_;
let _e4968 = vec3(step(_e4958, _e4959));
b2_ = mix(mix(_e4961, _e4957, vec3(step(_e4962, _e4963))), _e4967, _e4968);
b1_ = mix(_e4967, _e4957, _e4968);
phi_14841_ = (((((_e3808 + max(0f, (min(_e4030, _e2529) - max(_e4032, 0.02f)))) + max(0f, (min(_e4260, _e2529) - max(_e4262, 0.02f)))) + max(0f, (min(_e4484, _e2529) - max(_e4486, 0.02f)))) + max(0f, (min(_e4714, _e2529) - max(_e4716, 0.02f)))) + max(0f, (min(_e4938, _e2529) - max(_e4940, 0.02f))));
}
let _e4972 = phi_14841_;
phi_14840_ = _e4972;
} else {
let _e4976 = (vec2<f32>(dot(_e2533, vec3<f32>(-0.689f, -0.046f, -0.724f)), dot(_e2533, vec3<f32>(-0.694f, -0.719f, 0.016f))) - vec2<f32>(-7.522f, -1.062f));
f_2 = _e4976;
let _e4977 = dot(_e2531, vec3<f32>(-0.689f, -0.046f, -0.724f));
let _e4978 = dot(_e2531, vec3<f32>(-0.694f, -0.719f, 0.016f));
g_2 = vec2<f32>(_e4977, _e4978);
let _e4981 = f_2[0u];
let _e4983 = f_2[1u];
let _e4989 = g_2[0u];
let _e4991 = g_2[1u];
param_50 = vec3<f32>(_e4976.x, _e4976.y, (_e4981 - _e4983));
param_51 = vec3<f32>(_e4977, _e4978, (_e4989 - _e4991));
param_52 = vec3<f32>(0.86f, 0.74f, 0.98f);
let _e4994 = chSpan_f((&param_50), (&param_51), (&param_52));
s_1 = _e4994;
let _e4996 = s_1[1u];
let _e4999 = s_1[0u];
let _e5003 = s_1[0u];
let _e5004 = s_1[1u];
let _e5005 = s_1[0u];
let _e5007 = s_1[0u];
let _e5012 = s_1[1u];
let _e5013 = s_1[0u];
let _e5015 = vec3<f32>((_e5003 + (10000f * (step(_e5004, _e5005) + step(_e5007, 0.1f)))), (_e5012 - _e5013), 0f);
h_3 = _e5015;
let _e5017 = h_3[0u];
let _e5019 = b1_[0u];
let _e5021 = b2_;
let _e5022 = h_3[0u];
let _e5024 = b2_[0u];
let _e5028 = b1_;
let _e5029 = vec3(step(_e5017, _e5019));
b2_ = mix(mix(_e5021, _e5015, vec3(step(_e5022, _e5024))), _e5028, _e5029);
b1_ = mix(_e5028, _e5015, _e5029);
let _e5035 = (vec2<f32>(dot(_e2533, vec3<f32>(0.291f, -0.837f, 0.463f)), dot(_e2533, vec3<f32>(0.598f, -0.649f, -0.47f))) - vec2<f32>(3.686f, -7.642f));
f_2 = _e5035;
let _e5036 = dot(_e2531, vec3<f32>(0.291f, -0.837f, 0.463f));
let _e5037 = dot(_e2531, vec3<f32>(0.598f, -0.649f, -0.47f));
g_2 = vec2<f32>(_e5036, _e5037);
let _e5039 = f_2[0u];
let _e5040 = f_2[1u];
let _e5045 = g_2[0u];
let _e5046 = g_2[1u];
param_53 = vec3<f32>(_e5035.x, _e5035.y, (_e5039 - _e5040));
param_54 = vec3<f32>(_e5036, _e5037, (_e5045 - _e5046));
param_55 = vec3<f32>(0.66f, 0.8f, 0.6f);
let _e5049 = chSpan_f((&param_53), (&param_54), (&param_55));
s_1 = _e5049;
let _e5050 = s_1[1u];
let _e5052 = s_1[0u];
let _e5057 = s_1[0u];
let _e5058 = s_1[1u];
let _e5059 = s_1[0u];
let _e5061 = s_1[0u];
let _e5066 = s_1[1u];
let _e5067 = s_1[0u];
let _e5069 = vec3<f32>((_e5057 + (10000f * (step(_e5058, _e5059) + step(_e5061, 0.1f)))), (_e5066 - _e5067), 1f);
h_3 = _e5069;
let _e5070 = h_3[0u];
let _e5071 = b1_[0u];
let _e5073 = b2_;
let _e5074 = h_3[0u];
let _e5075 = b2_[0u];
let _e5079 = b1_;
let _e5080 = vec3(step(_e5070, _e5071));
b2_ = mix(mix(_e5073, _e5069, vec3(step(_e5074, _e5075))), _e5079, _e5080);
b1_ = mix(_e5079, _e5069, _e5080);
let _e5086 = (vec2<f32>(dot(_e2533, vec3<f32>(-0.636f, 0.045f, -0.771f)), dot(_e2533, vec3<f32>(-0.947f, -0.3f, 0.115f))) - vec2<f32>(-4.165f, 5.831f));
f_2 = _e5086;
let _e5087 = dot(_e2531, vec3<f32>(-0.636f, 0.045f, -0.771f));
let _e5088 = dot(_e2531, vec3<f32>(-0.947f, -0.3f, 0.115f));
g_2 = vec2<f32>(_e5087, _e5088);
let _e5090 = f_2[0u];
let _e5091 = f_2[1u];
let _e5096 = g_2[0u];
let _e5097 = g_2[1u];
param_56 = vec3<f32>(_e5086.x, _e5086.y, (_e5090 - _e5091));
param_57 = vec3<f32>(_e5087, _e5088, (_e5096 - _e5097));
param_58 = vec3<f32>(0.5f, 0.4f, 0.46f);
let _e5100 = chSpan_f((&param_56), (&param_57), (&param_58));
s_1 = _e5100;
let _e5101 = s_1[1u];
let _e5103 = s_1[0u];
let _e5108 = s_1[0u];
let _e5109 = s_1[1u];
let _e5110 = s_1[0u];
let _e5112 = s_1[0u];
let _e5117 = s_1[1u];
let _e5118 = s_1[0u];
let _e5120 = vec3<f32>((_e5108 + (10000f * (step(_e5109, _e5110) + step(_e5112, 0.1f)))), (_e5117 - _e5118), 2f);
h_3 = _e5120;
let _e5121 = h_3[0u];
let _e5122 = b1_[0u];
let _e5124 = b2_;
let _e5125 = h_3[0u];
let _e5126 = b2_[0u];
let _e5130 = b1_;
let _e5131 = vec3(step(_e5121, _e5122));
b2_ = mix(mix(_e5124, _e5120, vec3(step(_e5125, _e5126))), _e5130, _e5131);
b1_ = mix(_e5130, _e5120, _e5131);
let _e5137 = (vec2<f32>(dot(_e2533, vec3<f32>(-0.419f, -0.157f, 0.894f)), dot(_e2533, vec3<f32>(0.546f, -0.375f, 0.75f))) - vec2<f32>(6.642f, 11.689f));
f_2 = _e5137;
let _e5138 = dot(_e2531, vec3<f32>(-0.419f, -0.157f, 0.894f));
let _e5139 = dot(_e2531, vec3<f32>(0.546f, -0.375f, 0.75f));
g_2 = vec2<f32>(_e5138, _e5139);
let _e5141 = f_2[0u];
let _e5142 = f_2[1u];
let _e5147 = g_2[0u];
let _e5148 = g_2[1u];
param_59 = vec3<f32>(_e5137.x, _e5137.y, (_e5141 - _e5142));
param_60 = vec3<f32>(_e5138, _e5139, (_e5147 - _e5148));
param_61 = vec3<f32>(0.52f, 0.62f, 0.5f);
let _e5151 = chSpan_f((&param_59), (&param_60), (&param_61));
s_1 = _e5151;
let _e5152 = s_1[1u];
let _e5154 = s_1[0u];
let _e5159 = s_1[0u];
let _e5160 = s_1[1u];
let _e5161 = s_1[0u];
let _e5163 = s_1[0u];
let _e5168 = s_1[1u];
let _e5169 = s_1[0u];
let _e5171 = vec3<f32>((_e5159 + (10000f * (step(_e5160, _e5161) + step(_e5163, 0.1f)))), (_e5168 - _e5169), 3f);
h_3 = _e5171;
let _e5172 = h_3[0u];
let _e5173 = b1_[0u];
let _e5175 = b2_;
let _e5176 = h_3[0u];
let _e5177 = b2_[0u];
let _e5181 = b1_;
let _e5182 = vec3(step(_e5172, _e5173));
b2_ = mix(mix(_e5175, _e5171, vec3(step(_e5176, _e5177))), _e5181, _e5182);
b1_ = mix(_e5181, _e5171, _e5182);
let _e5188 = (vec2<f32>(dot(_e2533, vec3<f32>(-0.019f, -0.776f, 0.63f)), dot(_e2533, vec3<f32>(-0.32f, -0.893f, -0.317f))) - vec2<f32>(9.761f, -3.712f));
f_2 = _e5188;
let _e5189 = dot(_e2531, vec3<f32>(-0.019f, -0.776f, 0.63f));
let _e5190 = dot(_e2531, vec3<f32>(-0.32f, -0.893f, -0.317f));
g_2 = vec2<f32>(_e5189, _e5190);
let _e5192 = f_2[0u];
let _e5193 = f_2[1u];
let _e5198 = g_2[0u];
let _e5199 = g_2[1u];
param_62 = vec3<f32>(_e5188.x, _e5188.y, (_e5192 - _e5193));
param_63 = vec3<f32>(_e5189, _e5190, (_e5198 - _e5199));
param_64 = vec3<f32>(0.46f, 0.4f, 0.52f);
let _e5202 = chSpan_f((&param_62), (&param_63), (&param_64));
s_1 = _e5202;
let _e5203 = s_1[1u];
let _e5205 = s_1[0u];
let _e5210 = s_1[0u];
let _e5211 = s_1[1u];
let _e5212 = s_1[0u];
let _e5214 = s_1[0u];
let _e5219 = s_1[1u];
let _e5220 = s_1[0u];
let _e5222 = vec3<f32>((_e5210 + (10000f * (step(_e5211, _e5212) + step(_e5214, 0.1f)))), (_e5219 - _e5220), 5f);
h_3 = _e5222;
let _e5223 = h_3[0u];
let _e5224 = b1_[0u];
let _e5226 = b2_;
let _e5227 = h_3[0u];
let _e5228 = b2_[0u];
let _e5232 = b1_;
let _e5233 = vec3(step(_e5223, _e5224));
b2_ = mix(mix(_e5226, _e5222, vec3(step(_e5227, _e5228))), _e5232, _e5233);
b1_ = mix(_e5232, _e5222, _e5233);
let _e5239 = (vec2<f32>(dot(_e2533, vec3<f32>(-0.576f, -0.392f, -0.717f)), dot(_e2533, vec3<f32>(-0.588f, -0.783f, 0.203f))) - vec2<f32>(-13.808f, 3.889f));
f_2 = _e5239;
let _e5240 = dot(_e2531, vec3<f32>(-0.576f, -0.392f, -0.717f));
let _e5241 = dot(_e2531, vec3<f32>(-0.588f, -0.783f, 0.203f));
g_2 = vec2<f32>(_e5240, _e5241);
let _e5243 = f_2[0u];
let _e5244 = f_2[1u];
let _e5249 = g_2[0u];
let _e5250 = g_2[1u];
param_65 = vec3<f32>(_e5239.x, _e5239.y, (_e5243 - _e5244));
param_66 = vec3<f32>(_e5240, _e5241, (_e5249 - _e5250));
param_67 = vec3<f32>(0.42f, 0.5f, 0.44f);
let _e5253 = chSpan_f((&param_65), (&param_66), (&param_67));
s_1 = _e5253;
let _e5254 = s_1[1u];
let _e5256 = s_1[0u];
let _e5261 = s_1[0u];
let _e5262 = s_1[1u];
let _e5263 = s_1[0u];
let _e5265 = s_1[0u];
let _e5270 = s_1[1u];
let _e5271 = s_1[0u];
let _e5273 = vec3<f32>((_e5261 + (10000f * (step(_e5262, _e5263) + step(_e5265, 0.1f)))), (_e5270 - _e5271), 6f);
h_3 = _e5273;
let _e5274 = h_3[0u];
let _e5275 = b1_[0u];
let _e5277 = b2_;
let _e5278 = h_3[0u];
let _e5279 = b2_[0u];
let _e5283 = b1_;
let _e5284 = vec3(step(_e5274, _e5275));
b2_ = mix(mix(_e5277, _e5273, vec3(step(_e5278, _e5279))), _e5283, _e5284);
b1_ = mix(_e5283, _e5273, _e5284);
let _e5290 = (vec2<f32>(dot(_e2533, vec3<f32>(-0.145f, -0.473f, 0.869f)), dot(_e2533, vec3<f32>(0.417f, -0.895f, 0.158f))) - vec2<f32>(3.511f, -2.786f));
f_2 = _e5290;
let _e5291 = dot(_e2531, vec3<f32>(-0.145f, -0.473f, 0.869f));
let _e5292 = dot(_e2531, vec3<f32>(0.417f, -0.895f, 0.158f));
g_2 = vec2<f32>(_e5291, _e5292);
let _e5294 = f_2[0u];
let _e5295 = f_2[1u];
let _e5300 = g_2[0u];
let _e5301 = g_2[1u];
param_68 = vec3<f32>(_e5290.x, _e5290.y, (_e5294 - _e5295));
param_69 = vec3<f32>(_e5291, _e5292, (_e5300 - _e5301));
param_70 = vec3<f32>(0.5f, 0.46f, 0.56f);
let _e5304 = chSpan_f((&param_68), (&param_69), (&param_70));
s_1 = _e5304;
let _e5305 = s_1[1u];
let _e5307 = s_1[0u];
let _e5312 = s_1[0u];
let _e5313 = s_1[1u];
let _e5314 = s_1[0u];
let _e5316 = s_1[0u];
let _e5321 = s_1[1u];
let _e5322 = s_1[0u];
let _e5324 = vec3<f32>((_e5312 + (10000f * (step(_e5313, _e5314) + step(_e5316, 0.1f)))), (_e5321 - _e5322), 7f);
h_3 = _e5324;
let _e5325 = h_3[0u];
let _e5326 = b1_[0u];
let _e5328 = b2_;
let _e5329 = h_3[0u];
let _e5330 = b2_[0u];
let _e5334 = b1_;
let _e5335 = vec3(step(_e5325, _e5326));
b2_ = mix(mix(_e5328, _e5324, vec3(step(_e5329, _e5330))), _e5334, _e5335);
b1_ = mix(_e5334, _e5324, _e5335);
let _e5341 = (vec2<f32>(dot(_e2533, vec3<f32>(0.076f, -0.475f, 0.877f)), dot(_e2533, vec3<f32>(0.751f, -0.641f, 0.158f))) - vec2<f32>(12.026f, -4.285f));
f_2 = _e5341;
let _e5342 = dot(_e2531, vec3<f32>(0.076f, -0.475f, 0.877f));
let _e5343 = dot(_e2531, vec3<f32>(0.751f, -0.641f, 0.158f));
g_2 = vec2<f32>(_e5342, _e5343);
let _e5345 = f_2[0u];
let _e5346 = f_2[1u];
let _e5351 = g_2[0u];
let _e5352 = g_2[1u];
param_71 = vec3<f32>(_e5341.x, _e5341.y, (_e5345 - _e5346));
param_72 = vec3<f32>(_e5342, _e5343, (_e5351 - _e5352));
param_73 = vec3<f32>(0.4f, 0.46f, 0.36f);
let _e5355 = chSpan_f((&param_71), (&param_72), (&param_73));
s_1 = _e5355;
let _e5356 = s_1[1u];
let _e5358 = s_1[0u];
let _e5363 = s_1[0u];
let _e5364 = s_1[1u];
let _e5365 = s_1[0u];
let _e5367 = s_1[0u];
let _e5372 = s_1[1u];
let _e5373 = s_1[0u];
let _e5375 = vec3<f32>((_e5363 + (10000f * (step(_e5364, _e5365) + step(_e5367, 0.1f)))), (_e5372 - _e5373), 8f);
h_3 = _e5375;
let _e5376 = h_3[0u];
let _e5377 = b1_[0u];
let _e5379 = b2_;
let _e5380 = h_3[0u];
let _e5381 = b2_[0u];
let _e5385 = b1_;
let _e5386 = vec3(step(_e5376, _e5377));
b2_ = mix(mix(_e5379, _e5375, vec3(step(_e5380, _e5381))), _e5385, _e5386);
b1_ = mix(_e5385, _e5375, _e5386);
let _e5392 = (vec2<f32>(dot(_e2533, vec3<f32>(0.565f, -0.522f, -0.639f)), dot(_e2533, vec3<f32>(0.492f, -0.811f, 0.316f))) - vec2<f32>(-3.788f, 3.53f));
f_2 = _e5392;
let _e5393 = dot(_e2531, vec3<f32>(0.565f, -0.522f, -0.639f));
let _e5394 = dot(_e2531, vec3<f32>(0.492f, -0.811f, 0.316f));
g_2 = vec2<f32>(_e5393, _e5394);
let _e5396 = f_2[0u];
let _e5397 = f_2[1u];
let _e5402 = g_2[0u];
let _e5403 = g_2[1u];
param_74 = vec3<f32>(_e5392.x, _e5392.y, (_e5396 - _e5397));
param_75 = vec3<f32>(_e5393, _e5394, (_e5402 - _e5403));
param_76 = vec3<f32>(0.34f, 0.28f, 0.38f);
let _e5406 = chSpan_f((&param_74), (&param_75), (&param_76));
s_1 = _e5406;
param_77 = _e5406;
param_78 = _e2533;
param_79 = _e2531;
param_80 = vec3<f32>(0.565f, -0.522f, -0.639f);
param_81 = vec3<f32>(0.492f, -0.811f, 0.316f);
param_82 = vec4<f32>(-3.788f, 3.53f, -12.836f, 7.734f);
param_83 = 1.5f;
let _e5407 = chPoint_f((&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83));
s_1 = _e5407;
let _e5408 = s_1[1u];
let _e5410 = s_1[0u];
let _e5415 = s_1[0u];
let _e5416 = s_1[1u];
let _e5417 = s_1[0u];
let _e5419 = s_1[0u];
let _e5424 = s_1[1u];
let _e5425 = s_1[0u];
let _e5427 = vec3<f32>((_e5415 + (10000f * (step(_e5416, _e5417) + step(_e5419, 0.1f)))), (_e5424 - _e5425), 4f);
h_3 = _e5427;
let _e5428 = h_3[0u];
let _e5429 = b1_[0u];
let _e5431 = b2_;
let _e5432 = h_3[0u];
let _e5433 = b2_[0u];
let _e5437 = b1_;
let _e5438 = vec3(step(_e5428, _e5429));
b2_ = mix(mix(_e5431, _e5427, vec3(step(_e5432, _e5433))), _e5437, _e5438);
b1_ = mix(_e5437, _e5427, _e5438);
let _e5444 = (vec2<f32>(dot(_e2533, vec3<f32>(0.878f, -0.311f, 0.363f)), dot(_e2533, vec3<f32>(0.691f, -0.377f, -0.617f))) - vec2<f32>(1.106f, -4.664f));
f_2 = _e5444;
let _e5445 = dot(_e2531, vec3<f32>(0.878f, -0.311f, 0.363f));
let _e5446 = dot(_e2531, vec3<f32>(0.691f, -0.377f, -0.617f));
g_2 = vec2<f32>(_e5445, _e5446);
let _e5448 = f_2[0u];
let _e5449 = f_2[1u];
let _e5454 = g_2[0u];
let _e5455 = g_2[1u];
param_84 = vec3<f32>(_e5444.x, _e5444.y, (_e5448 - _e5449));
param_85 = vec3<f32>(_e5445, _e5446, (_e5454 - _e5455));
param_86 = vec3<f32>(0.26f, 0.22f, 0.3f);
let _e5458 = chSpan_f((&param_84), (&param_85), (&param_86));
s_1 = _e5458;
param_87 = _e5458;
param_88 = _e2533;
param_89 = _e2531;
param_90 = vec3<f32>(0.878f, -0.311f, 0.363f);
param_91 = vec3<f32>(0.691f, -0.377f, -0.617f);
param_92 = vec4<f32>(1.106f, -4.664f, -3.681f, 1.12f);
param_93 = 0.9f;
let _e5459 = chPoint_f((&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
s_1 = _e5459;
let _e5460 = s_1[1u];
let _e5462 = s_1[0u];
let _e5467 = s_1[0u];
let _e5468 = s_1[1u];
let _e5469 = s_1[0u];
let _e5471 = s_1[0u];
let _e5476 = s_1[1u];
let _e5477 = s_1[0u];
let _e5479 = vec3<f32>((_e5467 + (10000f * (step(_e5468, _e5469) + step(_e5471, 0.1f)))), (_e5476 - _e5477), 9f);
h_3 = _e5479;
let _e5480 = h_3[0u];
let _e5481 = b1_[0u];
let _e5483 = b2_;
let _e5484 = h_3[0u];
let _e5485 = b2_[0u];
let _e5489 = b1_;
let _e5490 = vec3(step(_e5480, _e5481));
b2_ = mix(mix(_e5483, _e5479, vec3(step(_e5484, _e5485))), _e5489, _e5490);
b1_ = mix(_e5489, _e5479, _e5490);
phi_14840_ = (((((((((max(0f, (min(_e4996, _e2529) - max(_e4999, 0.02f))) + max(0f, (min(_e5050, _e2529) - max(_e5052, 0.02f)))) + max(0f, (min(_e5101, _e2529) - max(_e5103, 0.02f)))) + max(0f, (min(_e5152, _e2529) - max(_e5154, 0.02f)))) + max(0f, (min(_e5203, _e2529) - max(_e5205, 0.02f)))) + max(0f, (min(_e5254, _e2529) - max(_e5256, 0.02f)))) + max(0f, (min(_e5305, _e2529) - max(_e5307, 0.02f)))) + max(0f, (min(_e5356, _e2529) - max(_e5358, 0.02f)))) + max(0f, (min(_e5408, _e2529) - max(_e5410, 0.02f)))) + max(0f, (min(_e5460, _e2529) - max(_e5462, 0.02f))));
}
let _e5494 = phi_14840_;
phi_14839_ = _e5494;
}
let _e5496 = phi_14839_;
let _e5497 = CHWET;
local_16 = _e5496;
if (_e5497 > 0f) {
let _e5501 = ((_e2508 == 0i) && (_e2490 < _e2485));
phi_9696_ = _e5501;
if _e5501 {
let _e5503 = b1_[0u];
phi_9696_ = (_e5503 >= _e2488);
}
let _e5506 = phi_9696_;
if _e5506 {
let _e5507 = rd_2;
let _e5509 = ro_2;
let _e5510 = (_e5509 + (_e5507 * _e2490));
ro_2 = _e5510;
let _e5512 = (_e5510.xz * vec2<f32>(2f, 4f));
param_94 = vec3<f32>(_e5512.x, _e5512.y, (_e2286 * 0.13f));
let _e5517 = chNoiseD_f((&param_94));
rp = (_e5517 * 0.013f);
let _e5520 = rd_2[1u];
let _e5523 = rd_2[1u];
let _e5526 = rd_2[1u];
let _e5531 = rd_2[0u];
let _e5532 = rd_2[1u];
let _e5535 = rd_2[2u];
let _e5538 = rp[1u];
let _e5540 = rp[3u];
rd_2 = normalize((vec3<f32>(_e5531, -(_e5532), _e5535) + vec3<f32>(_e5538, 0f, _e5540)));
let _e5544 = rd_2[1u];
rd_2[1u] = max(_e5544, 0.01f);
let _e5547 = ro_2[1u];
ro_2[1u] = (_e5547 + 0.02f);
let _e5549 = ro_2;
param_95 = _e5549;
let _e5550 = rd_2;
param_96 = _e5550;
param_97 = 10000f;
let _e5551 = chMarch_f((&param_95), (&param_96), (&param_97), (&param_98));
b1_ = vec3<f32>(9000f, 0f, 0f);
b2_ = vec3<f32>(9000f, 0f, 0f);
phi_14964_ = _e5551;
phi_14959_ = 10000f;
phi_14865_ = (0.16f + (((0.84f * (1f + _e5520)) * (1f + _e5523)) * (1f + _e5526)));
phi_14519_ = _e5551;
phi_14441_ = _e5551;
phi_14324_ = _e2502;
phi_14208_ = _e2504;
phi_14130_ = _e2506;
phi_14122_ = -1i;
continue;
}
}
phi_14520_ = _e2498;
phi_14442_ = _e2500;
phi_14391_ = _e2502;
phi_14275_ = _e2504;
phi_14197_ = _e2506;
if (_e2508 == 0i) {
let _e5554 = b1_[0u];
phi_14511_ = _e2500;
phi_14278_ = _e2504;
phi_14200_ = _e2506;
if (_e5554 < _e2488) {
let _e5556 = b1_[0u];
let _e5558 = b1_[2u];
let _e5561 = b1_[1u];
let _e5564 = given.uRes[1u];
phi_14511_ = _e5556;
phi_14278_ = i32(_e5558);
phi_14200_ = clamp(((_e5561 * _e5564) / (1.6f * _e5556)), 0f, 1f);
}
let _e5570 = phi_14511_;
let _e5572 = phi_14278_;
let _e5574 = phi_14200_;
let _e5576 = b2_[0u];
phi_14588_ = _e2498;
phi_14393_ = _e2502;
if (_e5576 < _e2488) {
let _e5578 = b2_[0u];
let _e5580 = b2_[2u];
phi_14588_ = _e5578;
phi_14393_ = i32(_e5580);
}
let _e5583 = phi_14588_;
let _e5585 = phi_14393_;
b2_ = vec3<f32>(-1f, -1f, -1f);
b1_ = vec3<f32>(-1f, -1f, -1f);
phi_14520_ = _e5583;
phi_14442_ = _e5570;
phi_14391_ = _e5585;
phi_14275_ = _e5572;
phi_14197_ = _e5574;
}
let _e5587 = phi_14520_;
let _e5589 = phi_14442_;
let _e5591 = phi_14391_;
let _e5593 = phi_14275_;
let _e5595 = phi_14197_;
phi_14964_ = _e2488;
phi_14959_ = _e2490;
phi_14865_ = _e2494;
phi_14519_ = _e5587;
phi_14441_ = _e5589;
phi_14324_ = _e5591;
phi_14208_ = _e5593;
phi_14130_ = _e5595;
phi_14122_ = _e2508;
continue;
} else {
break;
}
continuing {
let _e5597 = phi_14964_;
let _e5599 = phi_14959_;
let _e5601 = phi_14865_;
let _e5603 = phi_14519_;
let _e5605 = phi_14441_;
let _e5607 = phi_14324_;
let _e5609 = phi_14208_;
let _e5611 = phi_14130_;
let _e5613 = phi_14122_;
phi_14053_ = _e5597;
phi_13987_ = _e5599;
let _e7353 = local_15;
phi_13616_ = _e7353;
phi_13534_ = _e5601;
let _e7357 = local_16;
phi_13258_ = _e7357;
phi_13045_ = _e5603;
phi_13041_ = _e5605;
phi_13037_ = _e5607;
phi_13033_ = _e5609;
phi_13028_ = _e5611;
phi_13025_ = (_e5613 + 1i);
}
}
let _e7452 = local_19;
phi_13257_ = _e7452;
phi_13052_ = vec2<f32>(0f, 0f);
phi_13048_ = vec2<f32>(0f, 0f);
let _e7461 = local_22;
phi_13044_ = _e7461;
let _e7466 = local_24;
phi_13040_ = _e7466;
let _e7471 = local_26;
phi_13036_ = _e7471;
let _e7476 = local_28;
phi_13032_ = _e7476;
let _e7481 = local_30;
phi_13027_ = _e7481;
phi_13026_ = 0i;
loop {
let _e5616 = phi_13257_;
let _e5618 = phi_13052_;
let _e5620 = phi_13048_;
let _e5622 = phi_13044_;
let _e5624 = phi_13040_;
let _e5626 = phi_13036_;
let _e5628 = phi_13032_;
let _e5630 = phi_13027_;
let _e5632 = phi_13026_;
local_2 = _e5630;
local_32 = _e5630;
local_34 = _e5616;
local_3 = _e5628;
local_4 = _e5626;
local_5 = _e5624;
local_6 = _e5622;
local_7 = _e5620;
local_8 = _e5618;
local_9 = _e5624;
local_10 = _e5622;
let _e5634 = chGeo;
if ((_e5632 < 1i) && _e5634) {
let _e5636 = ro_2;
let _e5637 = chG;
let _e5639 = (_e5636 / vec3(_e5637));
rg = _e5639;
let _e5641 = rg[2u];
let _e5644 = rd_2[2u];
let _e5645 = (-(_e5641) / _e5644);
let _e5646 = rd_2;
let _e5647 = dot(_e5639, _e5646);
param_99 = (_e5639.xy + (_e5646.xy * _e5645));
let _e5652 = chMouth_f((&param_99));
let _e5655 = ((_e5647 * _e5647) - dot(_e5639, _e5639));
let _e5656 = CHUP;
let _e5657 = (_e5656 == 1f);
phi_9864_ = _e5657;
if _e5657 {
let _e5660 = given.uOwn[6i];
phi_9864_ = (_e5660 <= 0f);
}
let _e5663 = phi_9864_;
if _e5663 {
phi_13588_ = 0.38f;
} else {
let _e5664 = CHBALL;
let _e5665 = CHBALL;
phi_13588_ = (_e5664 * _e5665);
}
let _e5668 = phi_13588_;
let _e5673 = max(_e5645, (sqrt(max((_e5655 + _e5668), 0f)) - _e5647));
let _e5677 = given.uRes[1u];
let _e5678 = ((_e5645 * 0.8f) / _e5677);
let _e5682 = (sqrt(max((_e5655 + 0.96f), 0f)) - _e5647);
let _e5683 = chG;
b2_ = vec3<f32>(9000f, 0f, 0f);
b1_ = vec3<f32>(9000f, 0f, 0f);
phi_13592_ = vec2<f32>(99f, 99f);
phi_13589_ = 0i;
loop {
let _e5686 = phi_13592_;
let _e5688 = phi_13589_;
if (_e5688 < 4i) {
let _e5690 = rd_2;
let _e5692 = (f32(_e5688) * 0.32f);
let _e5697 = normalize((_e5639 + (_e5690 * mix(_e5673, _e5682, (_e5692 + 0.02f)))));
w_1 = _e5697;
let _e5700 = w_1[2u];
let _e5706 = CHCELL;
let _e5710 = floor((((_e5697.xy * inverseSqrt(max((0.5f + (0.5f * _e5700)), 0.1f))) / vec2(_e5706)) - vec2<f32>(0.5f, 0.5f)));
let _e5711 = (_e5652 > _e5678);
phi_9951_ = _e5711;
if !(_e5711) {
let _e5714 = b1_[0u];
phi_9951_ = (_e5714 < mix(_e5673, _e5682, (_e5692 - 0.2f)));
}
let _e5719 = phi_9951_;
if _e5719 {
break;
}
if all((_e5710 == _e5686)) {
phi_14948_ = _e5686;
continue;
}
phi_13593_ = 0i;
loop {
let _e5723 = phi_13593_;
if (_e5723 < 4i) {
let _e5731 = (_e5710 + vec2<f32>(f32((_e5723 & 1i)), f32((_e5723 >> u32(1i)))));
id_1 = _e5731;
param_100 = _e5731;
let _e5732 = chTooth_f((&param_100), (&param_101), (&param_102), (&param_103));
let _e5733 = param_101;
let _e5734 = param_102;
let _e5735 = param_103;
let _e5736 = cross(_e5734, _e5735);
let _e5737 = (_e5639 - _e5733);
let _e5741 = CHSL;
ol = vec3<f32>(dot(_e5737, _e5735), dot(_e5737, _e5736), (dot(_e5737, _e5734) * _e5741));
let _e5744 = rd_2;
let _e5748 = CHSL;
dl = vec3<f32>(dot(_e5744, _e5735), dot(_e5744, _e5736), (dot(_e5744, _e5734) * _e5748));
let _e5752 = ol[0u];
let _e5753 = ol[0u];
let _e5756 = ol[1u];
let _e5759 = ol[0u];
let _e5761 = ol[1u];
let _e5764 = vec3<f32>(_e5752, ((0.5f * _e5753) + (0.866f * _e5756)), ((0.5f * _e5759) - (0.866f * _e5761)));
let _e5766 = dl[0u];
let _e5767 = dl[0u];
let _e5770 = dl[1u];
let _e5773 = dl[0u];
let _e5775 = dl[1u];
let _e5778 = vec3<f32>(_e5766, ((0.5f * _e5767) + (0.866f * _e5770)), ((0.5f * _e5773) - (0.866f * _e5775)));
let _e5780 = dl[2u];
let _e5783 = ((_e5778 + vec3(_e5780)) + vec3<f32>(0.0000013f, 0.0000013f, 0.0000013f));
let _e5784 = dl[2u];
let _e5787 = ((vec3(_e5784) - _e5778) + vec3<f32>(0.0000013f, 0.0000013f, 0.0000013f));
let _e5789 = ol[2u];
let _e5793 = (-((_e5764 + vec3(_e5789))) / _e5783);
let _e5794 = ol[2u];
let _e5797 = ((_e5764 - vec3(_e5794)) / _e5787);
let _e5798 = step(vec3<f32>(0f, 0f, 0f), _e5783);
let _e5800 = step(vec3<f32>(0f, 0f, 0f), _e5787);
e_12 = max(mix(_e5793, vec3<f32>(-9f, -9f, -9f), _e5798), mix(_e5797, vec3<f32>(-9f, -9f, -9f), _e5800));
x_2 = min(mix(vec3<f32>(9f, 9f, 9f), _e5793, _e5798), mix(vec3<f32>(9f, 9f, 9f), _e5797, _e5800));
let _e5807 = e_12[0u];
let _e5809 = e_12[1u];
let _e5811 = e_12[2u];
let _e5813 = max(_e5807, max(_e5809, _e5811));
let _e5815 = x_2[0u];
let _e5817 = x_2[1u];
let _e5819 = x_2[2u];
let _e5821 = min(_e5815, min(_e5817, _e5819));
let _e5823 = id_1[0u];
let _e5826 = id_1[1u];
let _e5829 = ((_e5823 + 32f) + (64f * (_e5826 + 32f)));
let _e5835 = b1_[2u];
let _e5842 = vec3<f32>((_e5813 + (10000f * ((step(_e5821, _e5813) + step(_e5813, (_e5645 - 0.1f))) + select(0f, 1f, (_e5829 == _e5835))))), (_e5821 - _e5813), _e5829);
h_3 = _e5842;
let _e5844 = h_3[0u];
let _e5846 = b1_[0u];
let _e5848 = b2_;
let _e5849 = h_3[0u];
let _e5851 = b2_[0u];
let _e5855 = b1_;
let _e5856 = vec3(step(_e5844, _e5846));
b2_ = mix(mix(_e5848, _e5842, vec3(step(_e5849, _e5851))), _e5855, _e5856);
b1_ = mix(_e5855, _e5842, _e5856);
continue;
} else {
break;
}
continuing {
phi_13593_ = (_e5723 + 1i);
}
}
phi_14948_ = _e5710;
continue;
} else {
break;
}
continuing {
let _e5861 = phi_14948_;
phi_13592_ = _e5861;
phi_13589_ = (_e5688 + 1i);
}
}
phi_14789_ = _e5618;
phi_14671_ = _e5620;
phi_14590_ = _e5622;
phi_14512_ = (_e5645 * _e5683);
phi_14395_ = -2i;
phi_14279_ = -2i;
phi_14201_ = 1f;
if (_e5652 < _e5678) {
let _e5865 = b1_[2u];
let _e5870 = b1_[2u];
let _e5874 = (vec2<f32>((_e5865 - (floor((_e5865 / 64f)) * 64f)), floor((_e5870 * 0.015625f))) - vec2<f32>(32f, 32f));
let _e5876 = b2_[2u];
let _e5881 = b2_[2u];
let _e5887 = b1_[0u];
let _e5889 = chG;
let _e5890 = (min(_e5887, _e5682) * _e5889);
let _e5892 = b2_[0u];
let _e5894 = chG;
let _e5896 = b1_[0u];
let _e5898 = select(-3i, 0i, (_e5896 < _e5682));
let _e5899 = b2_[0u];
if (_e5898 < 0i) {
phi_13599_ = 1f;
} else {
let _e5904 = b1_[1u];
let _e5906 = b1_[0u];
phi_13599_ = clamp(((_e5904 * _e5677) / (1.6f * _e5906)), 0f, 1f);
}
let _e5911 = phi_13599_;
phi_14797_ = (vec2<f32>((_e5876 - (floor((_e5876 / 64f)) * 64f)), floor((_e5881 * 0.015625f))) - vec2<f32>(32f, 32f));
phi_14598_ = (min(_e5892, _e5682) * _e5894);
phi_14518_ = _e5890;
phi_14401_ = select(-3i, 0i, (_e5899 < _e5682));
phi_14285_ = _e5898;
phi_14207_ = _e5911;
if (_e5652 > -(_e5678)) {
let _e5914 = chG;
phi_14797_ = _e5874;
phi_14598_ = _e5890;
phi_14518_ = (_e5645 * _e5914);
phi_14401_ = _e5898;
phi_14285_ = -2i;
phi_14207_ = (0.5f + ((0.5f * _e5652) / _e5678));
}
let _e5920 = phi_14797_;
let _e5922 = phi_14598_;
let _e5924 = phi_14518_;
let _e5926 = phi_14401_;
let _e5928 = phi_14285_;
let _e5930 = phi_14207_;
phi_14789_ = _e5920;
phi_14671_ = _e5874;
phi_14590_ = _e5922;
phi_14512_ = _e5924;
phi_14395_ = _e5926;
phi_14279_ = _e5928;
phi_14201_ = _e5930;
}
let _e5932 = phi_14789_;
let _e5934 = phi_14671_;
let _e5936 = phi_14590_;
let _e5938 = phi_14512_;
let _e5940 = phi_14395_;
let _e5942 = phi_14279_;
let _e5944 = phi_14201_;
local_20 = _e5932;
local_21 = _e5934;
local_23 = _e5936;
local_25 = _e5938;
local_27 = _e5940;
local_29 = _e5942;
local_31 = _e5944;
continue;
} else {
break;
}
continuing {
phi_13257_ = 0f;
let _e7455 = local_20;
phi_13052_ = _e7455;
let _e7458 = local_21;
phi_13048_ = _e7458;
let _e7463 = local_23;
phi_13044_ = _e7463;
let _e7468 = local_25;
phi_13040_ = _e7468;
let _e7473 = local_27;
phi_13036_ = _e7473;
let _e7478 = local_29;
phi_13032_ = _e7478;
let _e7483 = local_31;
phi_13027_ = _e7483;
phi_13026_ = (_e5632 + 1i);
}
}
let _e5947 = local_2;
let _e7509 = local_32;
phi_13395_ = _e7509;
if (_e5947 > 0.8f) {
phi_13395_ = 1f;
}
let _e5950 = phi_13395_;
phi_13435_ = vec3<f32>(0f, 0f, 0f);
let _e7515 = local_34;
phi_13255_ = _e7515;
phi_13029_ = 0i;
loop {
let _e5952 = phi_13435_;
let _e5954 = phi_13255_;
let _e5956 = phi_13029_;
phi_13527_ = _e5952;
if (_e5956 < 2i) {
let _e5958 = (_e5956 == 0i);
let _e5960 = local_3;
let _e5962 = local_4;
let _e5963 = select(_e5962, _e5960, _e5958);
let _e5965 = local_5;
let _e5967 = local_6;
let _e5968 = select(_e5967, _e5965, _e5958);
let _e5971 = given.uRes[1u];
let _e5972 = (_e5968 / _e5971);
let _e5973 = max(_e5963, 0i);
let _e5974 = ro_2;
let _e5975 = rd_2;
let _e5977 = (_e5974 + (_e5975 * _e5968));
q_3 = _e5977;
let _e5978 = (_e5963 >= 0i);
param_104 = _e5977;
let _e5979 = chRock_f((&param_104), (&param_105));
let _e5980 = param_105;
let _e5981 = chKey;
let _e5982 = (_e5981 - _e5977);
let _e5983 = chFar;
let _e5984 = (_e5983 - _e5977);
let _e5985 = normalize(_e5982);
let _e5986 = normalize(_e5984);
let _e5988 = chA[_e5973];
let _e5990 = chB[_e5973];
let _e5993 = ((_e5990 - (_e5988 * 0.5f)) * 1.1547f);
let _e5996 = chC[_e5973];
C_1 = _e5996;
let _e5998 = chW[_e5973];
W_1 = _e5998;
let _e5999 = f32(_e5973);
let _e6000 = chGeo;
let _e6001 = CHSL;
let _e6003 = chGeo;
phi_13254_ = _e5954;
phi_13222_ = 0f;
phi_13125_ = vec3<f32>(1f, 1f, 1f);
phi_13116_ = _e5999;
phi_13088_ = 1f;
phi_13082_ = _e5993;
phi_13068_ = _e5990;
phi_13064_ = _e5988;
phi_13059_ = _e5999;
phi_13056_ = cross(_e5988, _e5993);
if _e6003 {
let _e6006 = local_7;
let _e6008 = local_8;
param_106 = select(_e6008, _e6006, vec2(_e5958));
let _e6010 = chTooth_f((&param_106), (&param_107), (&param_108), (&param_109));
let _e6011 = param_107;
let _e6012 = param_108;
let _e6013 = param_109;
let _e6014 = chG;
let _e6015 = (_e6010 * _e6014);
let _e6016 = chG;
let _e6017 = (_e6011 * _e6016);
tip_1 = _e6017;
let _e6018 = cross(_e6012, _e6013);
let _e6021 = ((_e6013 * 0.5f) + (_e6018 * 0.866f));
C_1 = vec4<f32>(dot(_e6017, _e6013), dot(_e6017, _e6021), dot(_e6017, _e6012), 1f);
let _e6026 = CHSL;
let _e6028 = C_1[2u];
let _e6031 = (_e6026 * (_e6028 - dot(_e5977, _e6012)));
W_1 = vec4<f32>(_e6031, _e6031, _e6031, 0f);
let _e6035 = fract((_e6015 * 137f));
let _e6038 = tip_1[0u];
let _e6039 = (_e6035 * 2.7f);
let _e6043 = tip_1[1u];
let _e6048 = tip_1[0u];
let _e6049 = chG;
let _e6054 = tip_1[0u];
let _e6055 = chG;
let _e6063 = chKey;
let _e6066 = q_3[2u];
let _e6068 = q_3[2u];
let _e6070 = chKey[2u];
if _e5978 {
phi_13054_ = (_e5977 + (((_e6063 - _e5977) * _e6066) / vec3(max((_e6068 - _e6070), 0.1f)))).xy;
} else {
phi_13054_ = _e5977.xy;
}
let _e6079 = phi_13054_;
let _e6080 = chG;
param_110 = (_e6079 / vec2(_e6080));
let _e6083 = chMouth_f((&param_110));
if _e5978 {
let _e6086 = CHWET;
phi_13055_ = ((4f * smoothstep(-0.1f, 0.06f, _e6083)) * (1f - _e6086));
} else {
phi_13055_ = 0f;
}
let _e6090 = phi_13055_;
phi_13254_ = _e6090;
phi_13222_ = _e6083;
phi_13125_ = mix(mix(vec3<f32>(0.26f, 0.19f, 0.15f), vec3<f32>(0.3f, 0.11f, 0.56f), vec3(smoothstep(-0.9f, -0.35f, (_e6048 / _e6049)))), vec3<f32>(0.9f, 0.92f, 0.95f), vec3(smoothstep(0.15f, 0.8f, ((_e6054 / _e6055) + (0.2f * (_e6035 - 0.5f))))));
phi_13116_ = (_e6035 * 9f);
phi_13088_ = _e6015;
phi_13082_ = _e6018;
phi_13068_ = _e6021;
phi_13064_ = _e6013;
phi_13059_ = (step(1f, (_e6038 + _e6039)) + (2f * step(-1f, (_e6043 - _e6039))));
phi_13056_ = _e6012;
}
let _e6092 = phi_13254_;
let _e6094 = phi_13222_;
let _e6096 = phi_13125_;
let _e6098 = phi_13116_;
let _e6100 = phi_13088_;
let _e6102 = phi_13082_;
let _e6104 = phi_13068_;
let _e6106 = phi_13064_;
let _e6108 = phi_13059_;
let _e6110 = phi_13056_;
let _e6111 = CHMOVED;
local_35 = _e6092;
phi_13110_ = _e6108;
phi_13095_ = select(0f, _e6001, _e6000);
if (_e6111 && _e2273) {
let _e6115 = C_1[2u];
let _e6119 = chK[_e5973][0u];
let _e6120 = W_1;
let _e6121 = _e6120.xyz;
let _e6124 = chK[_e5973][0u];
let _e6128 = (_e6121 * max((1f - (_e6124 * (dot(_e5977, _e6110) - _e6115))), 0.03f));
W_1[0u] = _e6128.x;
W_1[1u] = _e6128.y;
W_1[2u] = _e6128.z;
phi_13110_ = select(_e6108, 4f, (_e5973 == 9i));
phi_13095_ = (_e6119 * dot(_e6121, vec3<f32>(0.333f, 0.333f, 0.333f)));
}
let _e6138 = phi_13110_;
let _e6140 = phi_13095_;
let _e6143 = C_1[2u];
let _e6147 = C_1[0u];
O = vec3<f32>((dot(_e5977, _e6110) - _e6143), (dot(_e5977, _e6106) - _e6147), 0f);
let _e6152 = C_1[1u];
let _e6153 = (dot(_e5977, _e6104) - _e6152);
let _e6155 = O[1u];
O[2u] = ((_e6153 - (0.5f * _e6155)) * 1.1547f);
let _e6160 = O[1u];
let _e6161 = O[1u];
let _e6163 = vec3<f32>(_e6160, _e6153, (_e6161 - _e6153));
let _e6164 = W_1;
d3_ = (_e6164.xyz - abs(_e6163));
let _e6169 = O[0u];
let _e6171 = W_1[3u];
let _e6172 = O[1u];
let _e6175 = O[0u];
let _e6176 = W_1[3u];
let _e6177 = O[1u];
let _e6179 = O[2u];
let _e6184 = vec2<f32>((_e6169 + (_e6171 * _e6172)), (_e6175 - (_e6176 * ((0.7f * _e6177) - (0.6f * _e6179)))));
let _e6185 = W_1[3u];
if (_e6185 > 0f) {
if _e2273 {
let _e6189 = chK[_e5973][1u];
phi_13071_ = _e6189;
} else {
let _e6191 = C_1[3u];
phi_13071_ = _e6191;
}
let _e6193 = phi_13071_;
let _e6197 = W_1[3u];
let _e6198 = W_1[3u];
phi_13072_ = ((vec2(_e6193) - abs(_e6184)) * inverseSqrt((1f + (_e6197 * _e6198))));
} else {
phi_13072_ = vec2<f32>(9f, 9f);
}
let _e6204 = phi_13072_;
h2_ = _e6204;
let _e6206 = d3_[0u];
let _e6208 = d3_[1u];
let _e6210 = d3_[2u];
let _e6214 = h2_[0u];
let _e6216 = h2_[1u];
let _e6218 = min(min(_e6206, min(_e6208, _e6210)), min(_e6214, _e6216));
let _e6219 = d3_;
let _e6221 = step(_e6219, vec3(_e6218));
m3_ = _e6221;
let _e6222 = sign(_e6163);
sg = _e6222;
let _e6224 = step(_e6204, vec2(_e6218));
m2_ = _e6224;
sh2_ = sign(_e6184);
let _e6227 = m3_[0u];
let _e6229 = sg[0u];
let _e6233 = m3_[1u];
let _e6235 = sg[1u];
let _e6240 = m3_[2u];
let _e6242 = sg[2u];
let _e6244 = (_e6106 - _e6104);
let _e6248 = m2_[0u];
let _e6250 = sh2_[0u];
let _e6252 = W_1[3u];
let _e6258 = m2_[1u];
let _e6260 = sh2_[1u];
let _e6262 = W_1[3u];
n_3 = (((((_e6106 * (_e6227 * _e6229)) + (_e6104 * (_e6233 * _e6235))) + (_e6244 * (_e6240 * _e6242))) + ((_e6110 + (_e6106 * _e6252)) * (_e6248 * _e6250))) + ((_e6110 - (((_e6106 * 0.7f) - (_e6102 * 0.6f)) * _e6262)) * (_e6258 * _e6260)));
d3_ = (_e6219 + (_e6221 * 9f));
h2_ = (_e6204 + (_e6224 * 9f));
let _e6279 = d3_[0u];
let _e6280 = d3_[1u];
let _e6281 = d3_[2u];
let _e6284 = h2_[0u];
let _e6285 = h2_[1u];
let _e6289 = W_1[0u];
let _e6291 = W_1[1u];
let _e6292 = max(_e6289, _e6291);
let _e6293 = chGeo;
if _e6293 {
let _e6294 = O[0u];
phi_13091_ = clamp((1f + (_e6294 / _e6100)), 0f, 1f);
} else {
let _e6298 = O[0u];
let _e6301 = C_1[3u];
phi_13091_ = clamp((0.5f + ((0.5f * _e6298) / _e6301)), 0f, 1f);
}
let _e6306 = phi_13091_;
let _e6307 = n_3;
let _e6308 = (_e6110 * _e6140);
n_3 = normalize(((_e6307 + _e6308) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
if !(_e5978) {
let _e6313 = rd_2;
n_3 = -(_e6313);
}
let _e6315 = rd_2;
let _e6316 = n_3;
let _e6317 = refract(_e6315, _e6316, 0.66f);
dl_1 = vec3<f32>(dot(_e6317, _e6106), dot(_e6317, _e6104), 0f);
let _e6322 = dl_1[0u];
let _e6324 = dl_1[1u];
dl_1[2u] = (_e6322 - _e6324);
let _e6327 = dl_1;
let _e6328 = (_e6327 + vec3<f32>(0.0000013f, 0.0000013f, 0.0000013f));
dl_1 = _e6328;
let _e6329 = W_1;
let _e6331 = sign(_e6328);
let _e6334 = (((_e6329.xyz * _e6331) - _e6163) / _e6328);
ex = _e6334;
let _e6336 = ex[0u];
let _e6338 = ex[1u];
let _e6340 = ex[2u];
let _e6343 = max(min(_e6336, min(_e6338, _e6340)), 0f);
let _e6345 = step(_e6334, vec3(_e6343));
m3_ = _e6345;
sg = _e6331;
let _e6346 = m3_[0u];
let _e6347 = sg[0u];
let _e6350 = m3_[1u];
let _e6351 = sg[1u];
let _e6355 = m3_[2u];
let _e6356 = sg[2u];
let _e6364 = ex[0u];
let _e6365 = ex[1u];
let _e6367 = ex[1u];
let _e6368 = ex[2u];
let _e6370 = ex[0u];
let _e6371 = ex[2u];
let _e6377 = cross(_e6316, _e6110);
let _e6380 = O;
let _e6382 = dl_1[0u];
let _e6383 = dl_1[1u];
let _e6384 = dl_1[0u];
let _e6390 = (_e6380 + (vec3<f32>(dot(_e6317, _e6110), _e6382, ((_e6383 - (0.5f * _e6384)) * 1.1547f)) * _e6343));
let _e6399 = given.uKind[i32(min((_e6138 - (floor((_e6138 / 5f)) * 5f)), 4f))];
let _e6400 = CHUED;
let _e6401 = chGeo;
phi_13128_ = _e6399;
if (_e6400 && _e6401) {
let _e6405 = given.uKind[0i];
let _e6408 = given.uKind[1i];
let _e6410 = q_3[0u];
let _e6411 = chG;
let _e6418 = given.uKind[3i];
let _e6419 = q_3[0u];
let _e6420 = chG;
phi_13128_ = mix(mix(_e6405, _e6408, vec3(smoothstep(-0.9f, -0.2f, (_e6410 / _e6411)))), _e6418, vec3(smoothstep(0.1f, 0.8f, ((_e6419 / _e6420) + (0.05f * (_e6098 - 4f))))));
}
let _e6429 = phi_13128_;
let _e6432 = mix(vec3<f32>(0.75f, 0.72f, 0.74f), _e6096, vec3(smoothstep(0.1f, 0.8f, _e6306)));
let _e6433 = CHGEM;
phi_13141_ = _e6432;
if (_e6433 > 0f) {
let _e6437 = CHGEM;
phi_13141_ = mix(_e6432, ((_e6429 * _e6429) * 1.5f), vec3(_e6437));
}
let _e6441 = phi_13141_;
let _e6445 = mix(_e6306, (1f - _e6306), select(0f, 1f, (_e5973 == 4i)));
let _e6450 = given.uDrone;
let _e6452 = given.uPad;
let _e6454 = given.uTexture;
let _e6456 = given.uPhrase;
let _e6460 = given.uHits;
let _e6465 = (dot(select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (vec4(_e6138) == vec4<f32>(0f, 1f, 2f, 3f))), vec4<f32>(_e6450, _e6452, _e6454, _e6456)) + ((0.7f * _e6460) * select(0f, 1f, (_e6138 == 4f))));
let _e6466 = CHMOVED;
phi_13132_ = _e6465;
if (_e6466 && _e2273) {
phi_13132_ = (_e6465 + (0.5f * _e6460));
}
let _e6471 = phi_13132_;
let _e6479 = ((fract((((_e6445 * 9f) - (_e2278 * 0.08f)) + (_e5999 * 0.37f))) - 0.5f) * 14f);
let _e6484 = (1f + (_e6445 * (2.2f + ((4f * _e6445) * _e6445))));
let _e6485 = (1f / _e6484);
let _e6488 = (_e5977.xy - (sin((vec2<f32>(0.31f, 0.23f) * _e2286)) * 1.6f));
let _e6489 = dot(_e6488, _e6488);
let _e6492 = (1f / (1f + (_e6479 * _e6479)));
let _e6497 = given.uKind[i32(min(_e6138, 4f))];
let _e6503 = chGeo;
if _e6503 {
phi_13136_ = (_e6098 * 0.11111111f);
} else {
phi_13136_ = _e6445;
}
let _e6506 = phi_13136_;
param_111 = _e6506;
let _e6507 = band_f((&param_111));
let _e6509 = chGeo;
let _e6519 = given.uEnergy;
let _e6524 = (((_e6497 * (((_e6471 * _e6485) * (((5.5f / _e6484) * _e6485) + 0.08f)) + (((_e6507 * mix((_e6492 * _e6492), 0.2f, select(0f, 1f, _e6509))) * (0.15f + _e6471)) * _e6485))) * (0.5f + (1.1f * _e6519))) * step(_e6138, 4.5f));
let _e6525 = chGeo;
if _e6525 {
let _e6531 = given.uKind[4i];
phi_13142_ = ((_e6524 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e6441 * 3f))) + ((((_e6531 + vec3<f32>(0.3f, 0.3f, 0.3f)) * _e6460) * 2f) / vec3((1f + (_e6489 * (1.4f + (2f * _e6489)))))));
} else {
phi_13142_ = _e6524;
}
let _e6543 = phi_13142_;
let _e6546 = given.uKind[3i];
let _e6548 = given.uKeys;
let _e6552 = chGeo;
if _e6552 {
phi_13145_ = step(6.5f, _e6098);
} else {
phi_13145_ = step(8.5f, _e5999);
}
let _e6556 = phi_13145_;
let _e6558 = (_e6543 + (((_e6546 * _e6548) * smoothstep(0.35f, 1f, _e6306)) * _e6556));
let _e6559 = CHDAY;
phi_13147_ = _e6558;
if (_e6559 > 0f) {
let _e6561 = CHDAY;
phi_13147_ = (_e6558 * (1f + (2.2f * _e6561)));
}
let _e6566 = phi_13147_;
let _e6567 = CHOWN;
phi_13293_ = _e6566;
if (_e6567 > 0f) {
let _e6569 = CHOWN;
let _e6573 = CHOWN;
phi_13293_ = ((_e6566 * (1f + (1.6f * _e6569))) + ((((_e6429 * _e6573) * _e6429) * (0.5f + (1.4f * _e6471))) * (0.3f + (0.9f / _e6484))));
}
let _e6584 = phi_13293_;
let _e6586 = (4f / (0.25f + _e6292));
let _e6589 = (_e5977 + (vec3<f32>(0.6f, -0.5f, 0.4f) * _e5977.yxx));
param_112 = (_e6589 * 8.1f);
let _e6591 = chNoise_f((&param_112));
if _e5978 {
let _e6594 = O[0u];
phi_13157_ = vec3<f32>((dot(_e5977, _e6377) * 35f), (_e6594 * 1.2f), ((dot(_e6221, (vec3<f32>(1f, 2f, 3f) + (_e6222 * 2.5f))) + dot(_e6224, vec2<f32>(9f, 11f))) * 9f));
} else {
let _e6598 = chGeo;
phi_13157_ = (_e6589 * select(23f, 6f, _e6598));
}
let _e6602 = phi_13157_;
param_113 = _e6602;
let _e6603 = chNoise_f((&param_113));
N = vec3<f32>(0f, _e6591, _e6603);
if _e5978 {
let _e6605 = O;
phi_13162_ = ((mix(_e6605, _e6390, vec3<f32>(0.12f, 0.12f, 0.12f)) * vec3<f32>(0.5f, _e6586, _e6586)) + vec3((_e6098 * 11f)));
} else {
phi_13162_ = (_e6589 * 1.7f);
}
let _e6614 = phi_13162_;
param_114 = _e6614;
let _e6615 = chNoiseD_f((&param_114));
D1_ = _e6615;
if _e5978 {
let _e6616 = O;
phi_13164_ = ((mix(_e6616, _e6390, vec3<f32>(0.6f, 0.6f, 0.6f)) * vec3<f32>(0.5f, _e6586, _e6586)) + vec3((_e6098 * 11f)));
} else {
phi_13164_ = (_e6589 * 4.3f);
}
let _e6625 = phi_13164_;
param_115 = _e6625;
let _e6626 = chNoiseD_f((&param_115));
D2_ = _e6626;
let _e6628 = D1_[0u];
let _e6630 = D2_[0u];
let _e6631 = vec2<f32>(_e6628, _e6630);
A = _e6631;
let _e6633 = A[1u];
N[0u] = _e6633;
let _e6636 = (1f + dot(_e5982, _e5982));
let _e6637 = (1f / _e6636);
let _e6639 = (1f + dot(_e5984, _e5984));
let _e6640 = (1f / _e6639);
let _e6641 = chGeo;
if _e6641 {
phi_13184_ = ((_e6306 * 0.9f) - 0.1f);
} else {
phi_13184_ = _e5979;
}
let _e6645 = phi_13184_;
if _e5978 {
let _e6647 = N[2u];
let _e6651 = ((_e6647 - 0.5f) * clamp((0.015f / _e5972), 0f, 1f));
let _e6654 = N[1u];
let _e6657 = (0.012f + ((0.07f * _e6292) * smoothstep(0.55f, 0.85f, _e6654)));
let _e6659 = max(_e6657, (1.5f * _e5972));
let _e6665 = ((1f - smoothstep((0.4f * _e6659), _e6659, min(min(_e6279, min(_e6280, _e6281)), min(_e6284, _e6285)))) * min(1f, (_e6657 / _e6659)));
let _e6667 = A[0u];
let _e6668 = A[1u];
let _e6671 = chGeo;
let _e6673 = ((0.5f * (_e6667 + _e6668)) * select(1f, 0.6f, _e6671));
let _e6674 = n_3;
let _e6678 = N;
let _e6684 = normalize(((_e6674 + ((_e6377 * 0.26f) * _e6651)) + (((_e6678.yzx - vec3<f32>(0.5f, 0.5f, 0.5f)) * _e6665) * 1.3f)));
let _e6685 = O[0u];
let _e6687 = O[1u];
let _e6690 = O[2u];
let _e6708 = dot(((((vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0f, 0f), vec2<f32>(0.09f, 0.09f), abs((fract((((((vec2<f32>(0.55f, 0.45f) * _e6685) + (vec2<f32>(0.5f, 0.9f) * _e6687)) - (vec2<f32>(0.4f, 0.1f) * _e6690)) + vec2<f32>(0.1f, 0.43f)) + vec2((0.3f * _e6098)))) - vec2<f32>(0.5f, 0.5f))))) * smoothstep(vec2<f32>(0.4f, 0.4f), vec2<f32>(0.7f, 0.7f), _e6631)) * 0.7f) + (smoothstep(vec2<f32>(0.55f, 0.55f), vec2<f32>(0.8f, 0.8f), _e6631) * 0.42f)), vec2<f32>(1f, 1f));
let _e6709 = rd_2;
let _e6711 = clamp(dot(_e6709, _e5985), 0f, 1f);
let _e6713 = (_e6711 * (_e6711 * _e6711));
let _e6714 = chGeo;
if _e6714 {
phi_13268_ = (1.1f + (1.2f * _e6673));
} else {
phi_13268_ = (0.5f + (0.9f * _e6673));
}
let _e6720 = phi_13268_;
let _e6721 = chGeo;
let _e6726 = ((select(0.25f, 0.5f, _e6721) + (0.3f * _e6673)) + (0.6f * _e6665));
let _e6727 = chKeyC;
let _e6732 = ((_e6727 * _e6637) * exp((-(_e6720) * _e6092)));
let _e6733 = chFarC;
let _e6743 = (((_e6733 * vec3<f32>(1f, 0.9f, 0.8f)) * _e6640) / vec3((1f + ((_e6720 * _e6343) * (0.5f + ((0.2f * _e6720) * _e6343))))));
let _e6744 = chGeo;
let _e6750 = (mix(select(vec3<f32>(0.52f, 0.6f, 0.58f), vec3<f32>(0.6f, 0.64f, 0.62f), vec3(_e6744)), vec3<f32>(0.9f, 0.83f, 0.72f), vec3(smoothstep(0.1f, 0.8f, _e6673))) * _e6441);
let _e6752 = clamp(dot(_e6684, _e5985), 0f, 1f);
let _e6754 = chGeo;
if _e6754 {
phi_13279_ = 0.03f;
} else {
phi_13279_ = (0.14f + ((2.4f * _e6713) * _e6713));
}
let _e6759 = phi_13279_;
let _e6761 = (0.35f * _e6708);
let _e6765 = clamp(dot(_e6684, _e5986), 0f, 1f);
let _e6773 = chGeo;
let _e6784 = ((_e6750 * ((_e6732 * (((_e6726 * _e6752) + _e6759) + _e6761)) + (_e6743 * (((_e6726 * _e6765) + 0.2f) + _e6761)))) + ((((_e6750 * vec3<f32>(0.8f, 0.95f, 1.1f)) * (select(0.11f, 0.02f, _e6773) + (0.04f * _e2314))) * clamp((0.1f + dot(_e6684, vec3<f32>(-0.62f, 0.62f, -0.48f))), 0f, 1f)) * (0.4f + _e6673)));
param_116 = (_e5977 + (_e6317 * _e6343));
param_117 = reflect(_e6317, -(normalize((((((_e6106 * (_e6346 * _e6347)) + (_e6104 * (_e6350 * _e6351))) + (_e6244 * (_e6355 * _e6356))) + _e6308) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)))));
let _e6787 = chEnv_f((&param_116), (&param_117));
let _e6788 = (dot(_e6345, vec3<f32>(1.3f, 2.1f, 5.7f)) * 3.1f);
let _e6794 = (_e6732 + _e6743);
let _e6800 = ((_e6787 * (0.6f + fract((_e6788 + (_e6098 * 0.37f))))) + ((_e6794 * 0.16f) * (1f - smoothstep(0f, (0.05f + _e5972), (0.5f * (min(max(_e6364, _e6365), min(max(_e6367, _e6368), max(_e6370, _e6371))) - _e6343))))));
let _e6801 = CHGEM;
phi_13285_ = _e6784;
phi_13282_ = _e6800;
if (_e6801 > 0f) {
let _e6803 = CHGEM;
let _e6807 = CHGEM;
let _e6811 = CHGEM;
phi_13285_ = (_e6784 * (1f - (0.45f * _e6803)));
phi_13282_ = ((_e6800 * (1f + (3f * _e6807))) + ((_e6794 * (_e6811 * 0.5f)) * (0.25f + fract((_e6788 + _e6098)))));
}
let _e6820 = phi_13285_;
let _e6822 = phi_13282_;
let _e6840 = ((_e6820 + ((_e6822 * _e6441) / vec3((1f + ((_e6343 * (0.5f + _e6673)) * (1f + _e6343)))))) + (_e6584 * (((0.1f + ((0.7f * _e6673) * _e6673)) + (0.9f * _e6708)) + (0.4f * _e6665))));
let _e6841 = CHDAY;
phi_13310_ = _e6840;
if (_e6841 > 0f) {
let _e6844 = CHDAY;
phi_13310_ = (_e6840 * mix(vec3<f32>(1f, 1f, 1f), (_e6429 * 1.3f), vec3((_e6844 * clamp((_e6485 * _e6471), 0f, 1f)))));
}
let _e6852 = phi_13310_;
let _e6853 = CHFILL;
phi_13314_ = vec3<f32>(0f, 0f, 0f);
phi_13311_ = _e6852;
if _e6853 {
param_118 = _e6684;
param_119 = _e2276;
let _e6854 = chFill_f((&param_118), (&param_119));
let _e6859 = CHGEM;
phi_13314_ = _e6854;
phi_13311_ = (_e6852 + (((_e6854 * _e6750) * (0.45f + (0.6f * _e6673))) * (1f - (0.5f * _e6859))));
}
let _e6865 = phi_13314_;
let _e6867 = phi_13311_;
let _e6868 = CHDULL;
phi_13318_ = _e6867;
if (_e6868 > 0f) {
let _e6877 = chKeyC;
let _e6893 = CHDULL;
phi_13318_ = mix(_e6867, ((((_e6429 * ((0.45f + (0.5f * _e6673)) + (0.3f * _e6651))) * (1f + _e6665)) * ((((((_e6732 + ((_e6877 * _e6637) * 0.25f)) * (0.1f + (0.9f * _e6752))) * 0.9f) + (_e6743 * (0.12f + _e6765))) + _e6865) + vec3<f32>(0.02f, 0.02f, 0.02f))) + (_e6584 * 0.35f)), vec3(_e6893));
}
let _e6897 = phi_13318_;
let _e6898 = rd_2;
let _e6902 = (1f - clamp(-(dot(_e6898, _e6684)), 0f, 1f));
let _e6903 = (_e6902 * _e6902);
param_120 = _e5977;
param_121 = reflect(_e6898, _e6684);
let _e6905 = chEnv_f((&param_120), (&param_121));
let _e6906 = chGeo;
let _e6912 = CHDULL;
let _e6916 = (_e6897 + ((_e6905 * (select(0.08f, 0.35f, _e6906) + ((1.4f * _e6903) * _e6903))) * (1f - (0.6f * _e6912))));
let _e6917 = CHOP;
let _e6919 = chGeo;
phi_13326_ = _e6916;
if ((_e6917 > 0f) && !(_e6919)) {
let _e6922 = rd_2;
param_122 = reflect(_e6922, _e6684);
let _e6924 = chSky_f((&param_122));
let _e6930 = CHDULL;
phi_13326_ = (_e6916 + (((_e6924 * _e2276) * (0.04f + ((0.5f * _e6903) * _e6903))) * (1f - (0.7f * _e6930))));
}
let _e6936 = phi_13326_;
let _e6937 = N[1u];
let _e6943 = N[0u];
let _e6947 = n_3[1u];
let _e6951 = CHDUST;
phi_13327_ = (_e6936 * (mix(vec3<f32>(1f, 1f, 1f), _e6951, vec3(max((1f - smoothstep(0.05f, 0.55f, (_e6645 + (0.35f * (_e6937 - 0.5f))))), ((0.5f * smoothstep(0.5f, 0.75f, _e6943)) * clamp(_e6947, 0f, 1f))))) * smoothstep(-0.05f, 0.4f, _e6645)));
} else {
let _e6966 = chGeo;
let _e6970 = N;
let _e6973 = chGeo;
n_3 = normalize((((_e5980 / vec3((length(_e5980) + 0.0001f))) - (((_e6615.yzw * 0.7f) + (_e6626.yzw * 0.6f)) * select(1f, 0.35f, _e6966))) + (((_e6970 - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.5f) * select(1f, 0.4f, _e6973))));
let _e6979 = N[1u];
let _e6983 = A[0u];
let _e6987 = N[2u];
let _e6991 = chGeo;
phi_13228_ = (mix(vec3<f32>(0.042f, 0.016f, 0.008f), vec3<f32>(0.075f, 0.031f, 0.014f), vec3(_e6979)) * ((0.6f + (0.5f * _e6983)) + (0.4f * _e6987)));
if _e6991 {
if (_e5963 < -2i) {
let _e6993 = N[2u];
phi_13224_ = (vec3<f32>(0.05f, 0.04f, 0.06f) * (0.3f + _e6993));
} else {
let _e6996 = N[0u];
let _e6999 = N[2u];
let _e7003 = N[1u];
phi_13224_ = mix(vec3<f32>(0.34f, 0.33f, 0.34f), (vec3<f32>(0.085f, 0.08f, 0.076f) * ((0.8f + (0.5f * _e6996)) + (0.6f * _e6999))), vec3(smoothstep(0.02f, 0.07f, (_e6094 + (0.05f * (_e7003 - 0.5f))))));
}
let _e7011 = phi_13224_;
phi_13228_ = _e7011;
}
let _e7013 = phi_13228_;
let _e7016 = given.uOwn[3i];
phi_13230_ = _e7013;
if (_e7016 > 0f) {
let _e7018 = A[0u];
let _e7021 = N[2u];
let _e7024 = (vec3<f32>(0.5f, 0.47f, 0.44f) * ((0.72f + (0.3f * _e7018)) + (0.2f * _e7021)));
let _e7025 = chGeo;
phi_13229_ = _e7024;
if (_e7025 && (_e5963 > -3i)) {
let _e7028 = A[0u];
let _e7031 = (_e6094 + (0.02f * (_e7028 - 0.5f)));
let _e7034 = given.uKind[2i];
phi_13229_ = (_e7024 * mix(vec3<f32>(1f, 1f, 1f), (mix(vec3<f32>(0.32f, 0.32f, 0.32f), _e7034, vec3<f32>(0.45f, 0.45f, 0.45f)) * 1.3f), vec3(((0.5f + (0.5f * sin(((_e7031 * 95f) + (2.5f * sin((_e7031 * 31f))))))) * smoothstep(0.75f, 0f, _e7031)))));
}
let _e7051 = phi_13229_;
phi_13230_ = mix(_e7013, _e7051, vec3((_e7016 * select(1f, 0.5f, (_e5963 < -2i)))));
}
let _e7058 = phi_13230_;
let _e7059 = (_e7016 < 0f);
phi_13264_ = 0f;
phi_13231_ = _e7058;
if _e7059 {
let _e7060 = N[2u];
let _e7066 = rd_2;
let _e7067 = n_3;
let _e7070 = clamp(dot(reflect(_e7066, _e7067), _e5985), 0f, 1f);
let _e7071 = (_e7070 * _e7070);
phi_13264_ = (((((-0.16f * _e7016) * _e7071) * _e7071) * _e7071) * _e7071);
phi_13231_ = mix(_e7058, (vec3<f32>(0.011f, 0.012f, 0.014f) * (0.6f + _e7060)), vec3(-(_e7016)));
}
let _e7078 = phi_13264_;
let _e7080 = phi_13231_;
let _e7081 = chKeyC;
let _e7083 = chGeo;
if _e7083 {
phi_13232_ = 1f;
} else {
phi_13232_ = min((50f / _e6636), 1.6f);
}
let _e7087 = phi_13232_;
let _e7092 = n_3;
let _e7098 = chFarC;
let _e7112 = (_e7080 * ((((((_e7081 * _e6637) * _e7087) * exp((-1.5f * _e6092))) * clamp((0.08f + (0.92f * dot(_e7092, _e5985))), 0f, 1f)) + ((((_e7098 * _e6640) * clamp((0.1f + (0.9f * dot(_e7092, _e5986))), 0f, 1f)) * 5f) / vec3((1f + (2f / _e6639))))) + vec3<f32>(0.01f, 0.01f, 0.01f)));
let _e7113 = CHFILL;
phi_13265_ = _e7112;
if _e7113 {
let _e7114 = n_3;
param_123 = _e7114;
param_124 = _e2276;
let _e7115 = chFill_f((&param_123), (&param_124));
phi_13265_ = (_e7112 + (_e7080 * _e7115));
}
let _e7119 = phi_13265_;
phi_13328_ = _e7119;
if _e7059 {
let _e7120 = chKeyC;
phi_13328_ = (_e7119 + ((_e7120 * _e7078) * _e6637));
}
let _e7125 = phi_13328_;
phi_13327_ = _e7125;
}
let _e7127 = phi_13327_;
let _e7129 = given.uSpace;
let _e7139 = (_e7127 / vec3((1f + (((0.03f * (0.6f + (0.8f * _e7129))) * _e5968) * (1f + (0.015f * _e5968))))));
let _e7140 = CHOP;
let _e7142 = chGeo;
phi_13329_ = _e7139;
if ((_e7140 > 0f) && !(_e7142)) {
let _e7145 = rd_2;
param_125 = _e7145;
let _e7146 = chSky_f((&param_125));
phi_13329_ = mix(_e7139, _e7146, vec3((_e2276 * (1f - exp(((-(_e5968) * _e5968) * 0.0011f))))));
}
let _e7156 = phi_13329_;
if _e5958 {
phi_13406_ = _e5950;
} else {
phi_13406_ = (1f - _e5950);
}
let _e7159 = phi_13406_;
let _e7161 = (_e5952 + (_e7156 * _e7159));
local_33 = _e7161;
if (_e5950 > 0.95f) {
phi_13527_ = _e7161;
break;
}
continue;
} else {
break;
}
continuing {
let _e7512 = local_33;
phi_13435_ = _e7512;
let _e7517 = local_35;
phi_13255_ = _e7517;
phi_13029_ = (_e5956 + 1i);
}
}
let _e7165 = phi_13527_;
let _e7168 = local_9;
let _e7170 = local_10;
let _e7171 = select(_e7170, _e7168, (_e5950 > 0.5f));
let _e7173 = given.uSpace;
let _e7175 = (0.6f + (0.8f * _e7173));
let _e7176 = chGeo;
phi_13585_ = _e7165;
if !(_e7176) {
let _e7178 = chFarC;
let _e7179 = ro_2;
param_126 = _e7179;
let _e7180 = rd_2;
param_127 = _e7180;
param_128 = _e7171;
let _e7181 = chFar;
param_129 = _e7181;
let _e7182 = chAir_f((&param_126), (&param_127), (&param_128), (&param_129));
let _e7186 = chKeyC;
let _e7187 = ro_2;
param_130 = _e7187;
let _e7188 = rd_2;
param_131 = _e7188;
param_132 = _e7171;
let _e7189 = chKey;
param_133 = _e7189;
let _e7190 = chAir_f((&param_130), (&param_131), (&param_132), (&param_133));
let _e7195 = (_e7165 + ((((_e7178 * _e7182) * 0.0045f) * _e7175) + (((_e7186 * _e7190) * 0.0006f) * _e7175)));
let _e7197 = ro_2[2u];
let _e7198 = (14f - _e7197);
let _e7199 = ro_2;
let _e7202 = rd_2[0u];
let _e7205 = rd_2[1u];
let _e7209 = rd_2[2u];
let _e7213 = (_e7199.xy + ((vec2<f32>(_e7202, (sign(_e7198) * _e7205)) / vec2(_e7209)) * _e7198));
fp = (_e7213 - vec2<f32>(-2.65f, -1.7f));
let _e7215 = rd_2[2u];
let _e7217 = ((_e7171 * _e7215) > _e7198);
phi_12287_ = _e7217;
if _e7217 {
let _e7219 = fp[0u];
let _e7222 = fp[1u];
phi_12287_ = (max(abs(_e7219), abs(_e7222)) < 0.8f);
}
let _e7227 = phi_12287_;
phi_13586_ = _e7195;
if _e7227 {
let _e7232 = fp[0u];
let _e7234 = fp[1u];
let _e7242 = fp[0u];
let _e7248 = fp[1u];
let _e7256 = given.uRes[1u];
phi_13586_ = (_e7195 * (0.2f + (0.8f * smoothstep(-0.5f, 0.5f, ((min(min((length((_e7213 - vec2<f32>(-2.635f, -1.1500001f))) - 0.085f), ((0.12f * length((vec2<f32>(_e7232, (_e7234 - 0.18f)) * vec2<f32>(7.692308f, 3.125f)))) - 0.12f)), max((abs((abs((_e7242 + 0.01f)) - 0.055f)) - 0.042f), (abs((_e7248 + 0.2f)) - 0.3f))) * _e7256) / abs(_e7198))))));
}
let _e7265 = phi_13586_;
phi_13585_ = _e7265;
}
let _e7267 = phi_13585_;
let _e7268 = CHWET;
let _e7271 = local_11;
phi_13587_ = _e7267;
if ((_e7268 > 0f) && (_e7271 < 1f)) {
let _e7276 = given.uKind[0i];
let _e7280 = local_12;
let _e7282 = local_13;
let _e7284 = local_14;
phi_13587_ = mix(((_e7276 * _e7276) * 0.02f), _e7267, vec3<f32>(_e7280, _e7282, _e7284));
}
let _e7288 = phi_13587_;
param_134 = (_e7288 * 1.6f);
let _e7290 = screenOf_f((&param_134));
return _e7290;
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_135: f32;
var phi_14967_: f32;
let _e782 = given.uStand[0u];
param_135 = _e782;
let _e783 = rot_f((&param_135));
let _e784 = (*p_5);
(*p_5) = (_e783 * _e784);
let _e788 = given.uBend[0u];
if (_e788 > 1.5f) {
let _e790 = (6.2831855f / _e788);
let _e791 = (*p_5);
let _e792 = length(_e791);
if (_e792 > 0.00001f) {
let _e795 = (*p_5)[1u];
let _e797 = (*p_5)[0u];
phi_14967_ = atan2(_e795, _e797);
} else {
phi_14967_ = 0f;
}
let _e800 = phi_14967_;
let _e807 = abs(((_e800 - (floor((_e800 / _e790)) * _e790)) - (3.1415927f / _e788)));
(*p_5) = (vec2<f32>(cos(_e807), sin(_e807)) * _e792);
}
let _e814 = given.uBend[1u];
let _e816 = (*p_5);
let _e817 = (*p_5);
let _e822 = (*p_5);
(*p_5) = (_e822 * max(0.2f, (1f + ((0.55f * _e814) * dot(_e816, _e817)))));
let _e826 = given.uBend[2u];
let _e829 = (*p_5)[1u];
let _e832 = given.uTime;
let _e836 = (*p_5)[1u];
let _e844 = (*p_5)[0u];
let _e849 = (*p_5)[0u];
let _e858 = (*p_5);
(*p_5) = (_e858 + (vec2<f32>((sin(((_e829 * 9f) + (_e832 * 0.53f))) + (0.6f * sin(((_e836 * 21f) - (_e832 * 0.71f))))), (sin(((_e844 * 8f) - (_e832 * 0.47f))) + (0.6f * sin(((_e849 * 19f) + (_e832 * 0.67f)))))) * (0.02f * _e826)));
let _e860 = (*p_5);
let _e863 = given.uStand[3u];
let _e867 = given.uStand;
return ((_e860 / vec2(_e863)) + _e867.yz);
}
fn main_1() {
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec3<f32>;
var param_139: vec2<f32>;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: vec2<f32>;
var phi_288_: bool;
var phi_295_: bool;
var phi_12947_: vec2<f32>;
var phi_12948_: vec3<f32>;
let _e788 = given.uOwn[4i];
CHDAY = max(_e788, 0f);
CHOWN = max(-(_e788), 0f);
let _e794 = given.uOwn[5i];
CHWET = max(_e794, 0f);
CHLOW = max(-(_e794), 0f);
let _e800 = given.uOwn[7i];
CHGEM = max(_e800, 0f);
CHDULL = max(-(_e800), 0f);
let _e806 = given.uOwn[6i];
CHOP = max(_e806, 0f);
CHHIGH = max(-(_e806), 0f);
let _e810 = CHOP;
CHOPEN = (1f + (3f * _e810));
let _e815 = given.uOwn[0i];
CHCELL = (0.165f * exp2((-0.85f * _e815)));
let _e822 = given.uOwn[2i];
CHUP = exp2(((-0.5f * _e815) + (0.35f * min(_e822, 0f))));
let _e827 = -(_e822);
CHSL = (0.42f * exp2((_e827 * select(0.6f, 1.1f, (_e822 > 0f)))));
let _e833 = CHOP;
let _e836 = CHUP;
CHBALL = max((1f - ((0.384f + (0.3f * _e833)) * _e836)), 0.12f);
let _e840 = CHGEM;
let _e842 = CHDULL;
let _e845 = CHOWN;
let _e848 = CHDAY;
CHUED = ((((_e840 > 0f) || (_e842 > 0f)) || (_e845 > 0f)) || (_e848 > 0f));
let _e851 = CHDAY;
let _e853 = CHOP;
CHFILL = ((_e851 > 0f) || (_e853 > 0f));
let _e858 = given.uOwn[3i];
CHDUST = (vec3<f32>(0.5f, 0.27f, 0.15f) + (vec3<f32>(0.35f, 0.58f, 0.7f) * max(_e858, 0f)));
let _e862 = (_e815 != 0f);
phi_288_ = _e862;
if !(_e862) {
let _e866 = given.uOwn[1i];
phi_288_ = (_e866 != 0f);
}
let _e869 = phi_288_;
phi_295_ = _e869;
if !(_e869) {
phi_295_ = (_e822 != 0f);
}
let _e873 = phi_295_;
CHMOVED = _e873;
CHM = select(10i, 5i, (_e815 < -0.79f));
chG = 4.5f;
CHSP = max(_e822, 0f);
let _e879 = given.uOwn[1i];
CHW = abs(_e879);
let _e881 = CHOP;
CHOS = smoothstep(0f, 0.4f, _e881);
let _e883 = CHW;
let _e886 = CHSP;
CHWIDE = (((vec3<f32>(1f, 1f, 1f) + (vec3<f32>(-0.72f, 0.35f, 0.35f) * max(_e827, 0f))) * ((1f - (0.22f * _e883)) * (1f - (0.3f * _e886)))) * (1f - (0.45f * max(_e815, 0f))));
let _e899 = gl_FragCoord_1[0u];
let _e902 = given.uRes[1u];
let _e904 = gl_FragCoord_1[1u];
let _e906 = gl_FragCoord_1;
let _e911 = vec4<f32>(_e899, (_e902 - _e904), _e906.z, _e906.w).xy;
let _e913 = given.uRes;
let _e917 = ((_e911 - (_e913 * 0.5f)) / vec2(_e902));
let _e919 = given.uSize;
let _e922 = (_e917 / vec2((0.5f + _e919)));
let _e924 = given.uWorld;
let _e925 = (_e924 > 0.5f);
phi_12947_ = _e922;
if _e925 {
param_136 = _e922;
let _e926 = worldStand_f((&param_136));
phi_12947_ = _e926;
}
let _e928 = phi_12947_;
param_137 = _e928;
let _e929 = render_f((&param_137));
let _e930 = max(_e929, vec3<f32>(0f, 0f, 0f));
phi_12948_ = _e930;
if _e925 {
param_138 = _e930;
param_139 = _e917;
let _e931 = worldColour_f((&param_138), (&param_139));
phi_12948_ = _e931;
}
let _e933 = phi_12948_;
param_140 = _e933;
let _e935 = given.uHue;
param_141 = _e935;
let _e936 = hueShift_f((&param_140), (&param_141));
param_142 = _e936;
let _e937 = grade_f((&param_142));
let _e939 = given.uTime;
param_143 = (_e911 + vec2((fract(_e939) * 91.7f)));
let _e944 = hash21_f((&param_143));
let _e949 = clamp((_e937 + vec3(((_e944 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e949.x, _e949.y, _e949.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
